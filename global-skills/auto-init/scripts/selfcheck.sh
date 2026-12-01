#!/usr/bin/env bash
# auto-init 自检：一次打印会话首句需要的全部事实（只读，不写任何文件）
# 用法: selfcheck.sh [--brief] [启动目录]
#   --brief  只输出四到七行结论，供会话首条任务消息使用
set -uo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd -P)
SOURCE_ROOT=$(dirname -- "$(dirname -- "$(dirname -- "$SCRIPT_DIR")")")
GLOBAL_SKILLS="$SOURCE_ROOT/global-skills"

BRIEF=0
if [[ ${1:-} == --brief ]]; then
  BRIEF=1
  shift
fi
START_DIR=${1:-$PWD}

DETECT_OUT=$("$SCRIPT_DIR/install-agents.sh" --detect)
DETECT_RC=$?

GS_LINK=$(readlink -f "$HOME/.agents/skills/global-skills" 2>/dev/null || true)
if [[ -z $GS_LINK ]]; then
  GS_STATE=未建链接
elif [[ $GS_LINK == "$GLOBAL_SKILLS" ]]; then
  GS_STATE=已就位
else
  GS_STATE=指向别处
fi

HOME_REAL=$(realpath -m -- "$HOME")
TARGET=$(realpath -m -- "$START_DIR")
REPO=
case "$TARGET" in
  /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
    ROLE=系统目录 ;;
  "$HOME_REAL"|"$HOME_REAL"/.[!.]*)
    ROLE=用户特殊目录 ;;
  *)
    if REPO=$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null); then
      ROLE=项目仓库
    else
      REPO=
      ROLE=非项目目录
    fi ;;
esac

# 未初始化：缺 AGENTS.md、自动提交规则或项目技能任一即视为未初始化
INITED=是
if [[ -n $REPO && -f $REPO/AGENTS.md ]] &&
  grep -q '^## 自动提交' "$REPO/AGENTS.md" 2>/dev/null &&
  [[ -e $REPO/.agents/skills || -L $REPO/.agents/skills ]]; then
  INITED=否
fi

# 项目类型：只看仓库内容给基线建议，用户输入由 Agent 再叠加
TYPE=
ADVICE=
TYPE_BASIS=
if [[ -n $REPO ]]; then
  FILE_LIST=$(git -C "$REPO" ls-files --cached --others --exclude-standard 2>/dev/null)
  FILE_N=0
  [[ -n $FILE_LIST ]] && FILE_N=$(grep -c '' <<<"$FILE_LIST")
  MD_N=0
  SRC_N=0
  if ((FILE_N)); then
    MD_N=$(grep -ci '\.md$' <<<"$FILE_LIST" || true)
    SRC_N=$(grep -Eci '\.(sh|py|js|ts|tsx|jsx|go|rs|c|h|cpp|java|rb|php|lua|vim|conf|toml|ya?ml|json)$' <<<"$FILE_LIST" || true)
  fi
  MANIFEST=
  for f in package.json pyproject.toml Cargo.toml go.mod Gemfile pom.xml build.gradle CMakeLists.txt Makefile; do
    [[ -f $REPO/$f ]] && { MANIFEST=$f; break; }
  done
  BASE_NAME=$(basename -- "$REPO" | tr '[:upper:]' '[:lower:]')
  PATH_HINT=
  case $BASE_NAME in
    *dotfiles*|*config*) PATH_HINT=配置仓库 ;;
    *notes*|*wiki*|*docs*|*blog*) PATH_HINT=文档仓库 ;;
    *scripts*) PATH_HINT=脚本仓库 ;;
  esac
  if [[ -n $MANIFEST ]]; then
    TYPE=软件项目 ADVICE=完整 TYPE_BASIS="构建清单 $MANIFEST"
  elif [[ -n $PATH_HINT ]]; then
    TYPE=$PATH_HINT ADVICE=精简 TYPE_BASIS="路径名 $BASE_NAME"
  elif ((FILE_N == 0)); then
    TYPE=空仓库 ADVICE=精简 TYPE_BASIS="暂无跟踪文件"
  elif ((FILE_N <= 20)); then
    TYPE=简单仓库 ADVICE=精简 TYPE_BASIS="$FILE_N 个文件，无构建清单"
  elif ((MD_N * 10 >= FILE_N * 6)); then
    TYPE=文档仓库 ADVICE=精简 TYPE_BASIS="$FILE_N 个文件，文档 $MD_N 个"
  elif ((SRC_N * 2 >= FILE_N)); then
    TYPE=脚本/配置 ADVICE=精简 TYPE_BASIS="$FILE_N 个文件，脚本配置 $SRC_N 个"
  else
    TYPE=待确认 ADVICE=询问 TYPE_BASIS="$FILE_N 个文件，无明确主类型"
  fi
  case $ADVICE in
    完整) ADVICE_TEXT=完整初始化 ;;
    精简) ADVICE_TEXT=临时加载，不做全量初始化 ;;
    *) ADVICE_TEXT=询问用户 ;;
  esac
