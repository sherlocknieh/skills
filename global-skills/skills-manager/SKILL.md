---
name: skills-manager
description: 管理本仓库的技能与规则：安装、修复、卸载、更新与定位全局技能、全局提示词、项目技能，或补项目规则骨架与 Copilot 项目链接时触发。关键字：安装，卸载，更新，修改技能，定位技能，修复链接，GLOBAL.md，项目技能，copilot-instructions，最小骨架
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

- 修改已有技能，或在项目内要求更新技能时定位真实文件 → [`update-skill.md`](references/update-skill.md)
- 建/改/删链接、判定目标状态，或安装修复全局技能目录 → [`install.md`](references/install.md)
- 安装、修复、卸载全局提示词 → [`global-prompts.md`](references/global-prompts.md)
- 项目 `.agents/skills/` 链接、复制或卸载领域技能 → [`project-skills.md`](references/project-skills.md)
- `AGENTS.md` 最小骨架、固定约定、Copilot 项目链接与恢复 → [`project-agents.md`](references/project-agents.md)
- 完整 `AGENTS.md` 模板、替换与合并 → `dev-rules` 的 `dev-init.md`

## 硬边界
