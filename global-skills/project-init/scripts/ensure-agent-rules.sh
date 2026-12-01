#!/usr/bin/env bash
# project-init: 补项目 AGENTS.md 缺失的「自动记录」「自动提交」「会话外改动」三条约定（幂等，不改已有正文）
# 用法: ensure-agent-rules.sh [--dry-run] [启动目录]
set -euo pipefail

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

TARGET=$(realpath -m -- "$START_DIR")
if REPO=$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null); then
  TARGET=$REPO
fi
cd -- "$TARGET"

if [[ ! -e AGENTS.md && ! -L AGENTS.md ]]; then
  printf '错误：%s 缺少 AGENTS.md，先建项目 AGENTS.md\n' "$TARGET" >&2
  exit 1
fi

RECORD_SECTION='## 自动记录

- 每轮改动完成后，询问是否把获得的新信息、新状态写入文档。'

COMMIT_SECTION='## 自动提交

- 仅 git 仓库适用；当前目录不是 git 仓库时跳过提交询问。
- 每轮改动完成后弹窗询问是否提交。
- 提交前确认会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。
- 仓库有发布脚本时走发布脚本，不先单独 `git commit`。'

EXT_BULLET='- 提交前确认会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。'

CHANGED=0
add_record=0
add_commit=0
add_ext=0
grep -q '^## 自动记录' AGENTS.md || add_record=1
if ! grep -q '^## 自动提交' AGENTS.md; then
  add_commit=1
elif ! grep -q '会话外改动' AGENTS.md; then
  add_ext=1
fi

if ((DRY_RUN)); then
  ((add_record)) && printf '将补：%s/AGENTS.md 的「自动记录」小节\n' "$TARGET"
  ((add_commit)) && printf '将补：%s/AGENTS.md 的「自动提交」小节\n' "$TARGET"
  ((add_ext)) && printf '将补：%s/AGENTS.md 的「会话外改动」条目\n' "$TARGET"
  ((add_record || add_commit || add_ext)) || printf '已就位：%s/AGENTS.md 三条约定齐全\n' "$TARGET"
  exit 0
fi

if ((add_record)); then
  printf '\n%s\n' "$RECORD_SECTION" >> AGENTS.md
  printf '已补「自动记录」：%s/AGENTS.md\n' "$TARGET"
  CHANGED=1
fi

if ((add_commit)); then
  printf '\n%s\n' "$COMMIT_SECTION" >> AGENTS.md
  printf '已补「自动提交」：%s/AGENTS.md\n' "$TARGET"
  CHANGED=1
elif ((add_ext)); then
  TMP=AGENTS.md.ensure-rules.$$
  awk -v bullet="$EXT_BULLET" '
    /^## / && started && !done { print bullet; print ""; done = 1 }
    { print }
    /^## 自动提交/ { started = 1 }
    END { if (started && !done) { print ""; print bullet } }
  ' AGENTS.md >"$TMP"
  mv -- "$TMP" AGENTS.md
  printf '已补「会话外改动」条目：%s/AGENTS.md\n' "$TARGET"
  CHANGED=1
fi

((CHANGED)) || printf '已就位：%s/AGENTS.md 三条约定齐全\n' "$TARGET"
