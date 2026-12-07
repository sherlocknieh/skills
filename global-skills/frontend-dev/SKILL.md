---
name: frontend-dev
description: 前端与用户脚本项目工程技能：按现状维护构建、开发、lint 与测试配置。新建或初始化前端、油猴项目，或调整 Vite 与工程配置时使用。
---

# frontend-dev

常驻 `dev` 场景。沿用已有工具链；项目规则与文档骨架由 `project-init` 维护，本技能记录开发命令和配置例外。

## 路由

- 检出 userscript 元数据、`@match` 或 `.user.js` → 使用下方专属流程。
- 其他前端项目 → 探测现状，只补缺项。

## 用户脚本

- 新建 → [`scaffold`](references/userscript/scaffold.md)；迁移 → [`migrate`](references/userscript/migrate.md)；工程约定 → [`conventions`](references/userscript/conventions.md)。
- 沙箱与动态 DOM → [`dom`](references/userscript/dom.md)；脚本未运行或 CSP → [`csp`](references/userscript/csp.md)；模板契约 → [模板 README](assets/template/README.md)。
- 脚手架命令：`node scripts/scaffold-userscript.mjs <新项目目录>`。仅在用户要求运行、测试或构建时安装依赖。
- 通过源码与构建流程维护 `dist/`、`.dev/version.txt` 和产物元数据，沿用模板构建配置；网页点击、输入等写操作先确认，由用户启动浏览器。

## 普通前端

- 检查 `package.json`、锁文件、构建/语言配置、lint/test 配置及 `.gitignore`；先跑现有 build 与可用的 lint/test，记录基线。
- 保持框架、包管理器与锁文件各一套，优先沿用已有工具。
- 新项目未指定框架时先问；默认 npm、Vite `server.open: true`、ESLint + Prettier、Vitest。
- 只补实际需要的 `dev` / `build` / `preview` 与 lint/test scripts；命令须能运行。
- 目录按现有结构扩展；新项目可用 `src/` 按入口、页面/组件、`core`/`lib`、`assets` 组织，只创建有用途的目录。
- `.gitignore` 覆盖依赖、构建产物与测试缓存，并沿用已有规则；容器或 CI 无法自动打开浏览器时记录例外。

## 文档与验收

- 缺 `AGENTS.md` → 按源仓库 `global-skills/project-init/references/dev-init.md` 处理；已有文档只补开发命令与配置例外。
- 新依赖须有必要性，`package.json` 与锁文件保持一致；报告相关改动并区分基线已有失败。
- 验证 build 与现有 lint/test；改动 Vite 开发配置时验证 `npm run dev` 的打开行为。按仓库发布约定交付，有 release 流程时使用该流程。
