---
name: auto-init
description: 常驻自动检测：会话首条非提问消息先自检项目准备情况（全局/项目提示词与技能、git、`.gitignore`、README），首条为任务时只报简要结论；有任务时提议加载技能，说「提交」时确认可提交，安装/修复全局提示词，点名 project-init 时转交。关键词：你好、测试、提交、全局提示词、修链、初始化项目。
metadata:
  types: [global]
---

# auto-init

## 意图路由

- 会话首条消息不是纯提问或闲聊 → 先跑 `scripts/selfcheck.sh`（不弹窗），一次只读自检看清全局/项目提示词与技能、git、`.gitignore`、README：
  - 问候、说「测试」、问项目准备得怎么样：按完整输出速报，有（链接不对、未装该 Agent、项目未初始化）再读 [`greeting-check.md`](references/greeting-check.md)。
  - 命令或任务：加 `--brief`，只取四到五行结论，再判断要不要加载领域技能。
- 纯提问、闲聊、本会话已自检过 → 不跑自检。
- 出现具体任务，判断要不要加载领域技能 → [`skill-loading.md`](references/skill-loading.md)。
- 说「提交」，或确认项目是否已初始化 → [`submit-check.md`](references/submit-check.md)。
- 判断能否写项目文件 → [`path-safety.md`](references/path-safety.md)。
- 安装/修复/卸载全局 `GLOBAL-AGENTS.md`，或某 Agent 读不到全局规则 → [`install-global.md`](references/install-global.md)。

意图不明确先问；一次只读一个 reference。完整自检的速报按 [`greeting-check.md`](references/greeting-check.md) 的模板：一行一项、正常项只给结论、异常项带下一步；`--brief` 直接转述四到五行结论，不展开。

## 定位源仓库

`~/.agents/skills/global-skills` 通常是指向本仓库的符号链接：

```bash
AUTO_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/auto-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/auto-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$AUTO_INIT")")
test -f "$REPO_ROOT/global-skills/project-init/link-skills.sh" && echo "$REPO_ROOT"
```

路径对不上就问用户，不猜。

## 目录角色

先判启动目录（子目录上溯到 git 根），细节与写入边界以 [`path-safety.md`](references/path-safety.md) 为准：

- 项目仓库（`git rev-parse --show-toplevel` 成功）→ 可提议链接安装；建 `AGENTS.md` 走 `project-init` 技能。
- 用户特殊目录（`$HOME`、`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、XDG 用户目录）→ 只临时加载、不写项目文件；全局提示词安装按 [`install-global.md`](references/install-global.md) 执行。
- 系统目录（`/etc`、`/usr`、`/opt` 等）→ 按系统技能，最小改动。

## 边界

- 每类场景每会话最多问一次，选过「跳过」就不再问；用户明确选择前不写文件。
- 自检与速报不弹窗；每会话最多一次，上下文里已有自检结果就跳过。
- 仅 Copilot 会话（`AI_AGENT` 含 `copilot` 与 `vscode`）遇到 `.github/copilot-instructions.md` 缺失或指向错误时，按 1.2 弹窗确认后按 [`greeting-check.md`](references/greeting-check.md) 第 3 节补建并验证，不加载 `project-init` 技能；其他 Agent 只提示。
- 项目侧只检测与转交：链接/复制只写 `.agents/skills/`，不建项目 `AGENTS.md`、不跑项目 init 技能；临时加载只读 `SKILL.md`，不复制、不建链接。
- 全局提示词安装是唯一例外：按 [`install-global.md`](references/install-global.md) 执行，只写各 Agent 的全局指令路径，用户确认前不写文件。
- 只报告本次真实发生的事，不预告未执行的动作。
