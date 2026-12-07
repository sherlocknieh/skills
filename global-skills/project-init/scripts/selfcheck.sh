#!/usr/bin/env bash
# 只读自检：仓库、目录角色、全局提示词与技能、项目准备度。
# 判定与汇报格式见 ../references/selfcheck.md；不写任何文件。
set -uo pipefail

MARKER="GLOBAL-MARKER"
BRIEF=0
INTENT=""
START=""

while [ $# -gt 0 ]; do
  case $1 in
    --brief) BRIEF=1 ;;
    --intent) shift; INTENT=${1:-} ;;
    --intent=*) INTENT=${1#--intent=} ;;
    -h|--help) sed -n '2,3p' "$0" | sed 's/^# //'; exit 0 ;;
    *) START=$1 ;;
  esac
  shift
done

# ---------------------------------------------------------------- 路径

physical() { ( cd -- "$1" 2>/dev/null && pwd -P ); }

resolve() {
  local p=$1
  if [ -d "$p" ]; then physical "$p" && return; fi
  local d b
  d=$(dirname -- "$p"); b=$(basename -- "$p")
  printf '%s/%s\n' "$(physical "$d" || printf '%s' "$d")" "$b"
}

find_root() {
  local dir
  dir=$(physical "$1") || return 1
  while [ -n "$dir" ]; do
    if [ -f "$dir/GLOBAL.md" ] && [ -d "$dir/global-skills" ]; then
      printf '%s\n' "$dir"; return 0
    fi
    [ "$dir" = "/" ] && break
    dir=$(dirname -- "$dir")
  done
  return 1
}

