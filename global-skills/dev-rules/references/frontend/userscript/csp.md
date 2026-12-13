# 严格 CSP 站点

两条战线分开看：dev 调试被页面拦的是 `script-src`，正式版注入被拦的是 `style-src` / `font-src`。dev 侧模板已经绕开，正式版仍需按下面的原则处理。

## 先做 30 秒排查

「改了很多次都看不到效果」先别继续改业务代码，按顺序确认脚本是否真的执行：

1. 控制台搜脚本自己的标识（banner、`[前缀]` 日志）：一条都没有 → 脚本根本没运行。
2. Sources / Network 里找脚本请求：被拦时有 `violates the following Content Security Policy directive`，Console 里也可能只留一行 `Refused to load the script`。
3. 换个站点打开同一份脚本：别的站正常、这个站全无反应 → 是站点 CSP，不是构建或热更坏了。
4. 把 `npm run userscript:build` 的产物装进管理器再打开同一页：能工作 → 锁定为 dev 注入被拦。
5. 管理器里标「语法错误」或装完连一行日志都没有 → 不是 CSP，先 `node --check` 生成的安装脚本。

## 症状与判定

三条都对上才是 CSP，不要再去怀疑业务代码：

1. 控制台有 `Loading the script 'http://localhost:...' violates the following Content Security Policy directive: "script-src ..."`。
2. build 产物装进管理器后同一页面正常。
3. 站点响应头 `content-security-policy` 的 `script-src` 不含 `localhost` / `127.0.0.1`。

原理：让页面去加载 localhost 的 module 脚本，能否执行由页面 `script-src` 决定；源不在白名单就整份脚本不执行。`vite-plugin-monkey`、`vite-userscript-plugin` 都走这条路，纯主机白名单站点上换插件没有收益。

## dev：模板已绕开

- 模板的 `npm run userscript:dev` 只在本机提供整份安装脚本，由管理器自己拉取并在其上下文注入，页面不请求 localhost → 不受 `script-src` 约束。
- 代价是没有 eval 热更：改完代码重新打开安装地址点「更新」，再刷新目标站点。
- 要 HMR 只有两条路：自建 Chrome 用 CDP 的 `Page.setBypassCSP`，或临时装 Disable-CSP 扩展；两者都让调试期失去 CSP 保护。

## 正式版：运行时兜底

开发期能绕开，正式版就在页面里跑，注入点必须按优先级降级：

- 样式优先用 `adoptedStyleSheets`：不受 `style-src` 约束，也没有 `'unsafe-inline'` 问题，document 与 ShadowRoot 都能用。
- 其次 `GM_addStyle`：管理器注入，绕过页面 CSP，但只能写进页面文档，ShadowRoot 无对应 API。
- 最后才是带 nonce 的 `<style>`：nonce 必须在 `appendChild` **之前**设置，之后再改无效。
- 同 `id` 再注入先移除旧的，否则热更新会叠加样式。
- Trusted Types 站点（如 Gemini）在设置 `script.src` / `script.text` 时直接抛错，要用 `createPolicy` 包一层；同名策略被占用时换随机后缀。
- 外部样式/脚本被拦时，改由管理器取文本再注入；`@font-face` 仍受 `font-src`，换不了。
- 用探针判断 `style-src` 是否禁了内联，再决定是否启用降级 UI，不要静默失败。

## 坑清单

- 生产版布局崩、日志无报错 → 严格 `style-src` 站点上直接 `createElement('style')`，改用构造式样式表。
- 图标字体或补丁不加载 → CDN 被 `font-src` / `script-src` 拦，改走管理器取文本。
- 设 `script.src` 直接 throw → Trusted Types，用策略包一层。
- nonce 写了没生效 → 在 `appendChild` 之后才赋值。
- 装完 dev 版正式版不见了 → 安装名加 `(dev)`；反过来就是同名覆盖。
- 两版同时在页面互相顶掉 → dev 构建给独立实例标识（宿主 id、层级、菜单文案）。
- 改了源码刷新还是旧代码 → 确认 watch 输出路径与安装地址指向同一产物。
- 端口冲突 → dev 服务自动 +1 顺延（最多 20 个），按终端打印的实际地址安装；要固定端口用 `--port` / `US_DEV_PORT`，并避开 dev server 的 5173。

## 取舍

- Disable-CSP 扩展：不改代码，但调试期所有站点失去保护。
- `@require http://localhost:...`：同样不受 CSP，但管理器缓存 `@require`，改代码要重装。
- CDP `Page.setBypassCSP`：保留 HMR 与源码断点，代价是多一个浏览器实例和版本差异。
