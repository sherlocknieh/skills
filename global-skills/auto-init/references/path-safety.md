# 目录角色与写入边界

适用：判断当前会话该不该做项目初始化、该往哪里写文件。项目初始化、按需加载、全局安装都先过这一层。

## 角色

| 角色 | 判定 | 允许的动作 | 不允许 |
| --- | --- | --- | --- |
| 项目仓库 | `git -C <dir> rev-parse --show-toplevel` 成功 | 链接安装项目技能；建 `AGENTS.md` 与 Copilot 链接 | 写仓库外的用户配置 |
| 非项目目录 | 既不是仓库，也不是特殊目录 | 临时加载；只产出本次任务文件 | 建 `.agents/skills/`、`AGENTS.md` |
| 用户特殊目录 | `$HOME` 本身与 `$HOME` 下点目录（`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、`~/.mozilla`、`~/.ssh`、`~/.vim` 等软件配置目录，含其中的 git 仓库） | 用户明确要求的单点操作；改配置前备份 | 项目初始化 |
| 一次性任务目录 | `$HOME` 下桌面、下载、文档：优先按 `~/.config/user-dirs.dirs` 的 `XDG_DESKTOP_DIR` / `XDG_DOWNLOAD_DIR` / `XDG_DOCUMENTS_DIR`；缺项回退 `Desktop` / `Downloads` / `Documents`，并额外识别 `桌面` / `下载` / `文档` | 临时加载；只产出本次任务文件 | 项目初始化、建 `.agents/skills` 与 `AGENTS.md`；其中的 git 仓库也默认不自动初始化 |
| 系统目录 | `/`、`/etc`、`/usr`、`/opt`、`/boot`、`/sys`、`/proc`、`/dev`、`/run` | 对应 system 技能，最小改动，`sudo -A` | 项目初始化、建 `.agents/` |

`~/.agents/skills` 是全局技能安装点：只允许 `link-skills.sh --scenario global` 写 `global-skills` 一条链接。`~/.config/opencode` 等是 Agent 配置目录：全局提示词只按 [`install-global.md`](install-global.md) 写，其余配置由 `opencode-init` 写。

Copilot 会话缺 `.github/copilot-instructions.md` 时，项目仓库内按 1.2 弹窗确认后运行 `project-init/scripts/ensure-copilot-link.sh`；特殊目录与系统目录仍只提示、不初始化。

## 判定顺序

`selfcheck.sh` 第二段「启动目录」已按本顺序判好并给出结论，直接读；手动判时按下面顺序：

先判系统目录、用户特殊目录与一次性任务目录，再看 git：`~/.config`、`~/.dotfiles` 等点目录本身可能是 dotfiles 仓库，仍按配置目录处理；桌面、下载、文档里即使有 git 仓库也按一次性任务处理，不能当项目初始化。

```bash
home_real=$(realpath -m -- "$HOME")
target=$(realpath -m -- "${1:-$PWD}")

case "$target" in
  /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
    echo system ;;
  "$home_real"|"$home_real"/.[!.]*)
    echo special ;;
  *)
    one_off=
    for d in "$HOME/Desktop" "$HOME/Downloads" "$HOME/Documents" \
      "$HOME/桌面" "$HOME/下载" "$HOME/文档"; do
      [[ $target == "$d" || $target == "$d"/* ]] && one_off=1
    done
    if [[ -n $one_off ]]; then
      echo one-off
    elif git -C "$target" rev-parse --show-toplevel >/dev/null 2>&1; then
      echo "project:$(git -C "$target" rev-parse --show-toplevel)"
    else
      echo loose
    fi ;;
esac
```

上面只列回退名；脚本会先读 `user-dirs.dirs` 里的本地化路径。

## 特殊目录的处理

| 场景 | 不要做 | 改为 |
| --- | --- | --- |
| 在 `$HOME` 或桌面排障 | 不建 `.agents/`、不建 `AGENTS.md` | 临时加载 `system` 技能 |
| 在桌面、下载、文档里做一次性任务 | 不为其中的 git 仓库初始化、不建 `.agents/` | 临时加载，只产出本次任务文件 |
| 在 `~/.config/<软件>` 改配置、备份或迁移 | 不初始化项目 | 临时加载对应技能，改前备份成 `.bak.<日期>` |
| 在 `~/.mozilla`、`~/.vim`、`~/.ssh` 等点目录做一次性维护 | 不建 `.agents/` | 临时加载对口技能，只动本次任务文件 |
| 在 `~/.config/opencode` 改配置 | 不初始化项目 | 临时读 `setup-skills/opencode-init`，先备份 |
| 在 `~/.agents/skills` 修全局技能 | 不逐技能建链接 | `link-skills.sh --scenario global` |
| 在 `/etc`、`/usr` 改系统 | 不写项目文件 | 按 system 技能，`sudo -A`，最小改动 |

## 从子目录启动

项目文件始终写到仓库根，不写到当前子目录：

```bash
TARGET=$(git -C "${START_DIR:-$PWD}" rev-parse --show-toplevel 2>/dev/null \
  || realpath -m -- "${START_DIR:-$PWD}")
```

确认后 `cd "$TARGET"`，或给 `link-skills.sh` 传 `--dest "$TARGET/.agents/skills"`。

## 报告

命中特殊目录或一次性任务目录时只报告一句，不弹初始化选项：

> 当前目录是 <角色>，不按项目初始化；本次改用临时加载，不写任何文件。

用户明确要求在该目录初始化时，先说明风险。脚本只对用户特殊目录接受 `--force`；系统目录始终拒绝。

## 相关

- 项目初始化：[`project-setup.md`](../../project-init/references/project-setup.md)
- 按需加载：[`skill-loading.md`](skill-loading.md)
- 全局安装：[`global-install.md`](../../project-init/references/global-install.md)
- 脚本守卫：[`link-skills.sh`](../../project-init/link-skills.sh)
