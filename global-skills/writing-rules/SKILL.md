---
name: writing-rules
description: 写或改文档、代码或注释时自动触发（不弹窗），按场景应用对应的写作规范。
metadata:
  types: [global]
---

# writing-rules

写任何文档、代码或注释前，按任务读一个子文档；本文件不重复子文档细节。

<!-- writing-rules: ignore-change-notes -->

## 路由

- 通用写作、文档取舍、变更注记、内容放哪里 → [`references/general.md`](references/general.md)
- 写或改代码：勿增实体、复用优先、统一概念、极简 UI → [`references/code.md`](references/code.md)
- 写或改注释：何时写、怎么写 → [`references/comments.md`](references/comments.md)
- 论文或长文章的协作写作 → [`references/paper.md`](references/paper.md)
- 编写或评审 `SKILL.md` → [`references/skill-authoring.md`](references/skill-authoring.md)
- 编写或精简项目 `AGENTS.md` → [`references/agents-authoring.md`](references/agents-authoring.md)

## 共用前置

- 一次只读一个子文档；同一事实只维护一处，其余位置用链接。
- 新信息优先并入现有文档；确需新建文件时先问用户。

## 完成标准

- 命令、路径、链接可直接执行或打开。
- 改完运行 `scripts/check-docs.sh <仓库根>`；`--strict` 让警告也失败。
