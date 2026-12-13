# 改造现有项目

把项目迁到模板的骨架：元数据一处、版本一处、handler 自收集、清理集中。目标是结构对齐，**行为不变**，所以一次只做一步，每步都能构建、能回滚。

## 迁移前提

- 先冻结功能：迁移期间不顺手改业务逻辑，否则出问题分不清是结构还是行为。
- 先跑一次 `npm run build` 与现有 lint / test，记下基线；迁移后逐个对照。
- 存在 dirty 工作区时先提交或 stash，每步单独一个提交。
- 同时保留旧的构建产物与旧安装地址，直到新产物在目标站点验证通过。

## 先探测

读这些文件再动手，只写确认过的事实：

- `package.json`：构建工具（`vite-plugin-monkey`、`vite-userscript-plugin`、自写 vite 配置、无构建）、包管理器、Node 版本。
- 元数据来源：userscript 头写在 `vite.config.*`、`src/*.meta.js`、还是手写单文件。
- `@match` 分布：是否在多个文件重复出现，运行期是否另有一份站点判断。
- 版本号维护：写在配置、`package.json`、还是手工改。
- 入口与清理：入口文件是否只做装配；监听器、observer、注入节点有没有统一释放。
- 产物与发布：`dist` 是否入库、安装地址指向哪里。

## 步骤 1：元数据单一来源

- 新建 `project.config.mjs`，收拢 `name` / `namespace` / `description` / `output` / `sites` / `grant` / `runAt`。
- 让现有构建从这份配置读，先不改构建方式；构建产物应无差异。
- `@match` 只留 `sites` 一处；运行期需要判断站点时引用同一份数据，不再另写 host 列表。
- 验证：构建后比对 `.user.js` 头部，字段与改动前一致。

## 步骤 2：替换构建

- 把 `.dev/` 的 `userscript.mjs`、`build.mjs`、`version.mjs` 拷进项目，新增 `userscript:build` 命令运行 `node .dev/build.mjs`。
- 产物文件名对齐 `project.config.mjs` 的 `output`；旧插件（如 `vite-plugin-monkey`）连同其配置一起删除，不并存两套。
- 构建产物不压缩，保证 diff 可读；配置使用 `.mjs`，不改变现有 `package.json` 的模块类型。
- 验证：产物可装入管理器，目标站点行为与迁移前一致；临时目录构建一次确认没有残留配置被读取。

## 步骤 3：版本号

- 把当前版本写进 `.dev/version.txt`（首次迁移保持原值，别让版本跳变）。
- 确认 `npm run userscript:build` 升版本、失败还原；`version.txt` 入库，`.dev/build/` 加进 `.gitignore`。
- 删掉旧的手工版本字段，避免两处维护。
- 验证：连续构建两次版本严格递增；产物 `@version` 与 `version.txt` 一致。

## 步骤 4：handler 与清理

- 入口改成 `import.meta.glob` 收集：每个模块导出 `manifest = { order, init }`，入口只排序与注册。
- 把散落的初始化按站点/功能拆成 handler；handler 自己判断 `hostname`，不匹配直接返回。
- `init()` 返回清理函数，统一登记到 `core/lifecycle.js`；入口先执行上一轮 `disposeAll()`。
- 清理键带产物文件名，避免同页其它脚本互拆。
- 一次只拆一个 handler，拆完就构建验证；不要把所有 `if (site === ...)` 一次性重写。

## 步骤 5：动态节点

- 手写的 `MutationObserver` 收敛到 `ElementTracker` 单例；回调保持幂等，插入前先判存在。
- 只跟踪容器，不整页监听；跨 Shadow DOM 用 `composedPath()`。
- 每替换一处就验证该站点，不要批量替换后再排查。

## 不要迁的部分

- 现有测试、lint、格式化工具：能用就保留，迁移不为统一而更换工具链。
- 业务实现与站点适配细节：只换承载位置，不改判断逻辑与选择器语义。
- 已有发布流程：`dist` 入库与否按项目现状决定，只把结论写进 README。
- 一次改不完就停在某一步；半迁移但每步可用的状态，好过一次大重写。

## 完成判据

- `project.config.mjs` 是元数据与 `@match` 的唯一来源，别处无重复定义。
- 每次构建都升版本，产物 `@version` 与 `version.txt` 一致。
- 入口只装配，新增 handler 不改入口；清理集中在 `lifecycle.js`。
- 原有功能、测试、lint 结果与基线一致；目标站点手动验证过一次。
