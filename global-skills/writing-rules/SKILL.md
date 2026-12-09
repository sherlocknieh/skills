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
- 文章与论文 → 先用 [`documents.md`](references/documents.md) 的短而精规则

## 检查

改完运行，要求 0 错误。`<本技能目录>` 全局安装后是 `~/.agents/skills/global-skills/writing-rules`：

```bash
bash <本技能目录>/scripts/check-docs.sh <仓库目录>
powershell -File <本技能目录>/scripts/check-docs.ps1 <仓库目录>
```
