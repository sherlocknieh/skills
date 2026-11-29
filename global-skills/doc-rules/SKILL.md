---
name: doc-rules
description: 编写或修改项目文档或技能文档时使用；同一信息只维护一处，写完验证命令与链接。
metadata:
  types: [global]
---

# doc-rules

适用于项目文档与技能文档；代码注释见 `comment-rules` 技能（dev 场景）。

<!-- doc-rules: ignore-change-notes -->

## 读者与目标

文档只有两类读者：Agent 拿它当长期记忆，避免反复通读项目；用户拿它快速上手。两者都要求短而精——密度高、不用猜、不烧 token。

## 写到什么程度

- 验收标准：读完能回答「改 X 动哪里、依赖哪些契约、哪里会炸」，不用再读源码。
- 必写：入口与调用链、关键数据结构与接口契约、不变量与失败模式、文件职责。
- 不写逐行逻辑和命名已自解释的细节；代码只留签名或最小调用示例。
- 与源码冲突时以源码为准并立刻改文档；过期文档比没有更贵。

## 短而精的硬指标

- 同一事实只出现一次，其余位置用链接，不复述段落。
- 单节 ≤ 12 行，单条规则 ≤ 2 行；超出就拆节或删冗余。
- 能用清单就不写段落，同类项合并为一行；技能文档（`SKILL.md`、`references/`）不画表格，逐项判断用「条件 → 动作」清单。
- 加内容前先删等价旧内容，净增行数尽量为零。
- 长度上限见 [`references/skill-authoring.md`](references/skill-authoring.md) 第 3 节，不在本文件重复数字。

## 变更注记

文档只写现状。判别问句：这句话只有读过旧版的人才需要吗？是 → 删。

- 「不需要先算 `$REPO_ROOT`」→ 删掉，或写「脚本自行解析仓库」。
- 「已改为调用脚本」→ 写当前用法：「运行 `scripts/x.sh`」。
- 「实现只有一处」→ 写职责：「由 `scripts/x.sh` 处理」。
- 「原来」「以前」→ 只写现在的事实（描述旧版本行为时保留）。

`check-docs.sh` 第 4 项按脚本内 `CHANGE_PAT` 告警，代码块不查。

## 写在哪里

- 安装、用法、限制 → `README.md`。
- Agent 会话规则 → 项目 `AGENTS.md` 或全局 `GLOBAL-AGENTS.md`。
- 技能入口与流程 → `SKILL.md`；细节进 `references/`。
- 当前状态与下一步 → `docs/status.md` 或项目约定文件。
- 设计说明、长流程 → `docs/` 或仓库约定目录。

## 通用要求

- 删除失效描述；一次只改受影响章节，不顺手重写无关内容。
- 命令、路径、链接必须可直接执行或打开。
- 不写会过时的清单，需要时给出生成命令；新信息优先补进已有文档，确需新建时先问用户。

## 项目文档

- 分层：`README.md` 给使用者（安装、配置、用法、限制、示例）；`docs/` 给维护者（架构、流程、已知坑、决策记录）；`AGENTS.md` 给 Agent（规则、边界、触发条件），写法见 [`references/agents-authoring.md`](references/agents-authoring.md)。
- 状态文档只写现状：到哪一步、下一步做什么，过期条目直接改写，不留变更摘要与时间线；文档地图写「什么时候去读」，不写「那个文件里有什么」。
- 变更后只同步受影响章节，不整篇重写；新增文件或改职责时同步架构与目录文档。

## 技能文档

入口、frontmatter、正文写法、链接规则与提交前自检见 [`references/skill-authoring.md`](references/skill-authoring.md)。

## 完成标准

- 新增或修改的命令能跑通，相对链接与代码路径一致。
- 改完运行 `scripts/check-docs.sh <仓库根>`；`--strict` 让警告也失败。
- 改了技能时，按 [`references/skill-authoring.md`](references/skill-authoring.md) 第 6 节自检。
- 本轮改过 `.md`：确认是加载本技能后写的。
