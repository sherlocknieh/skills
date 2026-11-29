#!/usr/bin/env bash
# auto-init: 把仓库根目录的 GLOBAL-AGENTS.md 符号链接到 Agent 的全局指令路径，或用 --uninstall 移除
# 全局提示词安装脚本；装/卸哪些 Agent 由 references/install-global.md 里的弹窗询问用户。
set -euo pipefail

if ((BASH_VERSINFO[0] < 4)); then
  echo "需要 bash 4 及以上版本" >&2
  exit 1
fi

SCRIPT_DIR=$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd -P)
SOURCE_ROOT=$(dirname -- "$(dirname -- "$(dirname -- "$SCRIPT_DIR")")")
SOURCE="$SOURCE_ROOT/GLOBAL-AGENTS.md"
DRY_RUN=0
LIST_ONLY=0
DETECT_ONLY=0
FORCE=0
UNINSTALL=0
AGENTS=()
TARGETS=()

die() {
  printf '错误: %s\n' "$1" >&2
  exit 1
}

usage() {
  cat <<'EOF'
用法: install-agents.sh --agent <名字> [选项]
      install-agents.sh --target <路径> [选项]
      install-agents.sh --list
      install-agents.sh --detect

内置 Agent 与全局指令路径:
  copilot   ~/.copilot/copilot-instructions.md（显示为 vscode copilot，CLI 同路径）
  opencode  ~/.config/opencode/AGENTS.md
  claude    ~/.claude/CLAUDE.md
  codex     ~/.codex/AGENTS.md
  gemini    ~/.gemini/GEMINI.md
  pi        ~/.pi/agent/AGENTS.md
  dsh       ~/.dsh/AGENTS.md
  all       以上全部

其他 Agent 不内置：先用 --detect 识别，再查该 Agent 官方文档拿到路径，用 --target 安装。

选项:
  --agent <名字>   目标 Agent，可多次指定或用逗号分隔
  --target <路径>  直接指定全局指令路径，可多次指定
  --source <目录>  技能仓库根目录（默认：本脚本的上三级）
  --uninstall      移除链接（默认是安装；只删指向本技能源的链接）
  --force          安装：未装该 Agent 也建目录和链接（不能替代安装）；卸载：指向别处的链接也删
  --dry-run        只打印动作，不写入
  --list           分「本机已装 / 其它常见 Agent」列出，已装的报链接状态，* 标出当前会话用的 Agent
  --detect         只识别当前会话用的 Agent，不读写任何文件
  -h, --help       显示帮助

退出码:
  0  成功；--detect 命中内置表
  3  --detect 识别出 Agent 但不在内置表，或完全没识别出来

环境变量:
  AGENTS_INIT_AGENT=<名字>  强制指定当前 Agent，跳过自动识别

示例:
  install-agents.sh --agent opencode
  install-agents.sh --agent opencode --agent copilot
  install-agents.sh --agent claude --force
  install-agents.sh --agent all --uninstall
  install-agents.sh --agent all --dry-run
  install-agents.sh --target ~/.config/myagent/RULES.md
EOF
}

# 内置 Agent 表：名字|配置目录|全局指令路径|环境变量线索|进程名
# 线索写法：VAR（已设置即命中）或 VAR=值前缀。新增条目先查官方文档确认路径，不要猜。
# 不在表内的 Agent 由 --detect 报出名字，再查官方文档后用 --target 安装。
AGENT_DB=(
  "opencode|$HOME/.config/opencode|$HOME/.config/opencode/AGENTS.md|OPENCODE|opencode"
  "claude|$HOME/.claude|$HOME/.claude/CLAUDE.md|CLAUDECODE,CLAUDE_CODE_ENTRYPOINT|claude"
  "codex|$HOME/.codex|$HOME/.codex/AGENTS.md|CODEX_HOME,CODEX_SANDBOX|codex"
  "copilot|$HOME/.copilot|$HOME/.copilot/copilot-instructions.md|COPILOT_CLI,COPILOT_HOME|copilot"
  "gemini|$HOME/.gemini|$HOME/.gemini/GEMINI.md|GEMINI_CLI|gemini"
  "pi|$HOME/.pi/agent|$HOME/.pi/agent/AGENTS.md|PI_CODING_AGENT|pi"
  "dsh|$HOME/.dsh|$HOME/.dsh/AGENTS.md|DSH_HOME,DSH_PROFILE|dsh"
)

ALL_AGENTS=()
for _entry in "${AGENT_DB[@]}"; do
  IFS='|' read -r _name _ <<< "$_entry"
  ALL_AGENTS+=("$_name")
