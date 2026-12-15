---
name: skill-installer
description: 安装、修复或卸载本仓库的全局技能、全局提示词、项目技能，或补项目规则骨架与 Copilot 项目链接时触发。关键字：安装，卸载，修复链接，GLOBAL.md，项目技能，copilot-instructions，最小骨架
---

# 技能、提示词与规则安装

安装技能与规则文档，不写业务代码。

- 全局层：把仓库 `global-skills/` 链到 `~/.agents/skills/global-skills`，把 `GLOBAL.md` 链到各 Agent 的全局指令路径。
- 项目技能：把 `system-skills/`、`other-skills/` 中的领域技能按需链到或复制到项目 `.agents/skills/<技能名>`。
- 项目规则：建 `AGENTS.md` 最小骨架与 `.github/copilot-instructions.md` 链接；完整模板、替换与合并走 `dev-rules` 的 `dev-init.md`。

## 定位源仓库

`$REPO_ROOT` 是仓库根；本技能位于仓库 `system-skills/skill-installer/`，由本技能目录上溯两级得到。已装全局技能时，`~/.agents/skills/global-skills` 的链接目标也是仓库根。

POSIX（把 `<本技能目录>` 换成本 `SKILL.md` 所在目录）：

```bash
SKILL_DIR=$(cd "<本技能目录>" && pwd)
REPO_ROOT=$(cd "$SKILL_DIR/../.." && pwd)
```

Windows PowerShell:

```powershell
$SKILL_DIR = (Get-Item -Force "<本技能目录>").FullName
$REPO_ROOT = (Get-Item -Force $SKILL_DIR).Parent.Parent.FullName
```

## 流程

- 链接原语、三态判定与幂等规则 → [`install.md`](references/install.md)
- 安装或修复全局技能目录 → [`install.md`](references/install.md)「全局技能」
- 安装、卸载全局提示词 → [`install.md`](references/install.md)「全局提示词检测」「询问」「执行」
- 安装项目技能（链接或复制到 `.agents/skills/`）→ [`project-skills.md`](references/project-skills.md)
- 项目 `AGENTS.md` 最小骨架、固定约定、Copilot 项目链接与恢复 → [`project-agents.md`](references/project-agents.md)

## 硬边界

- 建链接前确认 `$REPO_ROOT` 有 `GLOBAL.md` 与 `global-skills/`；对不上就问用户仓库位置，不猜。
- 全局流程只写各 Agent 的全局指令路径与 `~/.agents/skills`；项目内只写 `AGENTS.md`、`.github/copilot-instructions.md` 与 `.agents/skills/`，不写业务代码或工程配置。
- 项目技能只装在项目仓库内；`$HOME` 点目录、桌面、下载、文档与系统目录一律不写 `.agents/`，这类场景临时读源仓库技能即可。
- 只为已存在的 `AGENTS.md` 补链接；`AGENTS.md` 缺失时按 [`project-agents.md`](references/project-agents.md)「何时建骨架」处理。
- 只删指向本仓库的链接；实体文件始终不删，指向别处的链接不自动删。
- 不猜 Agent 路径；官方文档查不到时问用户，系统目录一律不写。
