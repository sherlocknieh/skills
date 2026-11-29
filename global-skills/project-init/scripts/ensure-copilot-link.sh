#!/usr/bin/env bash
# project-init: 补建 <项目>/.github/copilot-instructions.md -> ../AGENTS.md（幂等，只处理这一条链接）
# 用法: ensure-copilot-link.sh [--dry-run] [启动目录]
set -euo pipefail

LINK=.github/copilot-instructions.md
DRY_RUN=0
START_DIR=
while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) sed -n '2p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) printf '未知选项: %s\n' "$1" >&2; exit 2 ;;
    *) START_DIR=$1; shift ;;
  esac
done
START_DIR=${START_DIR:-$PWD}

HOME_REAL=$(realpath -m -- "$HOME")
TARGET=$(realpath -m -- "$START_DIR")
case "$TARGET" in
  /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
    printf '拒绝：%s 是系统目录，不建项目链接\n' "$TARGET" >&2
    exit 1 ;;
  "$HOME_REAL"|"$HOME_REAL/.config"|"$HOME_REAL/.config/"*|\
  "$HOME_REAL/.local"|"$HOME_REAL/.local/"*|\
  "$HOME_REAL/.cache"|"$HOME_REAL/.cache/"*|\
  "$HOME_REAL/.agents"|"$HOME_REAL/.agents/"*)
    printf '拒绝：%s 是用户特殊目录，不建项目链接\n' "$TARGET" >&2
    exit 1 ;;
esac

if REPO=$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null); then
  TARGET=$REPO
fi
cd -- "$TARGET"

if [[ ! -e AGENTS.md && ! -L AGENTS.md ]]; then
  printf '错误：%s 缺少 AGENTS.md，先建项目 AGENTS.md\n' "$TARGET" >&2
  exit 1
fi

if [[ -L $LINK && $(readlink -- "$LINK") == ../AGENTS.md ]]; then
  printf '已就位：%s -> ../AGENTS.md\n' "$LINK"
  exit 0
fi

if ((DRY_RUN)); then
  printf '将建链接：%s/%s -> ../AGENTS.md\n' "$TARGET" "$LINK"
  exit 0
fi

mkdir -p .github
if [[ -e $LINK && ! -L $LINK ]]; then
  BAK="$LINK.bak.$(date +%F)"
  I=1
  while [[ -e $BAK ]]; do
    BAK="$LINK.bak.$(date +%F).$I"
    ((I += 1))
  done
  mv -- "$LINK" "$BAK"
  printf '已备份实体文件：%s/%s\n' "$TARGET" "$BAK"
fi
ln -sfn ../AGENTS.md "$LINK"
if [[ $(readlink -- "$LINK") != ../AGENTS.md ]]; then
  printf '失败：%s 未指向 ../AGENTS.md\n' "$LINK" >&2
  exit 1
fi

if ! grep -qxF '.github/copilot-instructions.md' .gitignore 2>/dev/null; then
  [[ -s .gitignore ]] && printf '\n' >> .gitignore
  printf '# Copilot 本地链接（VS Code Copilot 会话自检恢复，不入库）\n.github/copilot-instructions.md\n' >> .gitignore
  printf '已写入 .gitignore 忽略项\n'
fi
if git rev-parse --git-dir >/dev/null 2>&1; then
  git rm --cached --ignore-unmatch "$LINK" >/dev/null 2>&1 || true
fi

printf '已建链接：%s/%s -> ../AGENTS.md\n' "$TARGET" "$LINK"
