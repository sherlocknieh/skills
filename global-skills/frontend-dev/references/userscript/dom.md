# 运行环境与动态 DOM

> 所属技能：[frontend-dev](../../SKILL.md)。骨架、版本发布、CSP 与验证在入口文档。

## 运行环境（沙箱）

- 带 `@grant` 时脚本在沙箱运行，`window` 不是页面 window；要拦页面请求或读页面全局，统一从 `unsafeWindow` 取（封装成 `pageWindow`），清理时还原。
- 改过的原型方法、`document` 属性必须可还原；重复注入复用同一份补丁，避免原型被层层包装。
- `GM_*` 按存在性探测，缺失时退回标准 API；配置存项目自己的 storage key，dev 与正式版自然共享。
- 模块顶层不放可能抛错的解析/编码：顶层异常会中断整个初始化；文本转 data URI 用 `encodeURIComponent`，`btoa` 只接受 Latin-1。

## 动态 DOM

- 动态内容用 observer，不用计时轮询：全脚本共用一条 `MutationObserver`，selector → callback 注册、只扫变动候选、批量变动合并到一个窗口；回调必须幂等，插入前先判存在。
- 框架水合完成前不要改它管理的 DOM（React 用 `__reactFiber$` 且 `readyState === 'complete'` 判断）；水合无 DOM 变化时补查一次，一直不出现按 `load` + 数秒兜底放行。
- 虚拟列表会回收/移动 DOM：不要按 DOM 顺序重排已有节点；一次性装箱，新节点只算自己的位置、用 CSS 变量占位，站点后续写入的内联定位用 `!important` 覆盖；站点自己排好版时交还。
- 高度测量与布局写入用 `requestAnimationFrame` 合并，避免连续读写抖动；SPA 路由只刷新状态与锚点，不重建实例。
- 能监听容器就不整页监听；跨 Shadow DOM 用 `e.composedPath()`，必要时捕获阶段。

## 站点适配

- 只改样式、不往框架管理的 DOM 插节点：重渲染会抹掉插入物；触屏适配用媒体查询包住规则，`matchMedia` 变化时启停并清理。
- Shadow DOM：外层文档规则优先级高于 `:host`，站点重置会盖掉宿主样式；宿主自身属性写内联 style，内部元素用 Shadow 样式。
- 优先驱动站点自己的控件（静音、展开等），保持状态与图标同步；合成事件用 `isTrusted` 过滤，需要时补完整 `mousedown → mouseup → click`。
- 启发式识别先用渲染尺寸与最小阈值，0×0 才退回 `naturalWidth` / 属性；命中失败静默退化，不抛错、不阻塞页面。
- 不改写、不复制应用自己的节点：加属性、`order`、插入自己的行，保留选中态、菜单和键盘行为。
- 自动播放/取消静音受用户手势限制：无手势时先静音播放，首次可信手势再解除；站点在事件处理器里重新静音时用微任务补一次。

## 清理与重复注入

- 入口先判断「已初始化」再 dispose（`runtime.initialized` + `dispose()`）；清理函数集中登记，入口逆序执行。
- 热重执行钩子挂在页面 window（`unsafeWindow.__USERSCRIPT_TEARDOWN__`），必须幂等；单例 observer 只由入口释放一次。
