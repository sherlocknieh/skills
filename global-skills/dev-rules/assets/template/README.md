---
audience: [user]
---

# 油猴脚本项目

基于 Vite 的用户脚本骨架：原生 ES Module、单文件产物、watch 调试、时间戳版本号。内置多站点 handler 自动收集、可重复注入的清理机制和动态元素跟踪。

适用 Tampermonkey / Violentmonkey，产物是 `dist/` 下的单个 `.user.js`。

## 快速开始

1. `npm install`
2. 修改 `project.config.mjs` 的 `name`、`namespace`、`description`、`output`、`sites`
3. 把默认的 `https://example.invalid/*` 换成实际站点
4. 在 `src/handlers/` 新建业务 handler
5. `npm run __USERSCRIPT_DEV_SCRIPT__` 调试，`npm run __USERSCRIPT_BUILD_SCRIPT__` 发布

替换 `src/assets/icon.svg` 即可换图标。

需要 Node 20.11 或更高。

## 目录结构

```text
.
├── project.config.mjs       # 脚本元数据与 @match
├── .dev/                    # 构建与调试，不需要改
├── src/
│   ├── main.js              # 入口：收集 handler、注册清理
│   ├── assets/icon.svg
│   ├── core/
│   │   ├── ElementTracker.js
│   │   └── lifecycle.js
│   └── handlers/            # 站点业务 handler
└── package.json
```

新增站点或功能，一般只动 `project.config.mjs` 和 `src/handlers/`。

## 写一个 handler

每个 handler 导出 `manifest = { order, init }`。入口用 `import.meta.glob` 自动收集，不需要改 `src/main.js`。

`init()` 返回清理函数；重复注入时按逆序调用。监听器、注入节点、定时器和异步资源都在这里释放。

多个站点时，每个 handler 自己判断 `location.hostname`，入口不负责过滤。

## ElementTracker

站点脚本随时插入节点，用 `ElementTracker` 统一监听，不要自己写 `MutationObserver`：

```js
new ElementTracker().track('.item', (el) => {
    // 元素出现时处理
});
```

它是单例，由 `core/lifecycle.js` 统一清理，handler 里不要调用 `dispose()`。没有稳定选择器时用 `trackStructure(test, callback)`。

## 构建与版本

`npm run __USERSCRIPT_BUILD_SCRIPT__` 先按本地时间生成 `YYYY.MM.DD.HHmm` 版本号，再构建到 `dist/`。同一分钟重复构建会顺延，构建失败会还原版本号。

版本号只维护 `.dev/version.txt`，不要手改。

## 调试

`npm run __USERSCRIPT_DEV_SCRIPT__` 启动 watch 构建和本地安装页，默认 5174 端口，被占用时自动 +1 顺延（最多 20 次），终端会打印实际地址：

```bash
npm run __USERSCRIPT_DEV_SCRIPT__ -- --port 5180
```

开发版与正式版使用相同的 `@name` 和 `@namespace`，脚本管理器会将它们视为同一脚本；安装或更新开发版可能替换正式版。改完代码重新打开安装地址点「更新」，再刷新目标站点。

站点 CSP 常禁止 `unsafe-eval`，所以模板不做 eval 热更，只走整份脚本注入。

## 发布

`npm run __USERSCRIPT_BUILD_SCRIPT__` 生成 `dist/`，模板默认把它加入 `.gitignore`。

需要 raw 安装链接时，把 `dist/` 从 `.gitignore` 移除并提交构建产物，安装地址形如：

```text
https://raw.githubusercontent.com/<user>/<repo>/main/dist/<output>
```

## 约定

- `manifest = { order, init }`：`order` 小者先初始化。
- 生产版默认 `@grant none`，不能用 `GM_*`；在 `project.config.mjs` 把 `grant` 改成数组，插件会扫描产物自动补齐。
- `runAt` 控制注入时机，默认 `document-idle`；改成 `document-start` 时 handler 要自己等 DOM。
- 站点 class 常是构建产物，改版后同步 handler 顶部的选择器常量。
- 新增需要全局清理的 core 模块，在 `src/core/lifecycle.js` 的 `disposeAll()` 里登记。
