# 前端与用户脚本

## 通用前端

- 沿用已有工具链与一套包管理器；先跑一次 build / lint / test 记基线。
- 新建项目先问框架；默认 npm + Vite（`server.open: true`）+ ESLint/Prettier + Vitest。
- 只补实际需要的 `dev` / `build` / `preview` 与 lint/test scripts；依赖须有必要，锁文件保持一致。
- 目录按现有结构扩展，只建有用目录；`.gitignore` 覆盖依赖、产物、测试缓存。
- 缺 `AGENTS.md` 按 [`dev-init.md`](dev-init.md) 处理；验证 build 与现有 lint/test。

## Vue 3 + Vite 数据型应用

- 视图只读 store，增删改走 store 动作；组件不复制可变派生数据。
- store 下是一层可互换的数据访问契约（localStorage / HTTP），返回同一形状；派生数据用纯函数重建。
- 纯逻辑放 `utils/` 或 `lib/`，状态层测试不挂载组件。
- 持久化键带版本 `<应用>:<域>:v<版本>`；读取校验形状，损坏或旧版回落种子；界面偏好独立前缀。
- 主题只写根元素 `data-theme`，颜色全用 CSS 变量；支持 `auto/light/dark`，首屏内联脚本先应用避免闪烁。
- 删除、导入、重置前留快照，撤销恢复快照但不重置布局；批量操作整批提示。
- 拖拽容器不用 pointer capture；重叠标签只做遮挡筛选不做位移；画布缩放/平移与元素拖动分开。
- 质量门槛：类型检查 + 生产构建，逻辑用 vitest；多项目固定并错开 dev 端口；子路径部署设 `base`。

## 用户脚本项目

### 新建

- 先按 [`safety.md`](safety.md) 确认目录；在项目根运行 `node "$SKILL_DIR/scripts/scaffold-userscript.mjs"`（可传目录参数）。
- 保留现有 README，合并 `package.json` / `.gitignore`；其他同名文件冲突先报告并停止。
- 用户明确要求时直接初始化，不逐项询问；站点无法推断时用 `https://example.invalid/*` 并提醒修改。
- 只有用户要求运行/测试/构建时才 `npm install`；模板要求 Node ≥ 20.11。
- 改 `project.config.mjs` 的 `sites` 为真实 `@match`；用户要求构建时验证产物 `@version` 与 `.dev/version.txt` 一致。

### 工程约定

- 一个产物、一个入口、一份索引；新增能力先找现有承载点，能改现有文件就不新增模块。
- `main.js` 只装配：按顺序注册初始化与清理，可重复初始化；handler 自己判 URL，不匹配就返回。
- 差异落在配置/适配器，不落在散落的 `if (site === 'x')`；能扩展已有 handler 就不新建文件。
- 选择器常量集中在 `dom.js` 一类文件；不从显示文本反推真实数据。
- 逻辑放纯模块，改功能跑针对性用例；已有共享页面时构建后注入 `dist/*.user.js` 做只读检查，不自行启动浏览器。
- 开发版与正式版共用 `@name` / `@namespace`（安装开发版顶掉正式版是预期）；调试构建只在 `@grant` / `@connect` / 更新地址上有差异。
- Conventional Commits；pre-commit 钩子复用 `.dev/version.mjs`。

### 运行环境与动态 DOM

- 带 `@grant` 时脚本在沙箱运行；读页面全局或拦页面请求统一走 `unsafeWindow`（封成 `pageWindow`），清理时还原。
- 改过的原型方法与 `document` 属性必须可还原；重复注入复用同一份补丁。
- `GM_*` 按存在性探测，缺失退回标准 API；模块顶层不放可能抛错的解析/编码。
- 动态内容用单一共享 `MutationObserver`，selector → callback 注册，只扫变动候选，回调幂等，插入前判存在。
- 框架水合完成前不改它管理的 DOM；水合无变化时补查，按 `load` + 数秒兜底。
- 虚拟列表不按 DOM 顺序重排已有节点，新节点用 CSS 变量占位并 `!important` 覆盖站点内联定位。
- 布局写入用 `rAF` 合并；能监听容器就不整页监听；跨 Shadow DOM 用 `composedPath()`。
- 只改样式不往框架 DOM 插节点；优先驱动站点自己的控件；启发式失败静默退化。
- 清理函数集中登记、入口逆序执行；热重执行钩子挂 `unsafeWindow.__USERSCRIPT_TEARDOWN__`，幂等。

### 迁移现有项目

- 先冻结功能、跑基线、提交/暂存 dirty 工作区；一次一步，每步可构建可回滚。
- 步骤：`project.config.mjs` 收拢元数据与 `@match` → 拷入 `.dev/` 构建脚本并移除旧插件 → 版本写入 `.dev/version.txt` → 入口改 `import.meta.glob` + handler + `lifecycle.js` → `MutationObserver` 收敛到 `ElementTracker` 单例。
- 每步验证：构建产物头部字段一致、版本递增、handler 一次只拆一个、目标站点验证一致。
- 保留现有测试/lint/发布流程，只换承载位置，不改业务逻辑与选择器语义。

### 版本与发布

- 版本唯一来源为 `.dev/version.txt`（或构建配置），格式 `YYYY.MM.DD.HHmm` 按段比较，重复或回拨时顺延；构建失败还原。
- 两种构建策略只选一种：发布式 `build` 先升版本；验证式只在 `release` 递增。都要有只读开关。
- 调试 watch 构建到 `.dev/build/`，本地服务提供整份安装脚本，页面不加载 localhost；重建期间用上一份成功产物兜底；端口冲突顺延并打印实际地址。
- 发布一条命令：升版本 → lint/test → 构建 → 单提交 + `v<版本>` tag → 推送；支持 `--push/--no-push` 与 `--dry-run`，发布时跳过提交钩子避免二次升版本。
- 钩子启用 `core.hooksPath .dev/githooks`，只做升版本+构建+暂存，失败即中断。
- 用仓库声明的包管理器与同一套本地 CLI，不与 npm/npx 混用。

### 严格 CSP 站点

- dev 注入被拦时先确认脚本是否执行（控制台标识、Network 报错、换站对比、装 build 产物对比）；管理器标语法错误先 `node --check`。
- 判定：控制台有 `script-src` 拦截且 build 产物正常且站点 `script-src` 不含 localhost。
- dev 侧用本机提供整份安装脚本（管理器拉取注入）绕开；代价是无 HMR，改完重装点更新再刷新。
- 正式版样式优先 `adoptedStyleSheets`，其次 `GM_addStyle`，最后带 nonce 的 `<style>`（nonce 须在 `appendChild` 前设置）；同 `id` 先移除旧样式。
- Trusted Types 站点用 `createPolicy` 包装 `script.src` / `script.text`；外部资源被拦改由管理器取文本注入（字体仍受 `font-src`）。
- 用探针判断内联是否禁用，再决定降级 UI，不静默失败。
