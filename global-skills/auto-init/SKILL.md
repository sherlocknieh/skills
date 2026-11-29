---
name: auto-init
description: 常驻自动检测层（自动触发）：开场问候或说「测试」时自检当前 Agent 的全局提示词；出现具体任务时识别工作类型并提议加载对口技能；说「提交」时检查项目是否已初始化；判定当前目录能否写项目文件；要安装/修复/卸载全局提示词时执行。用户点名 project-init 或说「初始化项目」时转交。关键词：init、你好、hi、hello、测试、全局提示词、全局技能、安装全局规则、修链、agents-init、提交、commit、初始化项目。
---

# auto-init

常驻检测层：识别会话需要什么、向用户提议、按选择临时加载或转交；项目初始化交给 [`project-init`](../project-init/SKILL.md)，唯 Copilot 会话缺 `.github/copilot-instructions.md` 时弹窗确认后运行 `project-init/scripts/ensure-copilot-link.sh`，不加载该技能。

## 意图路由

| 场景 | 读哪个 |
| --- | --- |
| 只打招呼、说「测试」、问全局提示词/技能装好没 | [`greeting-check.md`](references/greeting-check.md)（一条 `scripts/selfcheck.sh` 拿全事实） |
| 出现具体任务，判断要不要加载领域技能 | [`skill-loading.md`](references/skill-loading.md) |
| 说「提交」，或确认项目是否已初始化 | [`submit-check.md`](references/submit-check.md) |
| 判断能否写项目文件 | [`path-safety.md`](references/path-safety.md) |
| 安装/修复/卸载全局 `GLOBAL-AGENTS.md`，或某 Agent 读不到全局规则 | [`install-global.md`](references/install-global.md) |

一次只读一个 reference；意图不明确先问。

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

| 角色 | 判定 | 处理 |
| --- | --- | --- |
| 项目仓库 | `git rev-parse --show-toplevel` 成功 | 可提议链接安装；建 `AGENTS.md` 走 `project-init` 技能，补 Copilot 链接运行 `project-init/scripts/ensure-copilot-link.sh` |
| 用户特殊目录 | `$HOME`、`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、XDG 用户目录 | 只临时加载、不写项目文件；全局提示词安装按 [`install-global.md`](references/install-global.md) 执行 |
| 系统目录 | `/etc`、`/usr`、`/opt` 等 | 按系统技能，最小改动 |

## 边界

- 每类场景每会话最多问一次，选过「跳过」就不再问；用户明确选择前不写文件。
- Copilot 会话（`AI_AGENT` 含 `copilot` 与 `vscode`）检测到 `.github/copilot-instructions.md` 缺失或指向错误时，按 1.2 弹窗确认后运行 `project-init/scripts/ensure-copilot-link.sh`，不加载 `project-init` 技能；其他 Agent 只提示。
- 项目侧只检测与转交：链接/复制只写 `.agents/skills/`，不建项目 `AGENTS.md`、不跑项目 init 技能；Copilot 链接缺失时按上一条运行 `ensure-copilot-link.sh`。临时加载只读 `SKILL.md`，不复制、不建链接。
- 全局提示词安装是唯一例外：由本技能按 [`install-global.md`](references/install-global.md) 执行，只写各 Agent 的全局指令路径，用户确认前不写文件。
- 只报告本次真实发生的事，不预告未执行的动作。
