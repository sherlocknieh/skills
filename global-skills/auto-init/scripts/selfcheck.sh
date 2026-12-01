#!/usr/bin/env bash
# auto-init 自检：一次打印会话首句需要的全部事实（只读，不写任何文件）
# 用法: selfcheck.sh [--brief] [--intent "<首条消息>"] [启动目录]
#   --brief   只输出四到八行结论，供会话首条任务消息使用
#   --intent  传入用户首条消息原文，用于判临时/长期项目
set -uo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd -P)
SOURCE_ROOT=$(dirname -- "$(dirname -- "$(dirname -- "$SCRIPT_DIR")")")
GLOBAL_SKILLS="$SOURCE_ROOT/global-skills"

BRIEF=0
INTENT=
START_DIR=
while (($#)); do
  case $1 in
    --brief) BRIEF=1; shift ;;
    --intent) INTENT=${2:-}; shift 2 ;;
    --intent=*) INTENT=${1#*=}; shift ;;
    --) shift; break ;;
    -*) printf '未知选项: %s\n' "$1" >&2; exit 2 ;;
    *) START_DIR=$1; shift ;;
  esac
done
START_DIR=${START_DIR:-$PWD}

# 目录角色最先判定：它决定能否提议项目初始化与写入边界，先于其它检查
HOME_REAL=$(realpath -m -- "$HOME")

