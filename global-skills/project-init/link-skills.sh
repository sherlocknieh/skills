#!/usr/bin/env bash
# auto-init / project-init: 按场景把本仓库的技能链接或复制到 .agents/skills/
# （global 场景把整个 global-skills 目录链到 ~/.agents/skills/global-skills）
set -euo pipefail

if ((BASH_VERSINFO[0] < 4)); then
  echo "需要 bash 4 及以上版本" >&2
  exit 1
fi

SCRIPT_DIR=$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd -P)
SOURCE_ROOT=$(dirname -- "$(dirname -- "$SCRIPT_DIR")")
DEST_ROOT=""
MODE=link
DRY_RUN=0
FORCE=0
LIST_ONLY=0
SCENARIOS=()
EXPLICIT=()
GLOBAL_SELECTED=0

die() {
  printf '错误: %s\n' "$1" >&2
  exit 1
}

resolve_path() {
  realpath -m -- "$1" 2>/dev/null || printf '%s\n' "$1"
}

system_dest_forbidden() {
  case "$1" in
    /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
      return 0 ;;
  esac
  return 1
}

# HOME 本身、XDG 配置/数据目录、桌面等用户目录都不应作为项目目标。
user_special_dest() {
  local dest=$1 dir xdg home_real
  home_real=$(resolve_path "${HOME:-/nonexistent}")

  [[ $dest == "$home_real" ]] && return 0

  for dir in .config .local .cache .agents; do
    case "$dest" in
      "$home_real/$dir"|"$home_real/$dir/"*) return 0 ;;
    esac
  done

  if command -v xdg-user-dir >/dev/null 2>&1; then
    for dir in DESKTOP DOCUMENTS DOWNLOAD MUSIC PICTURES VIDEOS PUBLICDIR TEMPLATES; do
      xdg=$(xdg-user-dir "$dir" 2>/dev/null || true)
      [[ -n $xdg && $xdg != "$home_real" ]] || continue
      xdg=$(resolve_path "$xdg")
      case "$dest" in
        "$xdg"|"$xdg/"*) return 0 ;;
      esac
    done
  fi

  for dir in Desktop Documents Downloads Music Pictures Videos Public Templates; do
    case "$dest" in
      "$home_real/$dir"|"$home_real/$dir/"*) return 0 ;;
    esac
  done

  return 1
}

usage() {
  cat <<'EOF'
用法: link-skills.sh --scenario <场景> [--scenario <场景> ...] [选项] [技能 ...]

场景:
  global    全局（常驻所有会话；整目录链接到 ~/.agents/skills/global-skills）
  dev       软件开发
  system    系统管理（含 OpenCode 自身配置）
  learn     学习
  create    内容创作
  other     其他（不装默认技能，需附具体技能名）

场景成员来自各 SKILL.md 的 metadata.types，一个技能可标多个场景；
global 只用于 global-skills/，setup 只用于 setup-skills/ 且不参与安装。

选项:
  --source <目录>  技能仓库根目录（默认：本脚本的上两级）
  --dest <目录>    目标目录（默认：$PWD/.agents/skills；
                   只选 global 场景时为 ~/.agents/skills）
  --copy           复制技能内容而不是建符号链接；目标已存在时跳过，不覆盖
  --dry-run        只打印动作，不写文件
  --force          允许写入用户特殊目录（家目录、XDG 用户目录等）；
                   系统目录始终拒绝
  --list           列出场景及对应技能
  -h, --help       显示帮助

技能:
  可传技能目录名（如 diagnosing-bugs）或仓库内相对路径（如 coding-skills/diagnosing-bugs），
  用于场景之外的单点补充。同名技能只会链接一次。

说明:
  global 场景只产出一条 global-skills 目录链接，仓库换路径后重跑本命令
  （或 ln -sfn <新仓库>/global-skills ~/.agents/skills/global-skills）即可恢复。
  其他场景仍按技能逐个链接。

示例:
  link-skills.sh --scenario global
  link-skills.sh --scenario dev
  link-skills.sh --scenario system --scenario learn
  link-skills.sh --scenario system --copy
  link-skills.sh --scenario other diagnosing-bugs
EOF
}