short() {
  local path=$1 home=$2
  case $path in
    "$home") printf '~\n' ;;
    "$home"/*) printf '~/%s\n' "${path#"$home"/}" ;;
    *) printf '%s\n' "$path" ;;
  esac
}

under() {
  local p s
  p=$(resolve "$1"); s=$(resolve "$2")
  [ "$p" = "$s" ] && return 0
  case $p in "$s"/*) return 0 ;; esac
  return 1
}

# 链接状态：linked（同源）/ other（指向别处或实体）/ missing
link_state() {
  local path=$1 src=$2 target
  if [ -L "$path" ]; then
    target=$(readlink "$path")
    case $target in
      /*) ;;
      *) target=$(dirname -- "$path")/$target ;;
    esac
    if [ "$(resolve "$target")" = "$(resolve "$src")" ]; then
      printf 'linked\n'
    else
      printf 'other\n'
    fi
    return
  fi
  if [ -e "$path" ]; then
    if [ "$path" -ef "$src" ]; then printf 'linked\n'; else printf 'other\n'; fi
    return
  fi
  printf 'missing\n'
}

link_target() {
  [ -L "$1" ] && readlink -- "$1"
}

# ---------------------------------------------------------------- 目录角色

is_system_dir() {
  case $1 in
    /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*) return 0 ;;
  esac
  return 1
}

role_of() {
  local target=$1 repo=$2 home=$3 parent name
  if is_system_dir "$(resolve "$target")"; then
    ROLE="系统目录"; NOTE="不做项目初始化，按 system 技能最小改动"; return
  fi
  parent=$(dirname -- "$target"); name=$(basename -- "$target")
  if [ "$target" = "$home" ] || { [ "$parent" = "$home" ] && [ "${name#.}" != "$name" ]; }; then
    ROLE="用户特殊目录"; NOTE="不按项目初始化，本次临时加载，不写项目文件"; return
  fi
  local d
  for d in Desktop Documents Downloads 桌面 文档 下载; do
    if under "$target" "$home/$d"; then
      ROLE="一次性任务目录"
      if [ -n "$repo" ]; then NOTE="一次性任务常用目录，含 git 仓库也默认临时加载"
      else NOTE="一次性任务常用目录，临时加载，不做项目初始化"; fi
      return
    fi
  done
  if [ -n "$repo" ]; then ROLE="项目仓库"; NOTE="可做项目初始化"; return; fi
  ROLE="非项目目录"; NOTE="只做本次任务，不建项目文件"
}

# ---------------------------------------------------------------- Agent

AGENT_KEYS=(opencode claude codex copilot gemini pi dsh)
AGENT_LABELS=(opencode claude codex "vscode copilot" gemini pi "deepseek harness")
AGENT_CLUES=("OPENCODE" "CLAUDECODE CLAUDE_CODE_ENTRYPOINT" "CODEX_HOME CODEX_SANDBOX" "COPILOT_CLI COPILOT_HOME" "GEMINI_CLI" "PI_CODING_AGENT" "DSH_HOME DSH_PROFILE")

agent_home() {
  case $1 in
    opencode) printf '%s/.config/opencode\n' "$HOME" ;;
    claude) printf '%s/.claude\n' "$HOME" ;;
    codex) printf '%s/.codex\n' "$HOME" ;;
    copilot) printf '%s/.copilot\n' "$HOME" ;;
    gemini) printf '%s/.gemini\n' "$HOME" ;;
    pi) printf '%s/.pi/agent\n' "$HOME" ;;
    dsh) printf '%s/.dsh\n' "$HOME" ;;
  esac
}

agent_file() {
  case $1 in
    opencode) printf '%s/.config/opencode/AGENTS.md\n' "$HOME" ;;
    claude) printf '%s/.claude/CLAUDE.md\n' "$HOME" ;;
    codex) printf '%s/.codex/AGENTS.md\n' "$HOME" ;;
    copilot) printf '%s/.copilot/copilot-instructions.md\n' "$HOME" ;;
    gemini) printf '%s/.gemini/GEMINI.md\n' "$HOME" ;;
    pi) printf '%s/.pi/agent/AGENTS.md\n' "$HOME" ;;
    dsh) printf '%s/.dsh/AGENTS.md\n' "$HOME" ;;
  esac
}

normalize_agent() {
  local key
  key=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
  case $key in
    claude-code) key=claude ;;
    github-copilot|copilot-cli|vscode-copilot) key=copilot ;;
    gemini-cli) key=gemini ;;
    pi-coding-agent) key=pi ;;
    deepseek-harness) key=dsh ;;
  esac
  printf '%s\n' "$key"
}

agent_index() {
  local i
  for i in "${!AGENT_KEYS[@]}"; do
    [ "${AGENT_KEYS[$i]}" = "$1" ] && { printf '%s\n' "$i"; return 0; }
  done
  return 1
}

detect_agent() {
  DET_KEY=""; DET_LABEL=""; DET_FILE=""; DET_EVIDENCE=""
  local raw idx var word hint
  for var in SKILLKIT_AGENT AGENTS_INIT_AGENT; do
    raw=${!var:-}
    [ -n "$raw" ] || continue
    if idx=$(agent_index "$(normalize_agent "$raw")"); then
      DET_KEY=${AGENT_KEYS[$idx]}; DET_LABEL=${AGENT_LABELS[$idx]}
      DET_FILE=$(agent_file "$DET_KEY"); DET_EVIDENCE="环境变量 $var"
    else
      DET_EVIDENCE="$var=$raw（不在内置表）"
    fi
    return
  done
  hint=${AI_AGENT:-}
  if [ -n "$hint" ]; then
    local words
    words=$(printf '%s' "$hint" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' ' ')
    for word in $words; do
      if idx=$(agent_index "$word"); then
        DET_KEY=${AGENT_KEYS[$idx]}; DET_LABEL=${AGENT_LABELS[$idx]}
        DET_FILE=$(agent_file "$DET_KEY"); DET_EVIDENCE="环境变量 AI_AGENT=$hint"
        return
      fi
    done
    DET_EVIDENCE="AI_AGENT=$hint（不在内置表）"
    return
  fi
  local i clue
  for i in "${!AGENT_KEYS[@]}"; do
    for clue in ${AGENT_CLUES[$i]}; do
      if [ -n "${!clue:-}" ]; then
        DET_KEY=${AGENT_KEYS[$i]}; DET_LABEL=${AGENT_LABELS[$i]}
        DET_FILE=$(agent_file "$DET_KEY"); DET_EVIDENCE="环境变量 $clue"
        return
      fi
    done
  done
  DET_EVIDENCE="未识别到已知 Agent"
}

# ---------------------------------------------------------------- 项目画像

project_type() {
  local repo=$1 listing n=0 md=0 src=0 base hint="" f
  listing=$(git -C "$repo" ls-files --cached --others --exclude-standard 2>/dev/null)
  if [ -n "$listing" ]; then
    n=$(printf '%s\n' "$listing" | grep -c .)
    md=$(printf '%s\n' "$listing" | grep -ci '\.md$')
    src=$(printf '%s\n' "$listing" | grep -ciE '\.(sh|py|js|ts|tsx|jsx|go|rs|c|h|cpp|java|rb|php|lua|conf|toml|yaml|yml|json)$')
  fi
  for f in package.json pyproject.toml Cargo.toml go.mod Gemfile pom.xml build.gradle CMakeLists.txt Makefile; do
    if [ -f "$repo/$f" ]; then
      PTYPE="软件项目"; PBASIS="构建清单 $f"; return
    fi
  done
  base=$(basename -- "$repo" | tr '[:upper:]' '[:lower:]')
  case $base in
    *dotfiles*|*config*) hint="配置仓库" ;;
    *notes*|*wiki*|*docs*|*blog*) hint="文档仓库" ;;
    *scripts*) hint="脚本仓库" ;;
  esac
  if [ -n "$hint" ]; then PTYPE=$hint; PBASIS="路径名 $base"; return; fi
  if [ "$n" -eq 0 ]; then PTYPE="空仓库"; PBASIS="暂无跟踪文件"; return; fi
  if [ "$n" -le 20 ]; then PTYPE="简单仓库"; PBASIS="$n 个文件，无构建清单"; return; fi
  if [ $((md * 10)) -ge $((n * 6)) ]; then PTYPE="文档仓库"; PBASIS="$n 个文件，文档 $md 个"; return; fi
  if [ $((src * 2)) -ge "$n" ]; then PTYPE="脚本/配置"; PBASIS="$n 个文件，脚本配置 $src 个"; return; fi
  PTYPE="待确认"; PBASIS="$n 个文件，无明确主类型"
}

intent_kind() {
  local text kind
  text=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  for kind in 不用初始化 不要初始化 不需要初始化 无需初始化 别初始化; do
    case $text in *"$kind"*) IKIND="临时"; IBASIS="明确不初始化"; return ;; esac
  done
  local long_words=(初始化 新建项目 新项目 建个项目 搭个项目 起个项目 建仓库 新仓库 长期 持续维护 正式项目 团队协作 工程化 产品化 上线 部署 发布 重构 init initialize long-term)
  local temp_words=(临时 一次性 单次 就这一次 用完就删 随便 快速弄 简单弄 小脚本 练手 试试 看一眼 改个配置 备份 迁移 清理 顺手 temp temporary one-off)
  local lh=() th=() w
  for w in "${long_words[@]}"; do case $text in *"$w"*) lh+=("$w") ;; esac; done
  for w in "${temp_words[@]}"; do case $text in *"$w"*) th+=("$w") ;; esac; done
  if [ ${#lh[@]} -gt 0 ] && [ ${#lh[@]} -ge ${#th[@]} ]; then
    IKIND="长期"; IBASIS="关键词「${lh[0]}」"; return
  fi
  if [ ${#th[@]} -gt 0 ]; then IKIND="临时"; IBASIS="关键词「${th[0]}」"; return; fi
  IKIND="未明"; IBASIS=""
}

final_advice() {
  case $1 in
    长期) printf '完整初始化\n'; return ;;
    临时) printf '临时加载，不做全量初始化\n'; return ;;
  esac
  case $2 in
    软件项目) printf '完整初始化\n' ;;
    待确认) printf '询问用户\n' ;;
    *) printf '临时加载，不做全量初始化\n' ;;
  esac
}

rules_ok() {
  local file=$1
  [ -f "$file" ] || return 1
  grep -qF '## 自动记录' "$file" && grep -qF '## 自动提交' "$file" && grep -qF '会话外改动' "$file"
}

line_count() { [ -f "$1" ] && awk 'END{print NR+0}' "$1" || printf '0\n'; }

# ---------------------------------------------------------------- 主流程

SCRIPT_DIR=$(physical "$(dirname -- "$0")") || SCRIPT_DIR=$PWD
ROOT=$(find_root "$SCRIPT_DIR") || { printf '错误: 找不到仓库根（需含 GLOBAL.md 与 global-skills/）\n' >&2; exit 2; }
HOME_DIR=$(physical "${HOME:-~}")

[ -n "$START" ] || START=$PWD
TARGET=$(resolve "$START")
REPO=$(git -C "$TARGET" rev-parse --show-toplevel 2>/dev/null)
[ -n "$REPO" ] && REPO=$(physical "$REPO")

role_of "$TARGET" "$REPO" "$HOME_DIR"
detect_agent

case $(link_state "$HOME_DIR/.agents/skills/global-skills" "$ROOT/global-skills") in
  linked) GS_STATE="已就位" ;;
  other) GS_STATE="指向别处（$(link_target "$HOME_DIR/.agents/skills/global-skills" || printf '%s' "$HOME_DIR/.agents/skills/global-skills")）" ;;
  *) GS_STATE="未建链接" ;;
esac

prompt_state() {
  local file=$1 label
  case $(link_state "$file" "$ROOT/GLOBAL.md") in
    linked) label="已链接" ;;
    other) label="指向别处" ;;
    *) label="未建链接" ;;
  esac
  printf '%s\n' "$label"
}

if [ "$BRIEF" -eq 1 ]; then
  printf '仓库：%s\n' "$ROOT"
  if [ -n "$REPO" ]; then
    if [ "$REPO" = "$TARGET" ]; then
      printf '启动目录：项目仓库（%s），%s\n' "$REPO" "$NOTE"
    else
      printf '启动目录：项目仓库（%s），从子目录 %s 启动，%s\n' "$REPO" "$TARGET" "$NOTE"
    fi
  else
    printf '启动目录：%s（%s），%s\n' "$TARGET" "$ROLE" "$NOTE"
  fi

  if [ -n "$DET_KEY" ]; then
    printf '全局提示词：%s %s，全局指令 %s（生效看上下文有无 %s）\n' \
      "$DET_LABEL" "$(prompt_state "$DET_FILE")" "$(short "$DET_FILE" "$HOME_DIR")" "$MARKER"
  else
    printf '全局提示词：未识别 Agent（%s）\n' "$DET_EVIDENCE"
  fi
  printf '全局技能：%s\n' "$GS_STATE"

  if [ -n "$REPO" ]; then
    project_type "$REPO"
    intent_kind "$INTENT"
    printf '项目类型：%s（%s）→ %s（意图：%s）\n' "$PTYPE" "$PBASIS" "$(final_advice "$IKIND" "$PTYPE")" "$IKIND"

    local_agents="$REPO/AGENTS.md"
    lines=$(line_count "$local_agents")
    skills_dir="$REPO/.agents/skills"
    if git -C "$REPO" check-ignore -q -- .agents/skills/ 2>/dev/null; then ignored=是; else ignored=否; fi
    if rules_ok "$local_agents"; then rules=是; else rules=否; fi
    if [ "$(link_state "$REPO/.github/copilot-instructions.md" "$local_agents")" = "linked" ]; then copilot=是; else copilot=否; fi
    if [ -e "$skills_dir" ] || [ -L "$skills_dir" ]; then skills=是; else skills=否; fi
    if [ "$rules" = 是 ] && [ "$skills" = 是 ]; then uninit=否; else uninit=是; fi
    if [ "$lines" -gt 0 ]; then agents_text="$lines 行"; else agents_text=缺失; fi
    printf '项目：AGENTS.md %s，rules %s，copilot %s，技能 %s，gitignore %s，未初始化 %s\n' \
      "$agents_text" "$rules" "$copilot" "$skills" "$ignored" "$uninit"

    if [ -f "$REPO/README.md" ]; then readme_text="$(line_count "$REPO/README.md") 行"; else readme_text=缺失; fi
    if [ -d "$REPO/docs" ]; then docs_text="$(find "$REPO/docs" -type f | wc -l | tr -d ' ') 个文件"; else docs_text=缺失; fi
    printf '可选文档：README %s，docs %s\n' "$readme_text" "$docs_text"
    printf '下一步：判场景技能（学习/开发/系统/创作），见 references/loading.md\n'
  elif [ "$ROLE" = "系统目录" ]; then
    printf '下一步：按 system 技能最小改动，不做项目初始化\n'
  else
    printf '下一步：临时加载，不做项目初始化，见 references/safety.md\n'
  fi
  exit 0
fi

printf '仓库：%s\n' "$ROOT"
printf '\n## 启动目录\n角色：%s\n结论：%s\n' "$ROLE" "$NOTE"
if [ -n "$REPO" ]; then
  [ "$REPO" != "$TARGET" ] && printf '子目录：%s\n' "$TARGET"
  printf '仓库根：%s\n' "$REPO"
fi

printf '\n## 全局提示词\n'
if [ -n "$DET_KEY" ]; then
  printf '当前 Agent：%s\n依据：%s\n状态：内置\n' "$DET_LABEL" "$DET_EVIDENCE"
  printf '全局指令：%s（%s）\n' "$(short "$DET_FILE" "$HOME_DIR")" "$(prompt_state "$DET_FILE")"
else
  printf '当前 Agent：未识别\n依据：%s\n' "$DET_EVIDENCE"
fi
printf '全局提示词加载：由 Agent 识别 %s 判断（脚本只能报告链接状态）\n' "$MARKER"

printf '\n## 全局技能\n状态：%s\n' "$GS_STATE"

if [ -z "$REPO" ]; then
  printf '\n## 结论\n'
  if [ "$ROLE" = "系统目录" ]; then
    printf '下一步：按 system 技能最小改动\n'
  else
    printf '下一步：临时加载，不做项目初始化\n'
  fi
  exit 0
fi

project_type "$REPO"
intent_kind "$INTENT"
printf '\n## 项目类型\n类型：%s（%s）\n' "$PTYPE" "$PBASIS"
if [ -n "$INTENT" ]; then
  printf '用户意图：%s（%s）\n' "$IKIND" "${IBASIS:-无关键词}"
else
  printf '用户意图：未提供（按仓库基线）\n'
fi
printf '建议：%s\n' "$(final_advice "$IKIND" "$PTYPE")"

local_agents="$REPO/AGENTS.md"
printf '\n## 项目提示词\n'
if [ -f "$local_agents" ]; then
  printf 'AGENTS.md：存在（%s 行）\n' "$(line_count "$local_agents")"
else
  printf 'AGENTS.md：缺失\n'
fi
if rules_ok "$local_agents"; then printf 'rules-ok：是\n'; else printf 'rules-ok：否\n'; fi
skills_dir="$REPO/.agents/skills"
if rules_ok "$local_agents" && { [ -e "$skills_dir" ] || [ -L "$skills_dir" ]; }; then
  printf '未初始化：否\n'
else
  printf '未初始化：是\n'
fi
if [ "$(link_state "$REPO/.github/copilot-instructions.md" "$local_agents")" = "linked" ]; then
  printf 'copilot-ok：是\n'
else
  printf 'copilot-ok：否\n'
fi

printf '\n## 项目技能\n'
if [ -L "$skills_dir" ]; then
  printf '.agents/skills：链接 → %s\nskills-ok：是\n' "$(link_target "$skills_dir")"
elif [ -d "$skills_dir" ]; then
  printf '.agents/skills：目录（%s 个技能）\nskills-ok：是\n' "$(find "$skills_dir" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
else
  printf '.agents/skills：未建\nskills-ok：否\n'
fi
if git -C "$REPO" check-ignore -q -- .agents/skills/ 2>/dev/null; then
  printf 'gitignore-ok：是\n'
else
  printf 'gitignore-ok：否\n'
fi

printf '\n## 项目基本情况\n项目路径：%s\n' "$TARGET"
branch=$(git -C "$REPO" branch --show-current 2>/dev/null)
printf 'git 分支：%s\n' "${branch:-（游离）}"
changes=$(git -C "$REPO" status --short 2>/dev/null)
if [ -n "$changes" ]; then
  change_n=$(printf '%s\n' "$changes" | grep -c .)
else
  change_n=0
fi
printf '未提交改动：%s\n' "$change_n"
[ "$change_n" -gt 0 ] && printf '%s\n' "$changes" | head -n 3 | sed 's/^/  /'
if [ -f "$REPO/.gitignore" ]; then
  printf '.gitignore：存在（%s 行）\n' "$(line_count "$REPO/.gitignore")"
else
  printf '.gitignore：缺失\n'
fi
if [ -f "$REPO/README.md" ]; then
  printf 'README.md：存在（%s 行）\n' "$(line_count "$REPO/README.md")"
else
  printf 'README.md：缺失\n'
fi
if [ -d "$REPO/docs" ]; then
  printf 'docs：存在（%s 个文件）\n' "$(find "$REPO/docs" -type f | wc -l | tr -d ' ')"
else
  printf 'docs：缺失\n'
fi