# 一次性任务常用目录：优先读 XDG 配置（含本地化名称），再回退英文/中文默认名
xdg_user_dir() {
  local key=$1 fallback=$2 value=
  if [[ -r $HOME/.config/user-dirs.dirs ]]; then
    value=$(sed -n "s/^${key}=\"\(.*\)\"\$/\1/p" "$HOME/.config/user-dirs.dirs" | head -n 1)
    value=${value//\$HOME/$HOME}
  fi
  printf '%s\n' "${value:-$HOME/$fallback}"
}

TARGET=$(realpath -m -- "$START_DIR")
ONE_OFF=
for d in \
  "$(xdg_user_dir XDG_DESKTOP_DIR Desktop)" \
  "$(xdg_user_dir XDG_DOWNLOAD_DIR Downloads)" \
  "$(xdg_user_dir XDG_DOCUMENTS_DIR Documents)" \
  "$HOME/桌面" "$HOME/下载" "$HOME/文档"; do
  d=$(realpath -m -- "$d")
  [[ -n $d && $d != "$HOME_REAL" ]] || continue
  if [[ $TARGET == "$d" || $TARGET == "$d"/* ]]; then
    ONE_OFF=$d
    break
  fi
done

REPO=
case "$TARGET" in
  /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
    ROLE=系统目录 ROLE_NOTE='不做项目初始化，按 system 技能最小改动' ;;
  "$HOME_REAL"|"$HOME_REAL"/.[!.]*)
    ROLE=用户特殊目录 ROLE_NOTE='不按项目初始化，本次临时加载，不写项目文件' ;;
  *)
    if [[ -n $ONE_OFF ]]; then
      ROLE=一次性任务目录
      if git -C "$TARGET" rev-parse --show-toplevel >/dev/null 2>&1; then
        ROLE_NOTE='一次性任务常用目录，含 git 仓库也默认临时加载'
      else
        ROLE_NOTE='一次性任务常用目录，临时加载，不做项目初始化'
      fi
    elif REPO=$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null); then
      ROLE=项目仓库 ROLE_NOTE=可做项目初始化
    else
      REPO=
      ROLE=非项目目录 ROLE_NOTE=只做本次任务，不建项目文件
    fi ;;
esac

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

# 未初始化：缺 AGENTS.md、三条固定约定（自动记录 / 自动提交 / 会话外改动）或项目技能任一即视为未初始化
has_agent_rules() {
  [[ -f $1 ]] &&
    grep -q '^## 自动记录' "$1" 2>/dev/null &&
    grep -q '^## 自动提交' "$1" 2>/dev/null &&
    grep -q '会话外改动' "$1" 2>/dev/null
}

INITED=是
if [[ -n $REPO ]] &&
  has_agent_rules "$REPO/AGENTS.md" &&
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
fi

# 用户意图：首句关键词判临时/长期，覆盖仓库基线
INTENT_KIND=未明
INTENT_BASIS=
if [[ -n $INTENT ]]; then
  TEXT=$(tr '[:upper:]' '[:lower:]' <<<"$INTENT")
  if [[ $TEXT == *不用初始化* || $TEXT == *不要初始化* || $TEXT == *不需要初始化* ||
    $TEXT == *无需初始化* || $TEXT == *别初始化* ]]; then
    INTENT_KIND=临时 INTENT_BASIS=明确不初始化
  else
    LONG_SCORE=0 TEMP_SCORE=0 LONG_HIT= TEMP_HIT=
    for w in 初始化 新建项目 新项目 建个项目 搭个项目 起个项目 建仓库 新仓库 长期 持续维护 正式项目 团队协作 工程化 产品化 上线 部署 发布 重构 init initialize long-term; do
      [[ $TEXT == *"$w"* ]] && { ((LONG_SCORE += 1)); LONG_HIT=$w; }
    done
    for w in 临时 一次性 单次 就这一次 用完就删 随便 快速弄 简单弄 小脚本 练手 试试 看一眼 改个配置 备份 迁移 清理 顺手 temp temporary one-off; do
      [[ $TEXT == *"$w"* ]] && { ((TEMP_SCORE += 1)); TEMP_HIT=$w; }
    done
    if ((LONG_SCORE > 0 && LONG_SCORE >= TEMP_SCORE)); then
      INTENT_KIND=长期 INTENT_BASIS="关键词「$LONG_HIT」"
    elif ((TEMP_SCORE > 0)); then
      INTENT_KIND=临时 INTENT_BASIS="关键词「$TEMP_HIT」"
    fi
  fi
fi

# 最终建议：用户意图优先，未明时用仓库基线
case $INTENT_KIND in
  长期) FINAL_TEXT=完整初始化 ;;
  临时) FINAL_TEXT=临时加载，不做全量初始化 ;;
  *)
    case $TYPE in
      软件项目) FINAL_TEXT=完整初始化 ;;
      待确认) FINAL_TEXT=询问用户 ;;
      *) FINAL_TEXT=临时加载，不做全量初始化 ;;
    esac ;;
esac

if ((BRIEF)); then
  printf '仓库：%s\n' "$SOURCE_ROOT"
  if [[ -n $REPO ]]; then
    if [[ $REPO == "$TARGET" ]]; then
      printf '启动目录：项目仓库（%s），%s\n' "$REPO" "$ROLE_NOTE"
    else
      printf '启动目录：项目仓库（%s），从子目录 %s 启动，%s\n' "$REPO" "$TARGET" "$ROLE_NOTE"
    fi
  else
    printf '启动目录：%s（%s）\n' "$ROLE" "$ROLE_NOTE"
  fi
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
    has_agent_rules "$REPO/AGENTS.md" && RULES=是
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
    printf '项目类型：%s（%s）→ %s（意图：%s）\n' "$TYPE" "$TYPE_BASIS" "$FINAL_TEXT" "$INTENT_KIND"
    printf '项目：AGENTS.md %s，rules %s，copilot %s，技能 %s，gitignore %s，未初始化 %s\n' \
      "$AGENTS" "$RULES" "$COPILOT" "$SKILLS" "$IGNORE" "$INITED"
    printf '可选文档：README %s，docs %s\n' "$README" "$DOCS"
    printf '下一步：判场景技能（学习/开发/系统/创作），见 references/skill-loading.md\n'
  else
    if [[ $ROLE == 系统目录 ]]; then
      printf '下一步：按 system 技能最小改动，不做项目初始化\n'
    else
      printf '下一步：临时加载，不做项目初始化，见 references/path-safety.md\n'
    fi
  fi
  exit 0
fi

printf '仓库：%s\n' "$SOURCE_ROOT"

printf '\n## 启动目录\n'
printf '角色：%s\n' "$ROLE"
printf '结论：%s\n' "$ROLE_NOTE"
[[ -n $REPO && $REPO != "$TARGET" ]] && printf '子目录：%s\n' "$TARGET"
[[ -n $REPO ]] && printf '仓库根：%s\n' "$REPO"

printf '\n## 全局提示词\n'
printf '%s\n' "$DETECT_OUT"
printf 'detect_exit=%d\n' "$DETECT_RC"

printf '\n## 全局技能\n'
if [[ $GS_STATE == 指向别处 ]]; then
  printf '状态：指向别处（%s）\n' "$GS_LINK"
else
  printf '状态：%s\n' "$GS_STATE"
fi

if [[ -n $REPO ]]; then
  printf '\n## 项目类型\n'
  printf '类型：%s（%s）\n' "$TYPE" "$TYPE_BASIS"
  if [[ -n $INTENT ]]; then
    printf '用户意图：%s（%s）\n' "$INTENT_KIND" "${INTENT_BASIS:-无关键词}"
  else
    printf '用户意图：未提供（按仓库基线）\n'
  fi
  printf '建议：%s\n' "$FINAL_TEXT"
fi

count_lines() { awk 'END { print NR }' "$1" 2>/dev/null || printf '0\n'; }

if [[ -n $REPO ]]; then
  printf '\n## 项目提示词\n'
  if [[ -f $REPO/AGENTS.md ]]; then
    printf 'AGENTS.md：存在（%s 行）\n' "$(count_lines "$REPO/AGENTS.md")"
  else
    printf 'AGENTS.md：缺失\n'
  fi
  has_agent_rules "$REPO/AGENTS.md" && printf 'rules-ok：是\n' || printf 'rules-ok：否\n'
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
