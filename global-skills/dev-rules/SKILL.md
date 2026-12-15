---
name: dev-rules
description: 写代码、调试、重构、初始化项目规则或提交时自动触发，按场景应用开发规范。关键字：初始化，提交，前端，用户脚本，AGENTS.md，调试，重构
---

# 开发规范

## 路由

- 建或替换项目 `AGENTS.md` → [`dev-init.md`](references/dev-init.md)
- 最小骨架、固定约定、Copilot 链接 → `skill-installer` 的 [`project-agents.md`](../../system-skills/skill-installer/references/project-agents.md)
- 目录角色与写入边界 → [`safety.md`](references/safety.md)
- 编码、调试、提交习惯 → 项目 `AGENTS.md`；缺该文件时先建，不凭空另立一套约定
- 普通前端项目 → [`web.md`](references/frontend/web.md)
- Vue 3 + Vite 数据型应用（store/仓库分层、本地持久化、主题、撤销）→ [`vue-app.md`](references/frontend/vue-app.md)
- 用户脚本项目 → 新建 [`scaffold`](references/frontend/userscript/scaffold.md)、迁移 [`migrate`](references/frontend/userscript/migrate.md)、工程约定 [`conventions`](references/frontend/userscript/conventions.md)、运行环境与动态 DOM [`dom`](references/frontend/userscript/dom.md)、版本与发布 [`release`](references/frontend/userscript/release.md)、CSP 见 [`csp`](references/frontend/userscript/csp.md)
- 用户脚本初始化：在当前项目根目录运行 `node "$SKILL_DIR/scripts/scaffold-userscript.mjs"`，元数据自动生成；模板契约见[模板 README](assets/template/README.md)

## 定位技能目录

`$SKILL_DIR` 为本技能目录，全局安装位于 `~/.agents/skills/global-skills/dev-rules`。

```bash
SKILL_DIR=$(dirname -- "$(readlink -f ~/.agents/skills/global-skills/dev-rules)")
```

Windows PowerShell:

```powershell
$SKILL_DIR = "$HOME\.agents\skills\global-skills\dev-rules"
```

## 硬边界

- 先确认目录角色（[`safety.md`](references/safety.md)）；用户特殊目录、一次性任务目录、系统目录不做项目初始化。
- 用户未确认时不写文件；写规则文档不等于改工程配置。
- 一次只读一个流程 reference；`dev-init` 是主流程，不跳步。
- 用户要求运行、测试或构建时才安装依赖；验证以构建、测试、lint、类型检查为主。
- 不启动浏览器或操作已登录桌面会话；用户脚本「构建后自动注入已共享页面」为只读例外，写入类操作仍先问用户。
