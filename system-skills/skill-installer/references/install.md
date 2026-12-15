# 链接与全局安装

适用：安装、修复、卸载全局技能与全局提示词，或修复换机器后的链接。仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析。项目技能见 [`project-skills.md`](project-skills.md)，项目 `AGENTS.md` 与 Copilot 项目链接见 [`project-agents.md`](project-agents.md)，都不在本文范围。

## 链接原语

Windows 不需要管理员权限或开发者模式：

```powershell
cmd /c mklink /J "<目标>" "<源>"    # 目录用 Junction
cmd /c mklink /H "<目标>" "<源>"    # 文件用硬链接，要求同一卷
```

POSIX：

```bash
ln -s "<源>" "<目标>"
```

不用 Windows 符号链接：需要 `SeCreateSymbolicLinkPrivilege`，普通用户建不了。

## 判状态

```bash
readlink -- <目标>           # 链接指向；实体文件无输出
[ <目标> -ef <源> ]          # 硬链接是否同源
```

```powershell
(Get-Item -Force <目标>).LinkType   # Junction / SymbolicLink / HardLink
(Get-Item -Force <目标>).Target
fsutil hardlink list <目标>          # 硬链接的全部路径
```

三态：`linked`（同源）、`other`（指向别处或实体）、`missing`（不存在）。

## 幂等

- `missing` → 建链接
- `linked` → 跳过
- `other` + 链接 → 改指，先删旧链接
- `other` + 实体文件且内容相同 → 删掉改链接
- `other` + 实体文件内容不同 → 备份为 `<目标>.bak.<日期>` 再改链接
- `other` + 实体目录 → 不覆盖，问用户如何处理

删链接只删链接本身：`rm <目标>` / `Remove-Item <目标>`，不要 `rm -rf`，不要递归进目标。

## 全局技能

把整个 `global-skills` 目录链接到 `~/.agents/skills/global-skills`：

```bash
ln -sfn "$REPO_ROOT/global-skills" ~/.agents/skills/global-skills
```

```powershell
cmd /c mklink /J "$HOME\.agents\skills\global-skills" "$REPO_ROOT\global-skills"
```

- 只产出这一条目录链接；旧版留下的逐技能散链接先删掉
- 仓库换路径后重建该链接，不要逐个修技能链接
- 链前确认 `~/.agents/skills` 存在；同名实体目录不覆盖，先问用户
- 全局只暴露 `global-skills` 这一层，领域技能装到项目

复核：`readlink ~/.agents/skills/global-skills`（Windows `(Get-Item -Force).Target`）应指向仓库。

## 全局提示词检测

内置 7 个 Agent，配置目录存在即视为已装：

| Agent | 配置目录 | 全局指令 |
| --- | --- | --- |
| `copilot` | `~/.copilot` | `~/.copilot/copilot-instructions.md` |
| `opencode` | `~/.config/opencode` | `~/.config/opencode/AGENTS.md` |
| `claude` | `~/.claude` | `~/.claude/CLAUDE.md` |
| `codex` | `~/.codex` | `~/.codex/AGENTS.md` |
| `gemini` | `~/.gemini` | `~/.gemini/GEMINI.md` |
| `pi` | `~/.pi/agent` | `~/.pi/agent/AGENTS.md` |
| `dsh` | `~/.dsh` | `~/.dsh/AGENTS.md` |

当前会话用哪个 Agent，看 `AI_AGENT` 等环境变量与已存在的配置目录；判断不了就说「未识别」，直接问用户，不猜。

## 询问

用当前 Agent 的提问工具连问两次，选项只取已装 Agent，默认勾上当前会话 Agent：

1. 选要处理的 Agent（多选），标注 `已链接` / `指向别处` / `未建链接`，默认勾上非 `已链接` 的。
2. 选动作（单选）：`安装 / 修复` 或 `卸载`。

- 未装的 Agent 不进选项；用户点名要装，先建配置目录再链。
- 什么都不勾：回「保持原样」。
- 装一个、卸另一个：分两轮。

## 执行

安装或修复：对每个选中的全局指令路径按本文「幂等」建/改链接；目录不存在时先建。已链接跳过，指向别处改指，实体文件内容相同改成链接，不同则备份再改。

卸载：只删指向本仓库 `GLOBAL.md` 的链接；实体文件始终不删；指向别处的链接不自动删。

复核：

```bash
diff -q "$REPO_ROOT/GLOBAL.md" <目标>    # 无输出即通过
```

Windows 用 `Get-FileHash` 比对，或读第一条内容确认。卸载后确认目标已不存在。

## 不在内置表

`cursor`、`aider`、`windsurf` 等不在表内：

1. 查官方文档，确认全局指令的实际路径；不要猜或照抄别的 Agent。
2. 把路径和出处告诉用户，问是否按该路径安装。
3. 同意后建链接；不同意就只汇报。

官方文档没写清、只有图形界面开关、或路径与本地实际不符：停下来问用户要路径。

## Agent 路径差异

- **VS Code Copilot**：`~/.copilot/copilot-instructions.md`，Copilot CLI 同路径；不要写 `~/.copilot/instructions/*.instructions.md`，那是模块化指令。
- **Pi**：`~/.pi/agent/AGENTS.md`；`AGENTS.override.md` 优先，`PI_CODING_AGENT_DIR` 会改变路径。
- **DeepSeek Harness（dsh）**：`~/.dsh/AGENTS.md`；`~/.agents/AGENTS.md` 是技能目录，不要放正文。
- **Windsurf** `global_rules.md` 上限 6000 字符；Kiro 是目录式（`~/.kiro/steering/*.md` 全部常驻）。

## 汇报与边界

只讲本次真实发生的事：新建、改指、替换（附备份路径）、移除、跳过。

- 本文只改各 Agent 全局指令路径与 `~/.agents/skills`；项目技能走 [`project-skills.md`](project-skills.md)，项目 `AGENTS.md` 与 `.github/copilot-instructions.md` 走 [`project-agents.md`](project-agents.md)。
- 不猜 Agent 路径；官方文档查不到就问用户。
- 用户未明确要求时不改用户特殊目录里的实体文件。
- 系统目录一律不写。
- 建链接前确认 `$REPO_ROOT` 有 `GLOBAL.md` 与 `global-skills/`；对不上就问用户仓库位置，不猜。