fi

if ((BRIEF)); then
  printf '仓库：%s\n' "$SOURCE_ROOT"
  if ((DETECT_RC == 0)); then
    printf '全局提示词：%s %s，全局指令 %s\n' \
      "$(sed -n 's/^当前 Agent：//p' <<<"$DETECT_OUT")" \
      "$(sed -n 's/^状态：//p' <<<"$DETECT_OUT")" \
      "$(sed -n 's/^全局指令：//p' <<<"$DETECT_OUT")"
  else
    printf '全局提示词：未识别 Agent（detect_exit=%d）\n' "$DETECT_RC"
  fi
  printf '全局技能：%s\n' "$GS_STATE"
  if [[ -n $REPO ]]; then
    RULES=否
    grep -q '^## 自动提交' "$REPO/AGENTS.md" 2>/dev/null && RULES=是
    COPILOT=否
    [[ -L $REPO/.github/copilot-instructions.md ]] &&
      [[ $(readlink -- "$REPO/.github/copilot-instructions.md") == ../AGENTS.md ]] && COPILOT=是
    SKILLS=否
    [[ -L $REPO/.agents/skills || -d $REPO/.agents/skills ]] && SKILLS=是
    IGNORE=否
    git -C "$REPO" check-ignore -q -- .agents/skills/ 2>/dev/null && IGNORE=是
    AGENTS=缺失
    [[ -f $REPO/AGENTS.md ]] && AGENTS="$(awk 'END { print NR }' "$REPO/AGENTS.md") 行"
    README=缺失
    [[ -f $REPO/README.md ]] && README="$(awk 'END { print NR }' "$REPO/README.md") 行"
    DOCS=缺失
    [[ -d $REPO/docs ]] && DOCS="$(find "$REPO/docs" -type f 2>/dev/null | wc -l) 个文件"
    printf '启动目录：项目仓库（%s）\n' "$REPO"
    printf '项目类型：%s（%s）→ %s\n' "$TYPE" "$TYPE_BASIS" "$ADVICE_TEXT"
    printf '项目：AGENTS.md %s，rules %s，copilot %s，技能 %s，gitignore %s，未初始化 %s\n' \
      "$AGENTS" "$RULES" "$COPILOT" "$SKILLS" "$IGNORE" "$INITED"
    printf '可选文档：README %s，docs %s\n' "$README" "$DOCS"
  else
    printf '启动目录：%s\n' "$ROLE"
  fi
  printf '下一步：判场景技能（学习/开发/系统/创作），见 references/skill-loading.md\n'
  exit 0
fi

printf '仓库：%s\n' "$SOURCE_ROOT"

printf '\n## 全局提示词\n'
printf '%s\n' "$DETECT_OUT"
printf 'detect_exit=%d\n' "$DETECT_RC"

printf '\n## 全局技能\n'
if [[ $GS_STATE == 指向别处 ]]; then
  printf '状态：指向别处（%s）\n' "$GS_LINK"
else
  printf '状态：%s\n' "$GS_STATE"