done
unset _entry _name

# 列表展示顺序：vscode copilot 优先，其余保持 AGENT_DB 顺序（检测优先级仍按 AGENT_DB）。
LIST_AGENTS=()
for _name in "${ALL_AGENTS[@]}"; do
  [[ $_name == copilot ]] && LIST_AGENTS+=("$_name")
done
for _name in "${ALL_AGENTS[@]}"; do
  [[ $_name == copilot ]] || LIST_AGENTS+=("$_name")
done
unset _name

# 把某个 Agent 的字段读进 DB_NAME/DB_HOME/DB_PATH/DB_ENV/DB_PROC
db_load() {
  local _row
  for _row in "${AGENT_DB[@]}"; do
    IFS='|' read -r DB_NAME DB_HOME DB_PATH DB_ENV DB_PROC <<< "$_row"
    [[ $DB_NAME == "$1" ]] && return 0
  done
  return 1
}

agent_path() { db_load "$1" && printf '%s\n' "$DB_PATH"; }

# Agent 的配置目录：存在才算装了该 Agent，避免给没装的 Agent 建空目录和链接。
agent_home() { db_load "$1" && printf '%s\n' "$DB_HOME"; }

agent_installed() {
  local _home
  _home=$(agent_home "$1") || return 1
  [[ -d $_home ]]
}

normalize_agent() {
  local _raw=${1,,} _name
  _raw=${_raw//[[:space:]]/-}
  case "$_raw" in
    claude-code) _raw=claude ;;
    github-copilot|copilot-cli|vscode-copilot) _raw=copilot ;;
    gemini-cli) _raw=gemini ;;
    pi-coding-agent) _raw=pi ;;
    deepseek-harness) _raw=dsh ;;
  esac
  for _name in "${ALL_AGENTS[@]}"; do
    [[ $_name == "$_raw" ]] && { printf '%s\n' "$_raw"; return 0; }
  done
  return 1
}

# 显示名：键名保持短名供 --agent 使用，列表里写清是哪个 Copilot，避免与网站版混淆。
agent_label() {
  case "$1" in
    copilot) printf 'vscode copilot' ;;
    *) printf '%s' "$1" ;;
  esac
}

agent_labels() {
  local _a _out=()
  for _a in "${LIST_AGENTS[@]}"; do _out+=("$(agent_label "$_a")"); done
  printf '%s\n' "${_out[*]}"
}

link_state() {
  local _p=$1
  if [[ -L $_p ]]; then
    if [[ $(readlink -f -- "$_p" || true) == "$SOURCE" ]]; then
      printf '已链接'
    else
      printf '指向别处'
    fi
  elif [[ -e $_p ]]; then
    printf '实体文件'
  else
    printf '未建链接'
  fi
}

short_home() { printf '%s\n' "${1/#"$HOME"/\~}"; }

# 进程链里这些是壳或终端，不能当作 Agent 候选
is_shell_proc() {
  case "$1" in
    bash|zsh|sh|dash|fish|ash|ksh|env|sudo|su|doas|nohup|script|setsid|timeout|node|bun|\
    deno|python|python3|uv|run|code|code-insiders|codium|gnome-shell|gnome-terminal-*|\
    konsole|xterm*|tmux*|screen|sshd|systemd|init|login|dbus-daemon|dbus-broker|\
    gnome-session-binary|xdg-open) return 0 ;;
  esac
  return 1
}

proc_chain() {
  local _pid=$$ _comm _ppid _i
  for ((_i = 0; _i < 10; _i++)); do
    _comm=$(ps -o comm= -p "$_pid" 2>/dev/null | tr -d ' ') || break
    [[ -z $_comm ]] && break
    printf '%s\n' "$_comm"
    _ppid=$(ps -o ppid= -p "$_pid" 2>/dev/null | tr -d ' ')
    [[ -z $_ppid || $_ppid == 0 || $_ppid == "$_pid" ]] && break
    _pid=$_ppid
  done
}

# copilot 命中 copilot / copilot-runtime / copilot-language-server
proc_matches() {
  local _c=${1,,} _a=${2,,}
  [[ $_c == "$_a" || $_c == "$_a"-* || $_c == *-"$_a" || $_c == *-"$_a"-* ]]
}

