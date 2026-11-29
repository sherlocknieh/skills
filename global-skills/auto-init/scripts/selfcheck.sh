#!/usr/bin/env bash
# auto-init 自检：一次打印问候/测试场景需要的全部事实（只读，不写任何文件）
# 用法: selfcheck.sh [启动目录]
set -uo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd -P)
SOURCE_ROOT=$(dirname -- "$(dirname -- "$(dirname -- "$SCRIPT_DIR")")")
GLOBAL_SKILLS="$SOURCE_ROOT/global-skills"
START_DIR=${1:-$PWD}

printf '仓库：%s\n' "$SOURCE_ROOT"

printf '\n## Agent\n'
"$SCRIPT_DIR/install-agents.sh" --detect
DETECT_RC=$?
printf 'detect_exit=%d\n' "$DETECT_RC"

printf '\n## 全局技能链接\n'
GS_LINK=$(readlink -f "$HOME/.agents/skills/global-skills" 2>/dev/null || true)
if [[ -z $GS_LINK ]]; then
  printf '状态：未建链接\n'
elif [[ $GS_LINK == "$GLOBAL_SKILLS" ]]; then
  printf '状态：已就位\n'
else
  printf '状态：指向别处（%s）\n' "$GS_LINK"
fi

printf '\n## 启动目录\n'
HOME_REAL=$(realpath -m -- "$HOME")
TARGET=$(realpath -m -- "$START_DIR")
REPO=
case "$TARGET" in
  /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
    ROLE=系统目录 ;;
  "$HOME_REAL"|"$HOME_REAL/.config"|"$HOME_REAL/.config/"*|\
  "$HOME_REAL/.local"|"$HOME_REAL/.local/"*|\
  "$HOME_REAL/.cache"|"$HOME_REAL/.cache/"*|\
  "$HOME_REAL/.agents"|"$HOME_REAL/.agents/"*)
    ROLE=用户特殊目录 ;;
  *)
    if REPO=$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null); then
      ROLE=项目仓库
    else
      REPO=
      ROLE=非项目目录
    fi ;;
esac
printf '角色：%s\n' "$ROLE"
[[ -n $REPO && $REPO != "$TARGET" ]] && printf '子目录：%s\n' "$TARGET"
[[ -n $REPO ]] && printf '仓库根：%s\n' "$REPO"

if [[ -n $REPO ]]; then
  printf '\n## 项目\n'
  mapfile -t CHANGES < <(git -C "$REPO" status --short)
  printf '未提交改动：%d\n' "${#CHANGES[@]}"
  SHOWN=0
  for LINE in "${CHANGES[@]}"; do
    ((SHOWN >= 3)) && break
    printf '  %s\n' "$LINE"
    ((SHOWN += 1))
  done
  [[ -d $REPO/.agents/skills ]] && printf 'skills-ok：是\n' || printf 'skills-ok：否\n'
  grep -q '^## 自动提交' "$REPO/AGENTS.md" 2>/dev/null && printf 'rules-ok：是\n' || printf 'rules-ok：否\n'
  if [[ -L $REPO/.github/copilot-instructions.md ]] &&
    [[ $(readlink -- "$REPO/.github/copilot-instructions.md") == ../AGENTS.md ]]; then
    printf 'copilot-ok：是\n'
  else
    printf 'copilot-ok：否\n'
  fi
fi

exit 0
