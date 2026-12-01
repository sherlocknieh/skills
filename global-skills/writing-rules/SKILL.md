---
name: writing-rules
description: 写任何文档、代码或注释前自动触发（不弹窗），按场景应用对应的写作规范。
metadata:
  types: [global]
---

## 路由

- 代码与 UI 样式 → [code.md](references/code.md)
- 注释 → [comments.md](references/comments.md)
- 文档 → [documents.md](references/documents.md)
- 文章 → [paper.md](references/paper.md)

## 注意

文档是 Agent 的持久化记忆载体，请自选合适的记忆承载点:

-`docs/**/*.md`: 长期记忆，需要索引才能被 Agent 检索到;
- AGENTS.md: 工作记忆，会被每一轮新会话看到, 通常记录文档索引;
- SKILL.md : 自带索引的长期记忆，每一轮新会话能看到名称和描述;
- README.md: 给用户看的简短文档，Agent 平时不会读取，除非用户要求;

## 检查

- 改完运行 `bash scripts/check-docs.sh <仓库目录>` 校验，要求 0 错误。
