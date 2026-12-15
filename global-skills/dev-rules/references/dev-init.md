# 项目 AGENTS.md

适用：新建、替换或合并项目 `AGENTS.md`。只写 `AGENTS.md`、`docs/` 与 Copilot 链接，不改业务代码和工程配置，在仓库根执行。模板见 [`../assets/AGENTS-example.md`](../assets/AGENTS-example.md)，`$SKILL_DIR` 定位见 [`../SKILL.md`](../SKILL.md)。

## 新建

- 摸清现状：读 `package.json`、`pyproject.toml`、`go.mod` 与锁文件确认技术栈和真实命令；跑一次基线记录已有失败。
- 复制模板：`cp "$SKILL_DIR/assets/AGENTS-example.md" AGENTS.md`；保留占位符（弹窗入口），不预填猜测，可删不适用小节。
- 必留章节：`开发流程`、`实现约定 → 调试约定`、`自动记录`、`记忆落点`、`自动提交`、`文档导航`。
- 调试约定硬规则：只跑构建/测试/类型检查；启动浏览器或操作已共享页面先弹窗；用户脚本只读注入是例外，写操作仍先问。
- 细节放 `docs/` 并在文档导航留指针：功能 → `docs/features/<域>.md`，机制 → `docs/logic/<机制>.md`，取舍 → `docs/decisions/NNNN-<主题>.md`，用户说法 → `docs/keyword-index.md`，坑 → `docs/known-issues.md`。
- 校验：章节齐全、占位符保留、命令实际跑过、导航路径存在或标注何时创建、无其他项目示例残留。

## 替换

- 备份：`mkdir -p docs && cp AGENTS.md docs/AGENTS-legacy.md`；同名已存在时加时间戳，不覆盖。
- 用模板覆盖 `AGENTS.md`，确认过的事实填回，其余保留占位符。
- 拿备份逐条去重，只留模板未覆盖的项目内容，弹窗让用户选：
  - 自动合并 → 细节搬进 `docs/` 并留指针，删备份。
  - 我自己合并 → 保留备份，给出路径与残留清单。
  - 先放着 → 保留备份，报告说明旧内容未搬。
- 细节外移落点：逐文件职责 → `docs/architecture.md`，编码约定 → `docs/rules.md`，站点/环境坑 → `docs/known-issues.md`，开发命令 → 已有文档留指针。
- 收尾：每条事实只留一处；备份是临时材料，提交前问用户是否入库；按 `skills-manager` 的 [`project-agents.md`](../../skills-manager/references/project-agents.md) 复核 Copilot 链接。
