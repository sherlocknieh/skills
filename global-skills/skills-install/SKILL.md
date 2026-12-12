---
name: skills-install
description: 安装、修复或卸载本仓库的全局技能与全局提示词时触发。关键字：安装，卸载，修复链接，GLOBAL.md，~/.agents/skills
---

# 技能与提示词安装

只管全局层：把仓库 `global-skills/` 链到 `~/.agents/skills/global-skills`，把 `GLOBAL.md` 链到各 Agent 的全局指令路径。项目级规则文档与开发约定见 `dev-rules`。

## 定位源仓库

`$REPO_ROOT` 是仓库根；全局安装后等于 `~/.agents/skills/global-skills` 的链接目标。

```bash
REPO_ROOT=$(dirname -- "$(readlink -f ~/.agents/skills/global-skills)")
```

Windows PowerShell:

```powershell
$REPO_ROOT = Split-Path -Parent "$HOME\.agents\skills\global-skills"
```

## 流程

- 链接原语、三态判定与幂等规则 → [`install.md`](references/install.md)
- 安装或修复全局技能目录 → [`install.md`](references/install.md)「全局技能」
- 安装、卸载全局提示词 → [`install.md`](references/install.md)「全局提示词检测」「询问」「执行」

## 硬边界

- 建链接前确认 `$REPO_ROOT` 有 `GLOBAL.md` 与 `global-skills/`；对不上就问用户仓库位置，不猜。
- 只写各 Agent 的全局指令路径与 `~/.agents/skills`；不写项目 `AGENTS.md`、`.github/copilot-instructions.md` 或项目内技能链接。
- 只删指向本仓库的链接；实体文件始终不删，指向别处的链接不自动删。
- 不猜 Agent 路径；官方文档查不到时问用户，系统目录一律不写。
