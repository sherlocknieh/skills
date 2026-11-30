---
audience: [user]
---

# global-skills

本目录只放常驻技能：整目录链接到 `~/.agents/skills/global-skills` 后，所有 Agent、所有项目都能在会话开始时看到它们的名称与描述。领域技能放在 `coding-skills/`、`system-skills/`、`learning-skills/`、`user-skills/`，由项目按需安装。

安装步骤与移动仓库后的修复见 [仓库 README](../README.md#1-安装全局技能)。

## 技能一览

| 技能 | 触发时机 | 主要职责 |
| --- | --- | --- |
| [`auto-init`](auto-init/SKILL.md) | 会话首条非提问消息 | 只读自检、按需加载领域技能、安装全局提示词 |
| [`project-init`](project-init/SKILL.md) | 用户明确要求初始化项目或修复全局技能 | 安装项目技能、建项目 `AGENTS.md` 与 Copilot 链接 |
| [`writing-rules`](writing-rules/SKILL.md) | 写文档、代码、注释前 | 按场景提供写作规范并校验文档 |

## auto-init

- 每会话第一次收到非提问消息（问候、测试、命令或直接给任务）时触发；只跑一次，已有自检结果就跳过。纯提问与闲聊不跑。
- 自检脚本只读，输出 `仓库`、`全局提示词`、`全局技能`、`启动目录`、`项目提示词`、`项目技能`、`项目基本情况` 七段，后三段仅项目仓库有。

```bash
~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh          # 完整速报
~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh --brief  # 首条任务消息
```

- 说「你好」「测试」或问准备情况给完整速报；直接给任务只转述四到五行结论。正常项只给结论，异常项带下一步。
- 出现具体任务时判断要不要加载领域技能，见 [skill-loading.md](auto-init/references/skill-loading.md)：临时加载只读 `SKILL.md`，安装转交 `project-init`。
- 说「提交」时先查项目是否已初始化，见 [submit-check.md](auto-init/references/submit-check.md)。
- 全局提示词按 [install-global.md](auto-init/references/install-global.md) 检测、安装与修链；查看状态用 `auto-init/scripts/install-agents.sh --list`。
- 目录角色与写入边界见 [path-safety.md](auto-init/references/path-safety.md)；特殊目录与系统目录不做项目初始化。
- 项目侧只检测与转交：不建项目 `AGENTS.md`、不跑项目 init 技能。Copilot 会话缺 `.github/copilot-instructions.md` 时，弹窗确认后运行 `project-init/scripts/ensure-copilot-link.sh`。

## project-init

- 只在用户明确要求「初始化项目」「新建项目」「切换项目类型」「重建项目链接」，或安装、修复全局技能时加载；不主动探测。
- 项目初始化按 [project-setup.md](project-init/references/project-setup.md) 编排：确认目录角色与目标项目 → 询问场景 → 安装项目技能 → 建 `<project>/AGENTS.md` 与 Copilot 链接 → 执行场景 init 技能 → 校验并报告。
- 项目技能默认建链接，仓库更新自动生效；需要固定版本或在项目内修改时用 `--copy`：

```bash
global-skills/project-init/link-skills.sh --scenario dev --scenario system [--copy] [技能...]
```

- 全局常驻技能安装见 [global-install.md](project-init/references/global-install.md)：`link-skills.sh --scenario global` 只建 `~/.agents/skills/global-skills` 整目录链接，并清理旧版散链接；仓库搬家后重跑即可。
- 路由不确定时读 [init-routing.md](project-init/references/init-routing.md)；`dev-init`、`frontend-init`、`system-init`、`opencode-init` 等一次性技能在 `setup-skills/`，不常驻。
- 边界：不做自检、按需加载与提交前检查；`global` 不能与项目场景混用；`$HOME`、XDG、`/etc`、`/usr` 等目录拒写，不用 `--force` 绕过。

## writing-rules

- 任何写入文档、代码、注释或文章的动作前自动加载（不弹窗），把产物当作 Agent 的持久化记忆来写。

| 场景 | 规范 |
| --- | --- |
| 代码 | [code.md](writing-rules/references/code.md) |
| 注释 | [comments.md](writing-rules/references/comments.md) |
| 文档 | [documents.md](writing-rules/references/documents.md) |
| 文章 | [paper.md](writing-rules/references/paper.md) |

- 文档再按类型细看：[agents.md](writing-rules/references/agents.md) 管 `AGENTS.md` 正文取舍，[skills.md](writing-rules/references/skills.md) 管 `SKILL.md` 与 `references/`。
- 记忆承载点：`docs/` 长期记忆，`AGENTS.md` 工作记忆，`SKILL.md` 自带索引的长期记忆，`README.md` 只给用户看。

```bash
bash global-skills/writing-rules/scripts/check-docs.sh "$PWD"
```

- 改完要求 0 错误；警告逐条判断。校验范围：相对链接、单节行数、`SKILL.md` 入口行数、变更注记。

## 协作关系

```mermaid
flowchart TD
  H[会话首条非提问消息] --> A[auto-init<br/>只读自检与速报]
  A -->|缺项目技能/提示词| P[project-init]
  A -->|全局提示词缺失| G[install-global<br/>多 Agent 全局路径]
  A -->|具体任务| L[临时加载领域技能]
  P --> S[setup-skills<br/>dev/frontend/system/opencode]
  P --> R[项目 .agents/skills<br/>+ AGENTS.md + Copilot 链接]
  W[writing-rules] -.约束所有写入.-> A
  W -.-> P
```

- 三者都不主动改业务代码：`auto-init` 只读检测与转交，`project-init` 只装技能和项目指令，`writing-rules` 只提供规范与校验。
- 领域技能按 `metadata.types` 由 `link-skills.sh` 生成场景清单，不进 `global-skills/`。

## 目录结构

```text
global-skills/
  auto-init/       # 自检脚本与按需加载、提交、路径、全局安装流程
  project-init/    # 项目初始化编排、场景安装脚本、全局技能安装
  writing-rules/   # 代码/注释/文档/文章规范与 check-docs.sh
```