scenario_label() {
  case "$1" in
    global) printf '全局' ;;
    dev) printf '软件开发' ;;
    system) printf '系统管理' ;;
    learn) printf '学习' ;;
    create) printf '内容创作' ;;
    other) printf '其他' ;;
    *) return 1 ;;
  esac
}

normalize_scenario() {
  case "$1" in
    global|全局) printf 'global' ;;
    dev|软件开发) printf 'dev' ;;
    system|系统管理) printf 'system' ;;
    learn|学习) printf 'learn' ;;
    create|内容创作) printf 'create' ;;
    other|其他) printf 'other' ;;
    *) return 1 ;;
  esac
}

# 技能的适用场景写在 SKILL.md 的 metadata.types；目录只决定存放位置。
skill_types() {
  awk -v SQ="'" '
    NR == 1 { if ($0 ~ /^---[[:space:]]*$/) { fm = 1; next } else exit }
    fm && /^---[[:space:]]*$/ { exit }
    fm && /^metadata:[[:space:]]*$/ { meta = 1; next }
    meta && /^[^[:space:]]/ { meta = 0 }
    meta && /^[[:space:]]+types:[[:space:]]*\[/ {
      line = $0
      sub(/^[^[]*\[/, "", line)
      sub(/\].*$/, "", line)
      gsub(/[[:space:]]/, "", line)
      gsub(/"/, "", line)
      gsub(SQ, "", line)
      n = split(line, a, ",")
      out = ""
      for (i = 1; i <= n; i++) {
        if (a[i] == "") continue
        out = (out == "" ? a[i] : out " " a[i])
      }
      print out
      exit
    }
  ' "$1"
}

all_skills() {
  local group file
  for group in global-skills coding-skills learning-skills system-skills user-skills setup-skills; do
    [[ -d $SOURCE_ROOT/$group ]] || continue
    while IFS= read -r file; do
      printf '%s\n' "${file#"$SOURCE_ROOT"/}"
    done < <(find "$SOURCE_ROOT/$group" -mindepth 2 -maxdepth 2 -name SKILL.md -type f | LC_ALL=C sort)
  done
}

validate_types() {
  local rel types type
  while IFS= read -r rel; do
    types=$(skill_types "$SOURCE_ROOT/$rel")
    [[ -n $types ]] || die "缺少 metadata.types: $rel"
    for type in $types; do
      case $type in
        global|dev|system|learn|create|setup) ;;
        *) die "未知技能类型: $rel -> $type（可选 global/dev/system/learn/create/setup）" ;;
      esac
    done
    if [[ $rel == global-skills/* && $types != global ]]; then
      die "global-skills/ 下的技能只能标 global: $rel（当前: $types）"
    fi
    if [[ $rel == setup-skills/* && $types != setup ]]; then
      die "setup-skills/ 下的技能只能标 setup: $rel（当前: $types）"
    fi
  done < <(all_skills)
}

scenario_skills() {
  local scenario=$1 rel types type
  [[ $scenario == other ]] && return 0
  while IFS= read -r rel; do
    types=$(skill_types "$SOURCE_ROOT/$rel")
    for type in $types; do
      if [[ $type == "$scenario" ]]; then
        printf '%s\n' "${rel%/SKILL.md}"
        break
      fi
    done
  done < <(all_skills)
}

while (($#)); do
  case "$1" in
    --source)
      [[ $# -ge 2 ]] || die "--source 缺少参数"
      SOURCE_ROOT=$2
      shift 2
      ;;
    --dest)
      [[ $# -ge 2 ]] || die "--dest 缺少参数"
      DEST_ROOT=$2
      shift 2
      ;;
    --scenario)
      [[ $# -ge 2 ]] || die "--scenario 缺少参数"
      IFS=',' read -r -a _parts <<< "$2"
      for _part in "${_parts[@]}"; do
        [[ -z $_part ]] && continue
        _normalized=$(normalize_scenario "$_part") \
          || die "未知场景: $_part（可选 global/dev/system/learn/create/other）"
        SCENARIOS+=("$_normalized")
      done
      shift 2
      ;;
    --copy)
      MODE=copy
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --list)
      LIST_ONLY=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --*)
      die "未知选项: $1"
      ;;
    *)
      EXPLICIT+=("$1")
      shift
      ;;
  esac
done

[[ -d $SOURCE_ROOT ]] || die "源目录不存在: $SOURCE_ROOT"
SOURCE_ROOT=$(cd -- "$SOURCE_ROOT" && pwd -P)
[[ -f $SOURCE_ROOT/global-skills/project-init/link-skills.sh ]] \
  || die "源目录不像 skills 仓库: $SOURCE_ROOT（缺少 global-skills/project-init/）"

validate_types

if ((LIST_ONLY)); then
  printf '可用场景：\n'
  for _scenario in global dev system learn create other; do
    printf '\n  %-8s %s\n' "$_scenario" "$(scenario_label "$_scenario")"
    if [[ $_scenario == global ]]; then
      printf '    整目录链接 -> ~/.agents/skills/global-skills\n'
    fi
    _skills=$(scenario_skills "$_scenario")
    if [[ -z $_skills ]]; then
      printf '    （不装默认技能，需附具体技能名）\n'
    else
      while IFS= read -r _rel; do
        printf '    - %s\n' "$_rel"
      done <<< "$_skills"
    fi
  done
  printf '\n技能详情可用 %s --scenario <场景> --dry-run 查看。\n' "$(basename -- "$0")"
  exit 0
fi

(( ${#SCENARIOS[@]} + ${#EXPLICIT[@]} > 0 )) || die "至少指定一个 --scenario 或技能名"

for _scenario in "${SCENARIOS[@]}"; do
  scenario_label "$_scenario" >/dev/null || die "未知场景: $_scenario（可选 global/dev/system/learn/create/other）"
done

resolve_skill() {
  local arg=${1%/} match
  local matches=()

  if [[ -f $SOURCE_ROOT/$arg/SKILL.md ]]; then
    printf '%s\n' "$arg"
    return 0
  fi

  for match in "$SOURCE_ROOT"/*/"$arg"/SKILL.md "$SOURCE_ROOT"/*/*/"$arg"/SKILL.md; do
    [[ -f $match ]] || continue
    match=${match%/SKILL.md}
    matches+=("${match#"$SOURCE_ROOT"/}")
  done

  case ${#matches[@]} in
    1) printf '%s\n' "${matches[0]}" ;;
    0) die "找不到技能: $arg" ;;
    *) die "技能名不唯一: $arg（${matches[*]}）" ;;
  esac
}

declare -A SELECTED_BY_NAME=()
ORDER=()

add_skill() {
  local rel=${1%/} name
  [[ -n $rel ]] || die "技能路径为空"
  name=$(basename -- "$rel")
  [[ -n $name && $name != "/" ]] || die "无效技能路径: $rel"
  if [[ -n ${SELECTED_BY_NAME[$name]+x} && ${SELECTED_BY_NAME[$name]} != "$rel" ]]; then
    die "同名技能指向不同目录: $name（${SELECTED_BY_NAME[$name]} / $rel）"
  fi
  if [[ -z ${SELECTED_BY_NAME[$name]+x} ]]; then
    ORDER+=("$name")
  fi
  SELECTED_BY_NAME[$name]=$rel
}

for _scenario in "${SCENARIOS[@]}"; do
  if [[ $_scenario == global ]]; then
    GLOBAL_SELECTED=1
    continue
  fi
  while IFS= read -r _rel; do
    add_skill "$_rel"
  done < <(scenario_skills "$_scenario")
done

for _arg in "${EXPLICIT[@]}"; do
  _rel=$(resolve_skill "$_arg") || exit 1
  add_skill "$_rel"
done

(( ${#ORDER[@]} + GLOBAL_SELECTED > 0 )) \
  || die "未选中任何技能：other 场景不装默认技能，请附具体技能名（如 --scenario other diagnosing-bugs）"

ONLY_GLOBAL=0
if (( ${#SCENARIOS[@]} > 0 )); then
  ONLY_GLOBAL=1
  for _scenario in "${SCENARIOS[@]}"; do
    [[ $_scenario == global ]] || ONLY_GLOBAL=0
  done
fi

if ((GLOBAL_SELECTED)); then
  _mixed=0
  for _scenario in "${SCENARIOS[@]}"; do
    [[ $_scenario == global ]] || _mixed=1
  done
  if (( ${#EXPLICIT[@]} > 0 )); then
    _mixed=1
  fi
  if ((_mixed)); then
    die "global 场景只能单独使用，不能与其他场景或技能混用"
  fi
fi

if [[ -z $DEST_ROOT ]]; then
  if ((ONLY_GLOBAL)); then
    DEST_ROOT=${HOME:-/nonexistent}/.agents/skills
  else
    DEST_ROOT=$PWD/.agents/skills
  fi
fi

DEST_REAL=$(resolve_path "$DEST_ROOT")
GLOBAL_HOME_DEST=$(resolve_path "${HOME:-/nonexistent}/.agents/skills")

if system_dest_forbidden "$DEST_REAL"; then
  die "目标位于系统目录，拒绝写入: $DEST_ROOT"
fi

if ! ((ONLY_GLOBAL)); then
  case "$DEST_REAL" in
    "$GLOBAL_HOME_DEST"|"$GLOBAL_HOME_DEST"/*)
      die "项目技能不能装进全局技能目录: $DEST_ROOT（请用 --scenario global）" ;;
  esac
fi

if ((FORCE)); then
  :
elif ((ONLY_GLOBAL)) && { [[ $DEST_REAL == "$GLOBAL_HOME_DEST" ]] || [[ $DEST_REAL == "$GLOBAL_HOME_DEST"/* ]]; }; then
  :
elif user_special_dest "$DEST_REAL"; then
  die "目标位于用户特殊目录，拒绝作为项目目标: $DEST_ROOT
  改用临时加载，或换到项目目录；确认要写入时加 --force"
fi

if ((DRY_RUN)); then
  printf '目标目录: %s（dry-run，不写入）\n\n' "$DEST_ROOT"
else
  mkdir -p -- "$DEST_ROOT"
fi

created=0
replaced=0
skipped=0
migrated=0
failed=0

GLOBAL_SRC="$SOURCE_ROOT/global-skills"
GLOBAL_LINK="$DEST_ROOT/global-skills"

if ((GLOBAL_SELECTED)); then
  if [[ ! -f $GLOBAL_SRC/project-init/SKILL.md || ! -f $GLOBAL_SRC/auto-init/SKILL.md ]]; then
    printf '  失败 global-skills：源目录缺少 project-init/SKILL.md 或 auto-init/SKILL.md（%s）\n' "$GLOBAL_SRC" >&2
    ((failed += 1))
  elif [[ $MODE == copy ]]; then
    if [[ -e $GLOBAL_LINK || -L $GLOBAL_LINK ]]; then
      printf '  跳过 global-skills：目标已存在（%s），未覆盖\n' "$GLOBAL_LINK" >&2
      ((skipped += 1))
    elif ((DRY_RUN)); then
      printf '  + global-skills（将复制 <- global-skills）\n'
      ((created += 1))
    else
      cp -a -- "$GLOBAL_SRC" "$GLOBAL_LINK"
      printf '  + global-skills（已复制 <- global-skills）\n'
      ((created += 1))
    fi
  elif [[ -L $GLOBAL_LINK ]]; then
    current=$(readlink -f -- "$GLOBAL_LINK" || true)
    if [[ $current == "$GLOBAL_SRC" ]]; then
      printf '  = global-skills（已链接）\n'
      ((skipped += 1))
    elif ((DRY_RUN)); then
      printf '  ~ global-skills -> %s（将替换）\n' "$GLOBAL_SRC"
      ((replaced += 1))
    else
      ln -sfn -- "$GLOBAL_SRC" "$GLOBAL_LINK"
      printf '  ~ global-skills -> %s（已替换）\n' "$GLOBAL_SRC"
      ((replaced += 1))
    fi
  elif [[ -e $GLOBAL_LINK ]]; then
    printf '  失败 global-skills：目标已存在且不是符号链接（%s），未覆盖\n' "$GLOBAL_LINK" >&2
    ((failed += 1))
  else
    if ((DRY_RUN)); then
      printf '  + global-skills -> %s\n' "$GLOBAL_SRC"
    else
      ln -s -- "$GLOBAL_SRC" "$GLOBAL_LINK"
      printf '  + global-skills -> %s\n' "$GLOBAL_SRC"
    fi
    ((created += 1))
  fi

  # 旧版逐技能安装会在目标目录留下指向同一仓库的散链接，清掉以免重复暴露
  if [[ -d $DEST_ROOT ]]; then
    while IFS= read -r _rel; do
      _name=$(basename -- "$_rel")
      _legacy="$DEST_ROOT/$_name"
      [[ -L $_legacy ]] || continue
      current=$(readlink -f -- "$_legacy" || true)
      [[ $current == "$GLOBAL_SRC/$_name" ]] || continue
      if ((DRY_RUN)); then
        printf '  - %s（旧版逐技能链接，将移除）\n' "$_name"
      else
        rm -f -- "$_legacy"
        printf '  - %s（已移除旧版逐技能链接）\n' "$_name"
      fi
      ((migrated += 1))
    done < <(printf '%s\n' agents-init skills-init project-init auto-init)
  fi

  if ((!DRY_RUN)) && [[ ! -f $GLOBAL_LINK/project-init/SKILL.md || ! -f $GLOBAL_LINK/auto-init/SKILL.md ]]; then
    printf '  失败 global-skills：链接后读不到 project-init/SKILL.md 或 auto-init/SKILL.md\n' >&2
    ((failed += 1))
  fi
fi

for name in ${ORDER[@]+"${ORDER[@]}"}; do
  rel=${SELECTED_BY_NAME[$name]}
  src="$SOURCE_ROOT/$rel"
  link="$DEST_ROOT/$name"

  if [[ ! -f $src/SKILL.md ]]; then
    printf '  跳过 %s：源目录缺少 SKILL.md（%s）\n' "$name" "$rel" >&2
    ((failed += 1))
    continue
  fi

  if [[ $MODE == copy ]]; then
    case $link in
      "$src"|"$src"/*) die "复制目标不能位于源技能目录内: $link" ;;
    esac
    if [[ -e $link || -L $link ]]; then
      printf '  跳过 %s：目标已存在（%s），未覆盖\n' "$name" "$link" >&2
      ((skipped += 1))
      continue
    fi
    if ((DRY_RUN)); then
      printf '  + %s（将复制 <- %s）\n' "$name" "$rel"
    else
      mkdir -p -- "$link"
      cp -a -- "$src/." "$link/"
      printf '  + %s（已复制 <- %s）\n' "$name" "$rel"
    fi
    ((created += 1))
    if ((!DRY_RUN)) && [[ ! -f $link/SKILL.md ]]; then
      printf '  失败 %s：复制后读不到 SKILL.md\n' "$name" >&2
      ((failed += 1))
    fi
    continue
  fi

  if [[ -L $link ]]; then
    current=$(readlink -f -- "$link" || true)
    if [[ $current == "$src" ]]; then
      printf '  = %s（已链接）\n' "$name"
      ((skipped += 1))
      continue
    fi
    if ((DRY_RUN)); then
      printf '  ~ %s -> %s（将替换）\n' "$name" "$src"
    else
      rm -f -- "$link"
      ln -s -- "$src" "$link"
      printf '  ~ %s -> %s（已替换）\n' "$name" "$src"
    fi
    ((replaced += 1))
  elif [[ -e $link ]]; then
    printf '  失败 %s：目标已存在且不是符号链接（%s），未覆盖\n' "$name" "$link" >&2
    ((failed += 1))
    continue
  else
    if ((DRY_RUN)); then
      printf '  + %s -> %s\n' "$name" "$src"
    else
      ln -s -- "$src" "$link"
      printf '  + %s -> %s\n' "$name" "$src"
    fi
    ((created += 1))
  fi

  if ((!DRY_RUN)) && [[ ! -f $link/SKILL.md ]]; then
    printf '  失败 %s：链接后读不到 SKILL.md\n' "$name" >&2
    ((failed += 1))
  fi
done

printf '\n结果：新建 %d，替换 %d，跳过 %d，清理旧链接 %d，失败 %d\n' \
  "$created" "$replaced" "$skipped" "$migrated" "$failed"
printf '方式：%s\n' "$([[ $MODE == copy ]] && echo 复制 || echo 符号链接)"
printf '目标：%s\n' "$DEST_ROOT"

((failed == 0))
