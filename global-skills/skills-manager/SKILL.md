---
name: skills-manager
description: 管理本仓库的技能与规则：安装、修复或卸载全局技能、全局提示词、项目技能，或补项目规则骨架与 Copilot 项目链接时触发。关键字：安装，卸载，修复链接，GLOBAL.md，项目技能，copilot-instructions，最小骨架
---

# 技能、提示词与规则安装

## 定位源仓库

`$REPO_ROOT` 为仓库根；本技能在仓库 `global-skills/skills-manager/`，展开全局链接后从本 `SKILL.md` 所在目录上溯两级。

POSIX：

```bash
SKILL_DIR=$(dirname -- "$(readlink -f "<本技能目录>/SKILL.md")")
REPO_ROOT=$(cd "$SKILL_DIR/../.." && pwd)
```

Windows PowerShell:

```powershell
$SKILL_DIR = (Get-Item -Force "<本技能目录>").FullName
$item = Get-Item -Force $SKILL_DIR
if ($item.LinkType) { $SKILL_DIR = (Get-Item -Force $item.Target).FullName }
$REPO_ROOT = (Get-Item -Force $SKILL_DIR).Parent.Parent.FullName
```

## 流程

- 建/改/删链接、判定目标状态，或安装修复全局技能目录 → [`install.md`](references/install.md)
- 安装、修复、卸载全局提示词 → [`global-prompts.md`](references/global-prompts.md)
- 项目 `.agents/skills/` 链接、复制或卸载领域技能 → [`project-skills.md`](references/project-skills.md)
- `AGENTS.md` 最小骨架、固定约定、Copilot 项目链接与恢复 → [`project-agents.md`](references/project-agents.md)
- 完整 `AGENTS.md` 模板、替换与合并 → `dev-rules` 的 `dev-init.md`

## 硬边界

- 建链接前确认 `$REPO_ROOT` 有 `GLOBAL.md` 与 `global-skills/`；对不上就问用户仓库位置，不猜。
- 全局流程只写各 Agent 全局指令路径与全局技能路径（`~/.agents/skills`、`~/.copilot/skills`）；项目内只写 `AGENTS.md`、`.github/copilot-instructions.md`、`.gitignore` 与 `.agents/skills/`，不写业务代码或工程配置。
- 项目技能只装在项目仓库内；`$HOME` 点目录、桌面、下载、文档与系统目录一律不写 `.agents/`，这类场景临时读源仓库技能即可。
- 只为已存在的 `AGENTS.md` 补链接；`AGENTS.md` 缺失时按 [`project-agents.md`](references/project-agents.md)「何时建骨架」处理。
- 只删指向本仓库的链接；实体文件始终不删，指向别处的链接与实体目录不自动删。
- 不猜 Agent 路径；官方文档查不到时问用户，系统目录一律不写。
