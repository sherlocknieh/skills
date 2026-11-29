---
name: skills-init
description: 全局唯一入口：安装全局技能、初始化项目（项目技能 + AGENTS.md + Copilot 链接）、安装/修复全局 AGENTS.md，并按会话任务提议加载对口技能。用户只打招呼或说「测试」时顺带自检当前 Agent 的全局提示词是否已装好。关键词：skills-init、你好、hi、hello、测试、初始化、初始化项目、新项目、提交、全局技能、全局 AGENTS.md、全局提示词、修链、按需加载、临时加载、链接安装、复制安装、工作类型、修输入法、蓝牙、GNOME、调试、学习、做视频。
---

# skills-init

职责：本仓库唯一常驻的技能。所有安装与初始化都从这里进入；再根据对话里的真实需求识别工作类型，只在该项目缺少对应技能时提议一次加载方式。

## 问候与测试时自检

用户开场只说「你好」「hi」「hello」「测试」这类话，或问「全局提示词装好了吗」时，做一次全局 `AGENTS.md` 自检。这是原 `agents-init` 的自动触发机制，现在由本技能承接；每个会话最多一次，用户选过「跳过」就不再问。

1. 按本文「定位源仓库」拿到 `$REPO_ROOT`；定位不到就只回问候，不要追问仓库位置。
2. 只查当前 Agent：

```bash
"$REPO_ROOT/setup-skills/agents-init/install-agents.sh" --detect
```

3. 按输出处理：

| `--detect` 结果 | 动作 |
| --- | --- |
| 退出码 0，全局指令「已链接」 | 只回一句「全局提示词已就绪（<agent>）」，不弹窗、不读 `agents-init` 正文，继续用户的事 |
| 退出码 0，状态为「指向别处」「实体文件」「无链接」 | 弹窗说明该 Agent 还没装好全局提示词，选项「安装/修复」/「跳过」；选执行就读取 `setup-skills/agents-init/SKILL.md` 走它的安装流程，选跳过就保持原样 |
| 退出码 3（不在内置表或未识别） | 不要猜路径；说明识别结果，问用户是哪个 Agent 或直接给全局指令路径；用户不想处理就跳过 |

4. 纯问候不必长篇汇报；一旦执行安装，按 `agents-init` 第 5 节只讲实际发生的事。

## 初始化路由

一次性技能都放在 `<仓库>/setup-skills/`，不常驻、不装进 `~/.agents/skills`。需要时读取对应的 `SKILL.md` 按步骤执行，只读当前任务要用的那一个：

| 用户要做的事 | 读哪个 | 说明 |
| --- | --- | --- |
| 安装 / 修复 / 卸载全局 `AGENTS.md`；某个 Agent 读不到全局规则 | `setup-skills/agents-init` | 一次性，通常只跑脚本 |
| 初始化项目：项目技能 + 项目 `AGENTS.md` + Copilot 链接；切换项目类型；重建项目链接 | `setup-skills/project-init` | 项目初始化的总编排 |
| dev 场景建项目 `AGENTS.md` | `setup-skills/dev-init` | 一般由 `project-init` 第 8 节接续调用 |
| 前端工程配置补全 | `setup-skills/frontend-init` | 由 `project-init` 在 dev 场景调用 |
| 系统管理项目补「系统环境」章节 | `setup-skills/system-init` | 由 `project-init` 在 system 场景调用 |
| OpenCode 用户设置与 MCP | `setup-skills/opencode-init` | 由 `project-init` 在需要时调用 |

后四个是 `project-init` 的子步骤：用户没有单独点名时，按 `project-init` 的编排走，不要跳过它直接改项目文件。

## 用户只说「提交」

当前仓库就是本 skills 仓库（根目录同时存在 `AGENTS.md` 与 `global-skills/skills-init/`）时，只提交现有工作区改动：跳过初始化检查与弹窗，不新增初始化文件。

在其他项目里，手动说「提交」说明项目可能还没初始化自动提交约定。先确认：

```bash
grep -q '^## 自动提交' AGENTS.md && echo rules-ok
test -d .agents/skills && echo skills-ok
```

两条都命中时不要重复初始化，直接按既有约定提交。未命中时弹窗，标题写「检测到「提交」，触发 skills-init 技能:」，正文两句话：

> 本项目还未初始化，所以没有自动提交规则。要现在初始化吗？

选项：「现在初始化（project）」/「跳过」。选前者转到 `setup-skills/project-init` 按它的流程执行；选跳过就只做本次提交，不要补任何文件。

## 安装全局常驻技能

用户明确要求安装全局技能、初始化新环境或切换 Agent 时，把整个 `global-skills` 目录链接到 `~/.agents/skills/global-skills`：

```bash
SKILLS_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/skills-init/SKILL.md)")
"$SKILLS_INIT/link-skills.sh" --scenario global
```

`--scenario global` 只产出这一条目录链接，等价于 `ln -sfn <仓库>/global-skills ~/.agents/skills/global-skills`，顺带清掉旧版留下的逐技能散链接。仓库换路径后重跑该命令即可恢复，不要逐个修链接。

