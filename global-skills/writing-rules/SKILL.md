---
name: writing-rules
description: 写任何文档、代码、注释或回答用户提问时自动触发，按场景应用对应的写作规范。关键字：解释，说明，explain
---

# 写作规范

按产出类型读取对应规范；写代码时同时读取代码与注释规范：

- 代码与 UI 样式 → [`code.md`](references/code.md) 和 [`comments.md`](references/comments.md)
- 注释 → [`comments.md`](references/comments.md)
- 文档（README / docs / AGENTS.md / SKILL.md）→ [`documents.md`](references/documents.md)
- 回答问题/解释内容 → [`explain.md`](references/explain.md)
- 文章/论文 →  [`documents.md`](references/documents.md)

## 硬边界

- 解释现有代码时，默认用户缺少其背后的机制知识：先建立模型，不按字面逐行翻译。
- 解释现有代码时，对话里讲清原理后必须把关键动机写进代码注释；只讲不写算未完成。
