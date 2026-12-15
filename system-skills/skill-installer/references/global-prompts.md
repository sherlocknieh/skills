# 全局提示词安装

适用：安装、修复、卸载各 Agent 的全局指令（`GLOBAL.md` 链接）。仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析；链接原语、状态判定与幂等规则见 [`install.md`](install.md)。

## 检测已装 Agent

配置目录存在即视为已装；当前会话用哪个 Agent，看 `AI_AGENT` 等环境变量与已存在的配置目录，判断不了就说「未识别」并直接问用户，不猜。

- `copilot`：`~/.copilot` → `~/.copilot/copilot-instructions.md`
- `opencode`：`~/.config/opencode` → `~/.config/opencode/AGENTS.md`
- `claude`：`~/.claude` → `~/.claude/CLAUDE.md`
- `codex`：`~/.codex` → `~/.codex/AGENTS.md`
- `gemini`：`~/.gemini` → `~/.gemini/GEMINI.md`
- `pi`：`~/.pi/agent` → `~/.pi/agent/AGENTS.md`
- `dsh`：`~/.dsh` → `~/.dsh/AGENTS.md`

## 询问

用当前 Agent 的提问工具连问两次，选项只取已装 Agent，默认勾上当前会话 Agent：

1. 选要处理的 Agent（多选），标注 `已链接` / `指向别处` / `未建链接`，默认勾上非 `已链接` 的。
2. 选动作（单选）：`安装 / 修复` 或 `卸载`。

- 未装的 Agent 不进选项；用户点名要装，先建配置目录再链。
- 什么都不勾：回「保持原样」。
- 装一个、卸另一个：分两轮。

## 执行

- 安装 / 修复 → 对每个选中路径按 [`install.md`](install.md)「幂等」建或改链接；目录不存在先建。
- 卸载 → 只删指向本仓库 `GLOBAL.md` 的链接；实体文件始终不删；指向别处的链接不自动删。
- 复核安装 → `diff -q "$REPO_ROOT/GLOBAL.md" <目标>` 无输出即通过（Windows 用 `Get-FileHash`）。
- 复核卸载 → 确认目标已不存在。

## 不在内置表

`cursor`、`aider`、`windsurf` 等：

1. 查官方文档确认实际路径；不猜、不照抄别的 Agent。
2. 把路径与出处告诉用户，问是否按该路径安装。
3. 同意后建链接；不同意只汇报。

官方文档没写清、只有图形界面开关，或路径与本地实际不符 → 停下来问用户要路径。

## Agent 路径差异

- **VS Code Copilot**：`~/.copilot/copilot-instructions.md`，Copilot CLI 同路径；不要写 `~/.copilot/instructions/*.instructions.md`（模块化指令）。
- **Pi**：`~/.pi/agent/AGENTS.md`；`AGENTS.override.md` 优先，`PI_CODING_AGENT_DIR` 会改变路径。
- **DeepSeek Harness（dsh）**：`~/.dsh/AGENTS.md`；`~/.agents/AGENTS.md` 是技能目录，不要放正文。
- **Windsurf** `global_rules.md` 上限 6000 字符；**Kiro** 目录式（`~/.kiro/steering/*.md` 全常驻）。

## 汇报与边界

只讲本次真实发生的事：新建、改指、替换（附备份路径）、移除、跳过。

- 只改各 Agent 全局指令路径与 `~/.agents/skills`。
- 不猜 Agent 路径；官方文档查不到就问用户。
- 用户未明确要求时不改用户特殊目录里的实体文件；系统目录一律不写。
- 建链接前确认 `$REPO_ROOT` 有 `GLOBAL.md` 与 `global-skills/`；对不上就问用户仓库位置。
