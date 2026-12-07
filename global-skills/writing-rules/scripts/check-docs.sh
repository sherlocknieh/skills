#!/usr/bin/env bash
# writing-rules 校验：相对链接、单节行数、技能入口行数
set -uo pipefail

MAX_SECTION=12
MAX_ENTRY=80
ROOT=""

usage() {
  cat <<'EOF'
用法: check-docs.sh [选项] [根目录]

  --max-section N   单节正文行数上限（默认 12，不含代码块）
  --max-entry N     SKILL.md 行数上限（默认 80）
  -h, --help        显示帮助

不指定根目录时检查当前目录下的所有 .md（跳过 .git），查四类问题：相对链接、单节行数、技能入口行数、变更注记。
模板/示例文件在 frontmatter 写 `lint: ignore-links`，
或 `lint: [ignore-links, ignore-change-notes]` 同时跳过两项检查。
EOF
}

while (($#)); do
  case $1 in
    --max-section) MAX_SECTION=${2:-}; shift 2 ;;
    --max-entry) MAX_ENTRY=${2:-}; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "未知选项: $1" >&2; usage >&2; exit 2 ;;
    *) ROOT=$1; shift ;;
  esac
done

if ! [[ $MAX_SECTION =~ ^[0-9]+$ && $MAX_ENTRY =~ ^[0-9]+$ ]]; then
  echo "行数上限必须是整数" >&2
  exit 2
fi
ROOT=${ROOT:-.}
[[ -d $ROOT ]] || { echo "目录不存在: $ROOT" >&2; exit 2; }

errors=0
warn_items=()

# frontmatter 的 lint 字段里出现指定 token 时跳过对应检查
lint_ignores() {
  awk -v tok="$2" '
    NR == 1 { if ($0 ~ /^---[[:space:]]*$/) { fm = 1; next } else exit }
    fm && /^---[[:space:]]*$/ { exit }
    fm && /^[[:space:]]*lint:[[:space:]]*/ { inlint = 1; if (index($0, tok)) found = 1; next }
    inlint && /^[[:space:]]*-/ { if (index($0, tok)) found = 1; next }
    inlint && /^[^[:space:]-]/ { inlint = 0 }
    END { exit !found }' "$1"
}

# 1. 相对链接是否存在
while IFS= read -r -d '' file; do
  # 模板/示例中指向目标项目的路径允许豁免
  lint_ignores "$file" ignore-links && continue
  dir=$(dirname -- "$file")
  while IFS= read -r hit; do
    lineno=${hit%%:*}
    target=${hit#*:}
    target=${target#']('}
    target=${target%')'}
    target=${target#"${target%%[![:space:]]*}"}
    target=${target%"${target##*[![:space:]]}"}
    if [[ $target == \<* ]]; then
      target=${target#<}
      target=${target%>}
    else
      target=${target%%[[:space:]]*}
    fi
    target=${target%%#*}
    [[ -z $target ]] && continue
    # 解码 %20 等 URL 编码后再判断
    [[ $target == *%* ]] && target=$(printf '%b' "${target//%/\\x}")
    case $target in
      http://*|https://*|mailto:*|tel:*|data:*|/*|'#'*) continue ;;
    esac
    # 模板占位符不当作真实路径
    [[ $target == *'$'* || $target == *'{'* || $target == *'*'* ]] && continue
    if [[ ! -e $dir/$target ]]; then
      echo "ERROR $file:$lineno 链接失效 -> $target"
      errors=$((errors + 1))
    fi
  done < <(grep -n -oE '\]\([^)]*\)' -- "$file" 2>/dev/null)
done < <(find "$ROOT" -name .git -prune -o -name '*.md' -type f -print0)

# 2. 单节行数（不含代码块）
while IFS= read -r line; do
  [[ -n $line ]] && warn_items+=("$line")
done < <(
  find "$ROOT" -name .git -prune -o -name '*.md' -type f -print0 |
    while IFS= read -r -d '' file; do
      MAX_SECTION=$MAX_SECTION awk -v file="$file" '
        function flush() {
          if (sec != "" && cnt > limit)
            printf "WARN %s:%d 单节「%s」%d 行（上限 %d）\n", file, start, sec, cnt, limit
        }
        BEGIN { limit = ENVIRON["MAX_SECTION"] + 0 }
        { sub(/\r$/, "") }
        /^[[:space:]]*(```|~~~)/ { fence = !fence; next }
        fence { next }
        /^##[[:space:]]/ {
          flush()
          sec = $0; sub(/^##[[:space:]]+/, "", sec); sub(/[[:space:]]+#+[[:space:]]*$/, "", sec)
          cnt = 0; start = NR; next
        }
        /^#[[:space:]]/ { flush(); sec = ""; cnt = 0; next }
        sec != "" && $0 != "" { cnt++ }
        END { flush() }' "$file"
    done
)

# 3. 技能入口行数
while IFS= read -r -d '' file; do
  lines=$(wc -l <"$file")
  if ((lines > MAX_ENTRY)); then
    warn_items+=("WARN $file ${lines} 行（入口上限 ${MAX_ENTRY}，细节建议移入 references/）")
  fi
done < <(find "$ROOT" -name .git -prune -o -name 'SKILL.md' -type f -print0)

# 4. 变更注记：文档只写现状，不写与旧版的差异（代码块不查）
CHANGE_PAT='不需要先|已改为|不再是|现在改为|实现只有一处|本次改动|本次变更|改为调用'
while IFS= read -r line; do
  [[ -n $line ]] && warn_items+=("$line")
done < <(
  find "$ROOT" -name .git -prune -o -name '*.md' -type f -print0 |
    while IFS= read -r -d '' file; do
      lint_ignores "$file" ignore-change-notes && continue
      awk -v file="$file" -v pat="$CHANGE_PAT" '
        /^[[:space:]]*(```|~~~)/ { fence = !fence; next }
        fence { next }
        {
          rest = $0
          while (match(rest, pat)) {
            printf "WARN %s:%d 变更注记「%s」-> 改写为现状\n", file, NR, substr(rest, RSTART, RLENGTH)
            rest = substr(rest, RSTART + RLENGTH)
          }
        }' "$file"
    done
)

((${#warn_items[@]})) && printf '%s\n' "${warn_items[@]}"

echo "---"
echo "结果：${errors} 错误，${#warn_items[@]} 警告"
((errors > 0)) && exit 1
exit 0
