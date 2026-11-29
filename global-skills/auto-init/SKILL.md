---
name: auto-init
description: 常驻自动检测层（自动触发）：会话开场只打招呼或说「测试」时自检当前 Agent 的全局提示词；用户出现具体任务时识别工作类型，提议临时加载、链接安装或复制安装对口技能；用户说「提交」时检查项目是否已初始化并提议初始化；判定当前目录能不能写项目文件。只做检测、提议与临时加载；用户点名 project-init 或明确说「初始化项目」时直接转 project-init，本技能不执行初始化。关键词：auto-init、自动检测、智能识别、你好、hi、hello、测试、问候自检、全局提示词、提交、项目未初始化、工作类型、按需加载、临时加载、链接安装、复制安装、目录判定、特殊目录、家目录、修输入法、蓝牙、GNOME、调试、学习、做视频。
---

# auto-init

常驻的自动检测层。只做三件事：识别当前会话需要什么、向用户提议、按用户选择临时加载或转交。不替用户做初始化写操作。

真正初始化项目、安装全局技能或安装全局 `AGENTS.md` 时，由用户手动触发的 [`project-init`](../project-init/SKILL.md) 执行。本技能发现需要初始化时，只弹窗确认；用户同意后转交，不自己动手。

## 意图路由

| 用户在做的事 | 读哪个 |
| --- | --- |
| 只打招呼、说「测试」、问全局提示词/全局技能装好没 | [`references/greeting-check.md`](references/greeting-check.md) |
| 出现具体任务，判断要不要加载领域技能 | [`references/skill-loading.md`](references/skill-loading.md) |
| 说「提交」，或要判断项目是否已初始化 | [`references/submit-check.md`](references/submit-check.md) |
| 判断当前目录能不能写项目文件、要不要临时加载 | [`references/path-safety.md`](references/path-safety.md) |

一次只读一个 reference，不要整组读完，也不要凭记忆补流程。意图不明确时先问一句。

## 定位源仓库

本技能位于仓库 `global-skills/auto-init/`；全局安装时 `~/.agents/skills/global-skills` 是整个目录的符号链接，`readlink -f` 会解析回仓库：

```bash
AUTO_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/auto-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/auto-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$AUTO_INIT")")
test -f "$REPO_ROOT/global-skills/project-init/link-skills.sh" && echo "$REPO_ROOT"
```

路径对不上时问用户仓库位置，不要猜；定位不到就跳过依赖仓库的操作。

## 共用前置：目录角色

先判启动目录，再决定临时加载还是转交；特殊目录不做项目初始化：

| 角色 | 判定 | 处理 |
| --- | --- | --- |
| 技能源仓库 | 同时有 `AGENTS.md` 与 `global-skills/project-init/link-skills.sh` | 只维护/提交，不初始化 |
| 项目仓库 | `git -C <dir> rev-parse --show-toplevel` 成功 | 可提议链接安装；需要建项目 `AGENTS.md` 时转 `project-init` |
| 用户特殊目录 | `$HOME` 本身、`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、XDG 用户目录 | 只临时加载，不写任何文件 |
| 系统目录 | `/etc`、`/usr`、`/opt` 等 | 按系统技能处理，最小改动 |

从子目录启动时先上溯到 git 根。判定细节读 [`references/path-safety.md`](references/path-safety.md)；写入边界以它为准。

## 边界

- 自动检测每类每会话最多问一次；用户选过「跳过」就不再问同一场景。
- 用户未明确选择前不写文件；选择链接/复制安装时只写 `.agents/skills/`，不建 `AGENTS.md`、`.github/copilot-instructions.md`，也不跑 init 技能。
- 临时加载只读源仓库的 `SKILL.md`，不复制、不建链接。
- 不重复 `project-init` 的初始化编排；用户明确说「初始化项目」或点名 `project-init` 时，直接交给它。
- 只报告本次真实发生的事，不预告未执行的动作。
