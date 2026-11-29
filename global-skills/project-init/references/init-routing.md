# 初始化路由

一次性技能都放在 `<仓库>/setup-skills/`，不常驻、不装进 `~/.agents/skills`。需要时读取对应的 `SKILL.md` 按步骤执行，只读当前任务要用的那一个：

| 用户要做的事 | 读哪个 | 说明 |
| --- | --- | --- |
| 安装 / 修复 / 卸载全局 `GLOBAL-AGENTS.md`；某个 Agent 读不到全局规则 | [`../../auto-init/references/install-global.md`](../../auto-init/references/install-global.md) | 由 `auto-init` 处理，不在本流程执行 |
| 初始化项目：项目技能 + 项目 `AGENTS.md` + Copilot 链接；切换项目类型；重建项目链接 | [`project-setup.md`](project-setup.md) | 项目初始化的总编排 |
| dev 场景建项目 `AGENTS.md` | `setup-skills/dev-init` | 项目初始化编排的子步骤 |
| 前端工程配置补全 | `setup-skills/frontend-init` | 项目初始化编排的子步骤 |
| 系统管理项目补「系统环境」章节 | `setup-skills/system-init` | 项目初始化编排的子步骤 |
| OpenCode 用户设置与 MCP | `setup-skills/opencode-init` | 项目初始化编排的子步骤 |

初始化项目前先按 [`../../auto-init/references/path-safety.md`](../../auto-init/references/path-safety.md) 判定目录角色；命中特殊目录时不进入 [`project-setup.md`](project-setup.md)，也不弹初始化选项。

本文件属于用户手动触发的 `project-init`。自动识别工作类型、按需加载与「提交」前检查分别由 [`../../auto-init/references/skill-loading.md`](../../auto-init/references/skill-loading.md) 与 [`../../auto-init/references/submit-check.md`](../../auto-init/references/submit-check.md) 负责；只有用户确认初始化后，才回到本流程。

`dev-init` / `frontend-init` / `system-init` / `opencode-init` 是项目初始化编排的子步骤：用户没有单独点名时，按 [`project-setup.md`](project-setup.md) 的编排走，不要跳过它直接改项目文件。

## 全局提示词

全局 `GLOBAL-AGENTS.md` 的安装、修复、卸载由常驻 `auto-init` 的 [`../../auto-init/references/install-global.md`](../../auto-init/references/install-global.md) 负责；用户点名或本流程遇到时调用 `auto-init` 技能处理，不在这里重复步骤。只想看状态时跑 `$REPO_ROOT/global-skills/auto-init/scripts/install-agents.sh --list`。

## 提交前检查

用户说「提交」时，先由 `auto-init` 的 [`../../auto-init/references/submit-check.md`](../../auto-init/references/submit-check.md) 判断项目是否已初始化；未初始化且用户选择「现在初始化」后，才进入 [`project-setup.md`](project-setup.md)。本文件不重复这套检查。
