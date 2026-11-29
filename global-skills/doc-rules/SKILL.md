---
name: doc-rules
description: 编写或修改项目文档或技能文档时使用；同一信息只维护一处，写完验证命令与链接。
metadata:
  types: [global]
---

# doc-rules

写任何 `.md` 前按路由读一个子文档；代码注释见 `comment-rules` 技能，不在本技能范围。

<!-- doc-rules: ignore-change-notes -->

## 路由

- 通用写法、精简指标、变更注记、内容放哪里 → [`references/writing-rules.md`](references/writing-rules.md)
- 编写或评审 `SKILL.md` → [`references/skill-authoring.md`](references/skill-authoring.md)
- 编写或精简项目 `AGENTS.md` → [`references/agents-authoring.md`](references/agents-authoring.md)

## 共用前置

- 一次只读一个子文档；本文件不重复子文档里的细节。
- 同一事实只维护一处，其余位置用链接。
- 新信息优先并入现有文档；确需新建文件时先问用户。

## 完成标准

- 命令、路径、链接可直接执行或打开。
- 改完运行 `scripts/check-docs.sh <仓库根>`；`--strict` 让警告也失败。