仓库根目录需要同时包含 `AGENTS.md` 与 `global-skills/skills-init/`。全局只暴露 `global-skills` 这一层，所以该目录只放常驻技能（当前只有本技能）；初始化技能在 `setup-skills/`，领域技能按需安装到项目，不要把整个技能仓库链入全局目录。

## 全局提示词

全局 `AGENTS.md` 由一次性技能 `setup-skills/agents-init` 负责，它**不常驻**，也不要装进 `~/.agents/skills`。用户要安装、修复或卸载全局提示词，或发现某 Agent 读不到全局规则时：

1. 按本文「定位源仓库」拿到 `$REPO_ROOT`；
2. 临时读取 `$REPO_ROOT/setup-skills/agents-init/SKILL.md`，按它的步骤执行（不建链接）；
3. 只想快速动手时，直接跑 `$REPO_ROOT/setup-skills/agents-init/install-agents.sh --list` 查看状态。

## 何时判断

- 会话开头用户直接给出具体任务，例如「修一下输入法」「这个 bug 帮忙看下」「讲讲 Transformer」
- 会话中途首次出现明确的领域任务，且此前没有判断过
- 用户明确要求查找或安装技能
- 用户提到初始化、新项目接入、提交约定

纯闲聊、只问一句事实、或用户已明确要求直接动手且不需要专项技能时跳过。不要在每个问题上都判断。

## 工作类型映射

| 工作类型 | 场景 | 典型信号 |
| --- | --- | --- |
| 软件开发 | `dev` | 写/改代码、修 bug、调试、测试、重构、脚本、前端后端 |
| 系统管理 | `system` | Fedora/GNOME、输入法、蓝牙、Wi-Fi、驱动、桌面、远程桌面、OpenCode 配置 |
| 学习 | `learn` | 学习、讲解、原理、概念、调研、帮我理解 |
| 内容创作 | `create` | 视频、PDF、文档、封面、语音、字幕、排版 |
| 其他 | `other` | 都不贴切，按名补单个技能 |

拿不准时选最接近的一项，在弹窗里说明理由，不要一次列出全部场景让用户做选择题。

## 先查已装

```bash
ls .agents/skills 2>/dev/null
ls ~/.agents/skills/global-skills 2>/dev/null
```

- 该场景需要的技能已在项目或全局技能目录里：不弹窗，直接继续任务
- 项目没有 `.agents/skills/`，或缺少该场景的关键技能：进入下一步
- 用户本次会话已选过「跳过」：同一场景不再询问

## 定位源仓库

`skills-init` 自身位于仓库 `global-skills/skills-init/`；全局安装时 `~/.agents/skills/global-skills` 是整个目录的符号链接，`readlink -f` 会一路解析回仓库：

```bash
SKILL_DIR=$(dirname "$(readlink -f ~/.agents/skills/global-skills/skills-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/skills-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$SKILL_DIR")")
test -f "$REPO_ROOT/global-skills/skills-init/link-skills.sh" && echo "$REPO_ROOT"
```

路径对不上时问用户仓库位置，不要猜。

## 弹窗

用提问工具，标题写「检测到<工作类型>任务，触发 skills-init 技能:」，正文说明推荐场景和将加载的技能，选项：

| 选项 | 行为 |
| --- | --- |
| 临时加载 | 本次会话直接读源仓库里的 `SKILL.md` 并按它执行；不写任何文件 |
| 链接安装 | 项目内在 `.agents/skills/` 逐技能建符号链接，跟随仓库更新；全局安装则是整目录链接；项目仓库内推荐 |
| 复制安装 | 复制成项目自有副本，可修改、可提交；需要固定版本或在项目内改技能时选 |
| 跳过 | 不加载，按通用能力继续；本次会话不再问同一场景 |

在项目仓库内默认推荐「链接安装」；在桌面等非项目目录开的一次性会话，默认推荐「临时加载」，避免往 `$HOME/Desktop` 写 `.agents/`。

## 三种加载

### 临时加载

读取源仓库中该场景每个技能的 `SKILL.md`，按其步骤执行。只读与当前任务直接相关的技能，不要整组读完。

```bash
cat "$REPO_ROOT/system-skills/fedora-ibus-rime-ice/SKILL.md"
```

### 链接安装

```bash
"$REPO_ROOT/global-skills/skills-init/link-skills.sh" --scenario system
```

### 复制安装

```bash
"$REPO_ROOT/global-skills/skills-init/link-skills.sh" --scenario system --copy
```

- 复制只在目标不存在时进行；已有同名目录会跳过并报告，不覆盖
- 复制后仓库更新不会同步到项目；需要更新时先备份项目内改动，再删目录重新复制
- 判断不了该复制还是链接时选链接；复制只用于需要固定或修改技能的场景

## 安装后

- 链接/复制安装完成后，按 `setup-skills/project-init` 第 8 节的编排接续执行对应 init 技能（`setup-skills/dev-init` / `system-init` / `opencode-init`），不要只装链接就结束
- 临时加载不需要 init 技能，直接按技能步骤做
- 只报告本次实际发生的事：场景、加载了哪些技能、用了哪种方式、哪些跳过