fi

printf '\n## 启动目录\n'
printf '角色：%s\n' "$ROLE"
[[ -n $REPO && $REPO != "$TARGET" ]] && printf '子目录：%s\n' "$TARGET"
[[ -n $REPO ]] && printf '仓库根：%s\n' "$REPO"

if [[ -n $REPO ]]; then
  printf '\n## 项目类型\n'
  printf '类型：%s\n' "$TYPE"
  printf '依据：%s\n' "$TYPE_BASIS"
  printf '建议：%s\n' "$ADVICE_TEXT"
fi

count_lines() { awk 'END { print NR }' "$1" 2>/dev/null || printf '0\n'; }

if [[ -n $REPO ]]; then
  printf '\n## 项目提示词\n'
  if [[ -f $REPO/AGENTS.md ]]; then
    printf 'AGENTS.md：存在（%s 行）\n' "$(count_lines "$REPO/AGENTS.md")"
  else
    printf 'AGENTS.md：缺失\n'
  fi
  grep -q '^## 自动提交' "$REPO/AGENTS.md" 2>/dev/null && printf 'rules-ok：是\n' || printf 'rules-ok：否\n'
  printf '未初始化：%s\n' "$INITED"
  if [[ -L $REPO/.github/copilot-instructions.md ]] &&
    [[ $(readlink -- "$REPO/.github/copilot-instructions.md") == ../AGENTS.md ]]; then
    printf 'copilot-ok：是\n'
  else
    printf 'copilot-ok：否\n'
  fi

  printf '\n## 项目技能\n'
  if [[ -L $REPO/.agents/skills ]]; then
    printf '.agents/skills：链接 → %s\n' "$(readlink -- "$REPO/.agents/skills")"
    printf 'skills-ok：是\n'
  elif [[ -d $REPO/.agents/skills ]]; then
    SKILL_N=$(find "$REPO/.agents/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)
    printf '.agents/skills：目录（%s 个技能）\n' "$SKILL_N"
    printf 'skills-ok：是\n'
  else
    printf '.agents/skills：未建\n'
    printf 'skills-ok：否\n'
  fi
  if git -C "$REPO" check-ignore -q -- .agents/skills/ 2>/dev/null; then
    printf 'gitignore-ok：是\n'
  else
    printf 'gitignore-ok：否\n'
  fi

  printf '\n## 项目基本情况\n'
  printf '项目路径：%s\n' "$TARGET"
  BRANCH=$(git -C "$REPO" branch --show-current 2>/dev/null || true)
  [[ -z $BRANCH ]] && BRANCH=（游离）
  printf 'git 分支：%s\n' "$BRANCH"
  mapfile -t CHANGES < <(git -C "$REPO" status --short)
  printf '未提交改动：%d\n' "${#CHANGES[@]}"
  SHOWN=0
  for LINE in "${CHANGES[@]}"; do
    ((SHOWN >= 3)) && break
    printf '  %s\n' "$LINE"
    ((SHOWN += 1))
  done
  if [[ -f $REPO/.gitignore ]]; then
    printf '.gitignore：存在（%s 行）\n' "$(count_lines "$REPO/.gitignore")"
  else
    printf '.gitignore：缺失\n'
  fi
  if [[ -f $REPO/README.md ]]; then
    printf 'README.md：存在（%s 行）\n' "$(count_lines "$REPO/README.md")"
    printf '  前 5 行：\n'
    mapfile -t README_HEAD < <(head -n 5 -- "$REPO/README.md")
    if ((${#README_HEAD[@]} == 0)); then
      printf '    （空文件）\n'
    else
      for LINE in "${README_HEAD[@]}"; do
        printf '    %s\n' "$LINE"
      done
    fi
  else
    printf 'README.md：缺失\n'
  fi
  if [[ -d $REPO/docs ]]; then
    printf 'docs：存在（%s 个文件）\n' "$(find "$REPO/docs" -type f 2>/dev/null | wc -l)"
  else
    printf 'docs：缺失\n'
  fi
fi

exit 0
