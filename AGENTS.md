# 当前项目规则

## 项目概述

Agent 技能与提示词库。

## 技能分工

- `skill-installer`：全局技能目录与各 Agent 全局提示词的安装/修复/卸载；项目技能安装到 `.agents/skills/`（`references/project-skills.md`）；项目 `AGENTS.md` 最小骨架与 `.github/copilot-instructions.md` 链接（`references/project-agents.md`）。
- `dev-rules`：项目 `AGENTS.md` 完整模板、替换与合并，以及开发规范；安装类操作一律引用 `skill-installer`，不再在本技能内自带副本。

## 语言约定

- 技能文档正文一律用中文；`name` 字段、路径、链接、代码块内容保留原文。
- `learning-skills/` 全部文件已中文化，新增或修改时沿用中文，不混入英文段落。

## 自动提交

- 每轮改动后弹窗询问是否提交。
- 提交前确认有没有会话外改动，有则先问（仅本轮 / 一起 / 分批）。

## 自动记忆

- 每轮改动完成后，询问是否把获得的新信息、新状态写入AGENTS.md/文档/技能。
