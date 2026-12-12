# 普通前端项目

沿用已有工具链；项目规则与文档骨架由 [`dev-init.md`](../dev-init.md) 维护，本页只记录工程配置的探测方式与例外。

## 探测现状

- 检查 `package.json`、锁文件、构建/语言配置、lint/test 配置及 `.gitignore`；先跑现有 build 与可用的 lint/test，记录基线。
- 保持框架、包管理器与锁文件各一套，优先沿用已有工具。
- 只补实际需要的 `dev` / `build` / `preview` 与 lint/test scripts；命令须能运行。

## 新建项目

- 未指定框架时先问；默认 npm、Vite `server.open: true`、ESLint + Prettier、Vitest。
- 目录按现有结构扩展；新项目可用 `src/` 按入口、页面/组件、`core`/`lib`、`assets` 组织，只创建有用途的目录。
- `.gitignore` 覆盖依赖、构建产物与测试缓存，并沿用已有规则；容器或 CI 无法自动打开浏览器时记录例外。

## 文档与验收

- 缺 `AGENTS.md` → 按 [`../dev-init.md`](../dev-init.md) 处理；已有文档只补开发命令与配置例外。
- 新依赖须有必要性，`package.json` 与锁文件保持一致；报告相关改动并区分基线已有失败。
- 验证 build 与现有 lint/test；改动 Vite 开发配置时验证 `npm run dev` 的打开行为。按仓库发布约定交付，有 release 流程时使用该流程。

## Vue 3 + Vite 应用

检出 Vue 3 + Vite 且数据落本地或自建后端时，分层、持久化、主题、撤销与部署按 [`vue-app.md`](vue-app.md)。

## 用户脚本

检出 userscript 元数据、`@match` 或 `.user.js` 时改走 [`userscript/`](userscript/scaffold.md) 下的专属流程，不按普通前端处理。带 `.dev/` 脚本的项目，版本与发布按 [`userscript/release.md`](userscript/release.md)。
