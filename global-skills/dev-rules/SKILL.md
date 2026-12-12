---
name: dev-rules
description: 写代码、调试、重构、初始化项目、加载项目技能或提交时自动触发，按场景应用开发规范。关键字：初始化，安装，修复，提交，前端，用户脚本，AGENTS.md
---

# 开发规范

按场景读取对应规范；同一轮还要写代码、文档或注释时，按常驻 `writing-rules` 执行。

## 项目规则文档

- 建或替换项目 `AGENTS.md`（`dev` 场景）→ [`dev-init.md`](references/dev-init.md)
- 最小骨架、三条固定约定、Copilot 链接 → [`project-agents.md`](references/project-agents.md)
- 补「系统环境」章节（`system` 场景）→ [`system-init.md`](references/system-init.md)

## 项目技能与全局安装

- 初始化项目、切换项目类型、重建项目链接 → [`init-flow.md`](references/init-flow.md)
- 会话中首次出现领域任务，按需加载技能 → [`loading.md`](references/loading.md)
- 安装、修复、卸载全局技能或全局提示词 → [`install.md`](references/install.md)
- 目录角色与写入边界 → [`safety.md`](references/safety.md)

## 前端工程

- 普通前端项目 → [`web.md`](references/frontend/web.md)
- 用户脚本项目 → 新建 [`scaffold`](references/frontend/userscript/scaffold.md)、迁移 [`migrate`](references/frontend/userscript/migrate.md)、工程约定 [`conventions`](references/frontend/userscript/conventions.md)、运行环境与动态 DOM [`dom`](references/frontend/userscript/dom.md)、CSP 见 [`csp`](references/frontend/userscript/csp.md)
- 脚手架命令：`node "$SKILL_DIR/scripts/scaffold-userscript.mjs" <新项目目录>`；模板契约见[模板 README](assets/template/README.md)

## 定位源仓库

全局安装后 `$REPO_ROOT` 是 `~/.agents/skills/global-skills` 的链接目标；`$SKILL_DIR` 是本技能目录。后续命令都用这两个变量。

```bash
REPO_ROOT=$(dirname -- "$(readlink -f ~/.agents/skills/global-skills)")
SKILL_DIR="$REPO_ROOT/global-skills/dev-rules"
```

Windows PowerShell:

```powershell
$REPO_ROOT = Split-Path -Parent "$HOME\.agents\skills\global-skills"
$SKILL_DIR = "$REPO_ROOT\global-skills\dev-rules"
```

## 硬边界

- 先确认目录角色（[`safety.md`](references/safety.md)）；用户特殊目录、一次性任务目录与系统目录不做项目初始化。
- 用户未明确确认时不写文件；按需加载技能不等于初始化项目，不创建项目文件。
- 一次只读一个流程 reference；`dev-init` / `system-init` 是编排的子步骤，用户没点名时不单独跳步。
- 只在用户要求运行、测试或构建时安装依赖；验证以构建、测试、lint、类型检查为主。
- 不自行启动浏览器或操作已登录的桌面会话；用户脚本项目「构建后自动注入已共享页面」是只读例外，写入类操作仍先问用户。