# 识别当前会话用的 Agent：AGENTS_INIT_AGENT > AI_AGENT > 环境变量线索 > 进程链。
# 命中内置表返回 0；识别出但不在表内返回 1，名字留在 DETECT_NAME。
detect_current() {
  DETECT_NAME=
  DETECT_EVIDENCE=
  local _row _name _env _clue _var _val _comm _c _procs_raw _candidate= _ai_hint=
  local -a _clues _procs

  if [[ -n ${AGENTS_INIT_AGENT:-} ]]; then
    DETECT_EVIDENCE="环境变量 AGENTS_INIT_AGENT"
    if DETECT_NAME=$(normalize_agent "$AGENTS_INIT_AGENT"); then
      return 0
    fi
    DETECT_NAME=${AGENTS_INIT_AGENT,,}
    return 1
  fi

  if [[ -n ${AI_AGENT:-} ]]; then
    # 按词匹配，避免 copilot 里的 pi 把 pi 误判出来
    _ai_hint=" ${AI_AGENT,,} "
    _ai_hint=${_ai_hint//[^a-z0-9]/ }
    for _name in "${ALL_AGENTS[@]}"; do
      if [[ $_ai_hint == *" $_name "* ]]; then
        DETECT_NAME=$_name
        DETECT_EVIDENCE="环境变量 AI_AGENT=$AI_AGENT"
        return 0
      fi
    done
    # AI_AGENT 是显式声明，压过环境变量线索和进程链；去掉常见的 _agent/-agent 后缀便于查文档
    _ai_hint=${AI_AGENT,,}
    _ai_hint=${_ai_hint%_agent}
    _ai_hint=${_ai_hint%-agent}
    DETECT_NAME=${_ai_hint:-${AI_AGENT,,}}
    DETECT_EVIDENCE="环境变量 AI_AGENT=$AI_AGENT"
    return 1
  fi

  for _row in "${AGENT_DB[@]}"; do
    IFS='|' read -r _name _ _ _env _ <<< "$_row"
    IFS=',' read -r -a _clues <<< "$_env"
    for _clue in "${_clues[@]}"; do
      _var=${_clue%%=*}
      if [[ $_clue == *=* ]]; then
        _val=${_clue#*=}
        if [[ ${!_var:-} == "$_val"* ]]; then
          DETECT_NAME=$_name
          DETECT_EVIDENCE="环境变量 $_clue"
          return 0
        fi
      elif [[ -n ${!_var:-} ]]; then
        DETECT_NAME=$_name
        DETECT_EVIDENCE="环境变量 $_var"
        return 0
      fi
    done
  done

  while read -r _comm; do
    for _row in "${AGENT_DB[@]}"; do
      IFS='|' read -r _name _ _ _ _procs_raw <<< "$_row"
      IFS=',' read -r -a _procs <<< "$_procs_raw"
      for _c in "${_procs[@]}"; do
        if proc_matches "$_comm" "$_c"; then
          DETECT_NAME=$_name
          DETECT_EVIDENCE="进程 $_comm"
          return 0
        fi
      done
    done
    if [[ -z $_candidate ]] && ! is_shell_proc "$_comm"; then
      _candidate=$_comm
    fi
  done < <(proc_chain)

  if [[ -n $_candidate ]]; then
    DETECT_NAME=${_candidate,,}
    DETECT_EVIDENCE="进程 $_candidate"
  fi
  return 1
}

expand_agents() {
  local value=$1 part normalized
  IFS=',' read -r -a _parts <<< "$value"
  for part in "${_parts[@]}"; do
    [[ -z $part ]] && continue
    if [[ $part == all || $part == ALL || $part == 全部 ]]; then
      AGENTS+=("${ALL_AGENTS[@]}")
      continue
    fi
    normalized=$(normalize_agent "$part") \
      || die "未知 Agent: $part（内置：$(agent_labels)；其他 Agent 用 --target <路径>）"
    AGENTS+=("$normalized")
  done
}

while (($#)); do
  case "$1" in
    --agent)
      [[ $# -ge 2 ]] || die "--agent 缺少参数"
      expand_agents "$2"
      shift 2
      ;;
    --target)
      [[ $# -ge 2 ]] || die "--target 缺少参数"
      TARGETS+=("$2")
      shift 2
      ;;
    --source)
      [[ $# -ge 2 ]] || die "--source 缺少参数"
      SOURCE_ROOT=$2
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --uninstall|--remove)
      UNINSTALL=1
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
    --detect|--current)
      DETECT_ONLY=1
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
      die "未知参数: $1（用 --agent 或 --target 指定目标）"
      ;;
  esac
done

[[ -d $SOURCE_ROOT ]] || die "源目录不存在: $SOURCE_ROOT"
SOURCE_ROOT=$(cd -- "$SOURCE_ROOT" && pwd -P)
SOURCE="$SOURCE_ROOT/GLOBAL-AGENTS.md"
[[ -f $SOURCE ]] || die "源目录缺少 GLOBAL-AGENTS.md: $SOURCE"

print_agent_row() {
  local _a=$1 _p _mark=' '
  [[ -n ${DETECT_NAME:-} && $_a == "$DETECT_NAME" ]] && _mark='*'
  _p=$(agent_path "$_a")
  printf '  %s %-14s %-5s %s\n' "$_mark" "$(agent_label "$_a")" "$(link_state "$_p")" "$(short_home "$_p")"
}

# 未装 Agent 只报配置目录，不报链接状态：否则「未装 + 未建链接」会被读成「已装但没链接」。
print_missing_row() {
  local _a=$1 _mark=' '
  [[ -n ${DETECT_NAME:-} && $_a == "$DETECT_NAME" ]] && _mark='*'
  printf '  %s %-14s %-5s %s\n' "$_mark" "$(agent_label "$_a")" '未装' "$(short_home "$(agent_home "$_a")")"
}

if ((DETECT_ONLY)); then
  if detect_current; then
    _p=$(agent_path "$DETECT_NAME")
    printf '当前 Agent：%s\n' "$(agent_label "$DETECT_NAME")"
    printf '依据：%s\n' "$DETECT_EVIDENCE"
    printf '状态：内置\n'
    if agent_installed "$DETECT_NAME"; then
      printf '配置目录：%s（存在，已装）\n' "$(short_home "$(agent_home "$DETECT_NAME")")"
    else
      printf '配置目录：%s（不存在，未装该 Agent）\n' "$(short_home "$(agent_home "$DETECT_NAME")")"
    fi
    printf '全局指令：%s（%s）\n' "$(short_home "$_p")" "$(link_state "$_p")"
    exit 0
  fi
  if [[ -n $DETECT_NAME ]]; then
    printf '当前 Agent：%s\n依据：%s\n状态：不在内置表\n' "$(agent_label "$DETECT_NAME")" "$DETECT_EVIDENCE"
    printf '内置：%s\n' "$(agent_labels)"
    printf '下一步：查该 Agent 官方文档的全局指令路径，问过用户后 --target 安装\n'
  else
    printf '当前 Agent：未识别\n依据：没有可用的环境变量或进程线索\n'
    printf '内置：%s\n' "$(agent_labels)"
    printf '下一步：问用户用的是哪个 Agent，或让用户直接给路径，用 --target 安装\n'
  fi
  exit 3
fi

if ((LIST_ONLY)); then
  if detect_current; then
    printf '当前会话：%s（%s，内置）\n' "$(agent_label "$DETECT_NAME")" "$DETECT_EVIDENCE"
  elif [[ -n $DETECT_NAME ]]; then
    printf '当前会话：%s（%s，不在内置表，用 --target <路径>）\n' "$(agent_label "$DETECT_NAME")" "$DETECT_EVIDENCE"
  else
    printf '当前会话：未识别\n'
  fi
  _installed=()
  _missing=()
  for _agent in "${LIST_AGENTS[@]}"; do
    if agent_installed "$_agent"; then
      _installed+=("$_agent")
    else
      _missing+=("$_agent")
    fi
  done
  if (( ${#_installed[@]} )); then
    printf '本机已装 %d 个 Agent (配置目录存在视为已装):\n' "${#_installed[@]}"
    for _agent in "${_installed[@]}"; do print_agent_row "$_agent"; done
  else
    printf '本机已装 0 个 Agent (配置目录存在视为已装):\n  无\n'
  fi
  if (( ${#_missing[@]} )); then
    printf '其它常见 Agent:\n'
    for _agent in "${_missing[@]}"; do print_missing_row "$_agent"; done
    printf '提示：自动检测目前仅支持上述几个 Agent，如有缺漏，请按 references/install-global.md 的「不在内置表」用 --target 安装。\n'
  else
    printf '其它常见 Agent:\n  无\n'
  fi
  printf '源：%s\n' "$SOURCE"
  exit 0
fi

(( ${#AGENTS[@]} + ${#TARGETS[@]} > 0 )) || die "至少指定一个 --agent 或 --target"

# 去重并保留顺序
ORDER=()
declare -A SEEN=()
add_target() {
  local target=$1
  [[ -n $target ]] || return 0
  [[ -n ${SEEN[$target]+x} ]] && return 0
  SEEN[$target]=1
  ORDER+=("$target")
}

for _agent in "${AGENTS[@]}"; do
  if (( ! FORCE )) && ! agent_installed "$_agent"; then
    printf '  - %s（未装该 Agent，跳过）\n' "$(agent_label "$_agent")"
    continue
  fi
  add_target "$(agent_path "$_agent")"
done
for _target in "${TARGETS[@]}"; do
  add_target "$_target"
done

if (( ${#ORDER[@]} == 0 )); then
  if ((UNINSTALL)); then
    printf '\n没有需要处理的 Agent：指定的 Agent 都未装，没有可移除的链接。\n'
  else
    printf '\n没有需要处理的 Agent：指定的 Agent 都未装；--force 只建配置目录和链接，不能替代安装该 Agent。\n'
  fi
  exit 0
fi

created=0
replaced=0
removed=0
skipped=0
failed=0

if ((UNINSTALL)); then
  for target in "${ORDER[@]}"; do
    label=${target/#"$HOME"/\~}

    if [[ -L $target ]]; then
      current=$(readlink -f -- "$target" || true)
      if [[ $current == "$SOURCE" ]] || ((FORCE)); then
        if ((DRY_RUN)); then
          printf '  - %s（将移除链接）\n' "$label"
        else
          rm -f -- "$target"
          printf '  - %s（已移除链接）\n' "$label"
        fi
        ((removed += 1))
      else
        printf '  = %s（指向 %s，不是本技能的链接，跳过）\n' "$label" "$current"
        ((skipped += 1))
      fi
    elif [[ -e $target ]]; then
      printf '  = %s（实体文件或目录，不是本技能建的链接，跳过）\n' "$label"
      ((skipped += 1))
    else
      printf '  = %s（未建链接）\n' "$label"
      ((skipped += 1))
    fi
  done

  printf '\n结果：移除 %d，跳过 %d\n' "$removed" "$skipped"
  printf '源：%s\n' "$SOURCE"
  exit 0
fi

backup_path() {
  local target=$1 backup="$1.bak.$(date +%F)" i=1
  while [[ -e $backup || -L $backup ]]; do
    backup="$target.bak.$(date +%F).$i"
    ((i += 1))
  done
  printf '%s\n' "$backup"
}

for target in "${ORDER[@]}"; do
  label=${target/#"$HOME"/\~}

  if [[ ! -d $(dirname -- "$target") ]]; then
    if ((DRY_RUN)); then
      printf '  + %s（将创建目录 %s）\n' "$label" "$(dirname -- "$target")"
    else
      mkdir -p -- "$(dirname -- "$target")"
    fi
  fi

  if [[ -L $target ]]; then
    current=$(readlink -f -- "$target" || true)
    if [[ $current == "$SOURCE" ]]; then
      printf '  = %s（已链接）\n' "$label"
      ((skipped += 1))
      continue
    fi
    if ((DRY_RUN)); then
      printf '  ~ %s -> %s（将替换）\n' "$label" "$SOURCE"
    else
      ln -sfn -- "$SOURCE" "$target"
      printf '  ~ %s -> %s（已替换）\n' "$label" "$SOURCE"
    fi
    ((replaced += 1))
  elif [[ -e $target ]]; then
    if cmp -s -- "$SOURCE" "$target"; then
      if ((DRY_RUN)); then
        printf '  ~ %s（内容相同，将改为链接）\n' "$label"
      else
        rm -f -- "$target"
        ln -s -- "$SOURCE" "$target"
        printf '  ~ %s（内容相同，已改为链接）\n' "$label"
      fi
      ((replaced += 1))
    else
      backup=$(backup_path "$target")
      if ((DRY_RUN)); then
        printf '  ~ %s（实体文件内容不同，将备份到 %s 后改为链接）\n' "$label" "${backup/#"$HOME"/\~}"
      else
        cp -p -- "$target" "$backup"
        rm -f -- "$target"
        ln -s -- "$SOURCE" "$target"
        printf '  ~ %s（已备份到 %s，并改为链接）\n' "$label" "${backup/#"$HOME"/\~}"
      fi
      ((replaced += 1))
    fi
  else
    if ((DRY_RUN)); then
      printf '  + %s -> %s\n' "$label" "$SOURCE"
    else
      ln -s -- "$SOURCE" "$target"
      printf '  + %s -> %s\n' "$label" "$SOURCE"
    fi
    ((created += 1))
  fi

  if ((!DRY_RUN)) && [[ $(readlink -f -- "$target" || true) != "$SOURCE" ]]; then
    printf '  失败 %s：链接未指向 %s\n' "$label" "$SOURCE" >&2
    ((failed += 1))
  fi
done

printf '\n结果：新建 %d，替换 %d，跳过 %d，失败 %d\n' "$created" "$replaced" "$skipped" "$failed"
printf '源：%s\n' "$SOURCE"

((failed == 0))
