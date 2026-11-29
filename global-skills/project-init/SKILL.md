---
name: project-init
description: 用户明确要求初始化/新建项目、切换项目类型、重建项目链接，或安装、修复全局技能、全局 GLOBAL-AGENTS.md、修链时使用；不主动探测、不弹窗。
---

# project-init

## 意图路由

| 用户要做的事 | 读哪个 |
| --- | --- |
| 初始化项目、切换项目类型、重建项目链接 | [`project-setup.md`](references/project-setup.md) |
| 只补 `.github/copilot-instructions.md`（Copilot 会话由 `auto-init` 自动转入） | [`project-setup.md`](references/project-setup.md) 第 7 步 |
| 不确定先做哪一步；安装/修复/卸载全局 `GLOBAL-AGENTS.md` | [`init-routing.md`](references/init-routing.md) |
| 安装/修复全局常驻技能（换机器、换 Agent、仓库搬家） | [`global-install.md`](references/global-install.md) |
| 判断当前目录能不能初始化 | [`path-safety.md`](../auto-init/references/path-safety.md) |

一次只读一个 reference；意图不明确先问。

## 定位源仓库

`~/.agents/skills/global-skills` 通常是指向本仓库的符号链接：

```bash
PROJECT_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/project-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/project-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$PROJECT_INIT")")
test -f "$REPO_ROOT/global-skills/project-init/link-skills.sh" && echo "$REPO_ROOT"
```

路径对不上就问用户，不猜。

## 目录角色

先判启动目录（子目录上溯到 git 根）：

| 角色 | 判定 | 处理 |
| --- | --- | --- |
| 技能源仓库 | 有 `GLOBAL-AGENTS.md` 与 `global-skills/project-init/link-skills.sh` | 维护技能与项目级 `AGENTS.md`（含 Copilot 链接）、提交 |
| 项目仓库 | `git rev-parse --show-toplevel` 成功 | 正常初始化 |
| 特殊/系统目录 | `$HOME`、`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、XDG、`/etc`、`/usr`、`/opt` 等 | 不初始化，临时加载或按系统技能处理 |

细节以 [`path-safety.md`](../auto-init/references/path-safety.md) 为准；`link-skills.sh` 拒写特殊目录，不要用 `--force` 绕过用户未明确要求的限制。

## 边界

- 检测、按需加载与提交前检查不在本技能范围内；唯 Copilot 会话缺 `.github/copilot-instructions.md` 时由 `auto-init` 自动转入，只补链接后即结束，不重跑场景选择与技能安装。
- 一次性初始化技能（`agents-init` / `dev-init` / `frontend-init` / `system-init` / `opencode-init`）放 `setup-skills/`，不常驻、不装进 `~/.agents/skills`。
- `global-skills/` 只放常驻技能。
- 只报告本次真实发生的事，不预告未执行的动作。
