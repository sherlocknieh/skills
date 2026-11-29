# 我的 skills 与 AGENTS.md 备份


## 1. 安装全局技能

全局技能是要暴露给所有 Agent 和所有项目的技能，本仓库把它精简到了两个:

- `auto-init`：识别特定关键词, 弹窗提醒用户完成技能和提示词的安装;
- `project-init`：根据场景按需安装技能和提示词, 提供一个意义明确的名称供用户手动触发。

> [!NOTE] 手动安装
> - 各大主流 Agent 都支持 `~/.agents/skills` 技能目录。
> - 只需把 `global-skills` 目录链接过去即可：
>    ```bash
>    ln -sfn <仓库所在目录>/skills/global-skills/ ~/.agents/skills/
>    ```
> - 安装后得到 `~/.agents/skills/global-skills/` 符号链接。


> [!TIP] 自动安装
> - 用任意 Agent 打开本仓库，让它找到并执行 `project-init` 技能进行自动安装。
> - 装好后在新会话里说「你好」或「测试」，会触发 `auto-init` 技能, 完成自检并报告安装情况。

> [!WARNING] 移动仓库位置
> - 本项目的安装基于符号链接，需要保持仓库路径稳定不变，建议克隆到惯用的固定目录下, 安装后避免移动或重命名。
> - 如果发生了移动或重命名，只需打开本仓库再走一次安装流程，它会自动修复失效的符号链接。

## 2. 安装全局提示词

各种主流 Agent 默认加载的全局提示词路径不一:
我希望所有 Agent 读取同一份全局提示词, 于是以本仓库下的 `AGENTS.md` 为唯一源文件，按需链接到各 Agent 的默认路径下;

| Agent | 路径 |
| --- | --- |
| VS Code Copilot | `~/.copilot/copilot-instructions.md` |
| Pi | `~/.pi/agent/AGENTS.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |
| DeepSeek Harness | `~/.dsh/AGENTS.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` |
| ... |... |

> [!TIP] 自动安装
> - 如果已完成全局技能的安装, 在新会话里说「你好」触发自检时就会弹出全局提示词的安装提示;
> - 如果未完成全局技能的安装, 用任意 Agent 打开本仓库，让它执行 `agents-init` 技能，可自动检测安装情况并完成安装。

> [!NOTE] 手动安装
> - 手动创建符号链接 (以 OpenCode 为例)：
>   ```bash
>   ln -s <仓库所在目录>/skills/AGENTS.md ~/.config/opencode/AGENTS.md
>   ```
> - 也可以直接跑脚本 (常见 Agent 批量安装)：
>   ```bash
>   setup-skills/agents-init/install-agents.sh --list
>   ```


## 3. 项目技能 & 项目提示词

- 项目技能 `<project>/.agents/skills/`
- 项目提示词 `<project>/AGENTS.md`
- 初始化技能 [`setup-skills`](./setup-skills/)，不常驻；换机器、装新 Agent、项目首次接入时由手动触发的 `project-init` 按需读取

> [!TIP] 安装步骤
> 安装全局技能后:
> - 在任意项目目录下明确说「初始化项目」，`project-init` 会按 `references/project-setup.md` 完成项目级技能与提示词的安装。
> - 在非开发目录下无需手动初始化，打开会话直接开始工作，`auto-init` 会智能识别你的工作类型，帮你加载相关技能。
> - 说「提交」时，`auto-init` 先检查项目是否已初始化；未初始化才弹窗问你要不要初始化。

> [!NOTE] Copilot 特例
> - `project-init` 后为什么会多一个 `<project>/.github/copilot-instructions.md` 文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `project-init` 会在初始化时自动创建这个符号链接, 用来保证提示词被注入到会话顶部。
