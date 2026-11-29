---
name: dev-init
description: 为项目建立 AI 协作基线：把 AGENTS-example.md 复制为项目 AGENTS.md（保留占位符），已有文件先备份、替换并合并旧内容。适用于新项目接入 AI、缺少 AGENTS.md 或文档约定与现状不符时。关键词：dev-init、AGENTS.md、项目初始化、AI 协作基线、合并。
metadata:
  types: [setup]
---

# dev-init

非常驻；只写项目 `AGENTS.md`、`docs/` 与 Copilot 链接，不改业务代码和工程配置。

## 意图路由

| 情况 | 读哪个 |
| --- | --- |
| 没有 `AGENTS.md`，首次接入 | [`new-project.md`](references/new-project.md) |
| 已有 `AGENTS.md`，需备份、替换、合并旧内容 | [`replace-agents.md`](references/replace-agents.md) |
| 为 Copilot 建项目指令链接 | [`copilot-link.md`](../references/copilot-link.md) |

流程 reference 结束后回到本页执行 Copilot 链接；同一任务只读一个流程 reference。

## 共用前置

`DEV_INIT_DIR` 取本 `SKILL.md` 所在目录，模板与技能同目录：

```bash
DEV_INIT_DIR=${DEV_INIT_DIR:?先设为 setup-skills/dev-init 目录}
test -f "$DEV_INIT_DIR/AGENTS-example.md"
```

在项目根目录执行；路径对不上就问用户，不猜。

## 边界

- 占位符（`<...>`、`[待定]`）保留，不预填未经确认的内容。
- 已有 `AGENTS.md` 必须先备份再替换、去重后询问合并，不逐节打补丁。
- 备份是临时材料，不随提交入库。
- 不改 `.agents/skills/`，不跑其他 init 技能。
