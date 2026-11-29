# 目录角色与写入边界

适用：判断当前会话该不该做项目初始化、该往哪里写文件。项目初始化、按需加载、全局安装都先过这一层。

## 角色

| 角色 | 判定 | 允许的动作 | 不允许 |
| --- | --- | --- | --- |
| 技能源仓库 | 同时有 `GLOBAL-AGENTS.md` 与 `global-skills/project-init/link-skills.sh` | 维护技能与项目级 `AGENTS.md`（含 Copilot 链接）、同步文档、提交 | 在仓库内建 `.agents/skills/`；把根 `GLOBAL-AGENTS.md` 换成项目模板 |
| 项目仓库 | `git -C <dir> rev-parse --show-toplevel` 成功，且不是源仓库 | 链接安装项目技能；建 `AGENTS.md` 与 Copilot 链接 | 写仓库外的用户配置 |
| 非项目目录 | 既不是仓库，也不是特殊目录 | 临时加载；只产出本次任务文件 | 建 `.agents/skills/`、`AGENTS.md` |
| 用户特殊目录 | `$HOME` 本身、`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、XDG 用户目录 | 用户明确要求的单点操作；改配置前备份 | 项目初始化 |
| 系统目录 | `/`、`/etc`、`/usr`、`/opt`、`/boot`、`/sys`、`/proc`、`/dev`、`/run` | 对应 system 技能，最小改动，`sudo -A` | 项目初始化、建 `.agents/` |

`~/.agents/skills` 是全局技能安装点：只允许 `link-skills.sh --scenario global` 写 `global-skills` 一条链接。`~/.config/opencode` 等是 Agent 配置目录：全局提示词只按 [`install-global.md`](install-global.md) 写，其余配置由 `opencode-init` 写。

Copilot 会话缺 `.github/copilot-instructions.md` 时，技能源仓库与项目仓库内可自动转 `project-init` 补建；特殊目录与系统目录仍只提示、不初始化。

## 判定顺序

```bash
home_real=$(realpath -m -- "$HOME")
target=$(realpath -m -- "${1:-$PWD}")

case "$target" in
  /|/etc|/etc/*|/usr|/usr/*|/opt|/opt/*|/boot|/boot/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run|/run/*)
    echo system ;;
  "$home_real"|"$home_real/.config"|"$home_real/.config/"*|\
  "$home_real/.local"|"$home_real/.local/"*|\
  "$home_real/.cache"|"$home_real/.cache/"*|\
  "$home_real/.agents"|"$home_real/.agents/"*)
    echo special ;;
  *)
    if git -C "$target" rev-parse --show-toplevel >/dev/null 2>&1; then
      echo "project:$(git -C "$target" rev-parse --show-toplevel)"
    else
      echo loose
    fi ;;
esac
```

先判系统目录与用户特殊目录，再看 git：`~/.config` 本身可能是 dotfiles 仓库，仍按配置目录处理，不能当项目初始化。

## 特殊目录的处理

| 场景 | 不要做 | 改为 |
| --- | --- | --- |
| 在 `$HOME` 或桌面排障 | 不建 `.agents/`、不建 `AGENTS.md` | 临时加载 `system` 技能 |
| 在 `~/.config/opencode` 改配置 | 不初始化项目 | 临时读 `setup-skills/opencode-init`，先备份 |
| 在 `~/.agents/skills` 修全局技能 | 不逐技能建链接 | `link-skills.sh --scenario global` |
| 在 `/etc`、`/usr` 改系统 | 不写项目文件 | 按 system 技能，`sudo -A`，最小改动 |
| 在源仓库里维护技能 | 建 `.agents/skills/`、替换根 `GLOBAL-AGENTS.md` | 直接改文件、同步文档、提交；项目规则写 `AGENTS.md` |

## 从子目录启动

项目文件始终写到仓库根，不写到当前子目录：

```bash
TARGET=$(git -C "${START_DIR:-$PWD}" rev-parse --show-toplevel 2>/dev/null \
  || realpath -m -- "${START_DIR:-$PWD}")
```

确认后 `cd "$TARGET"`，或给 `link-skills.sh` 传 `--dest "$TARGET/.agents/skills"`。

## 报告

命中特殊目录时只报告一句，不弹初始化选项：

> 当前目录是 <角色>，不按项目初始化；本次改用临时加载，不写任何文件。

用户明确要求在该目录初始化时，先说明风险。脚本只对用户特殊目录接受 `--force`；系统目录与技能源仓库内部始终拒绝。

## 相关

- 项目初始化：[`project-setup.md`](../../project-init/references/project-setup.md)
- 按需加载：[`skill-loading.md`](skill-loading.md)
- 全局安装：[`global-install.md`](../../project-init/references/global-install.md)
- 脚本守卫：[`link-skills.sh`](../../project-init/link-skills.sh)
