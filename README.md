# 我的 skills 与 AGENTS.md 备份


### 1. 安装全局技能 & 全局提示词

- 把本仓库克隆到本地, 安置到一个固定的目录下, 例如 `~/Projects/skills`;
- 用任意 Agent 中打开本仓库, 让它使用 `dev-rules` 技能进行安装。

它做了什么?

各大主流 Agent 都支持 `~/.agents/skills` 技能目录。
它只把 `global-skills` 目录链接过去：

> [!NOTE]
> - Linux/macOS:
>    ```bash
>    ln -sfn <仓库所在目录>/skills/global-skills/ ~/.agents/skills/
>    ```
> - Windows:
>    ```powershell
>    New-Item -ItemType Junction -Path "$HOME\.agents\skills\global-skills" -Value "<仓库所在目录>\skills\global-skills"
>    ```

安装后得到 `~/.agents/skills/global-skills/` 链接文件。要卸载, 只需删除此链接文件即可。

各种主流 Agent 默认加载的全局提示词路径不一:

| Agent | 路径 |
| --- | --- |
| VS Code Copilot | `~/.copilot/copilot-instructions.md` |
| Pi | `~/.pi/agent/AGENTS.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |
| DeepSeek Harness | `~/.dsh/AGENTS.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` |
| ... |... |

 `dev-rules` 技能会检查电脑上安装了哪些 Agent, 并把本仓库下的 `GLOBAL.md` 链接到各 Agent 的默认路径下;


装好后在任意项目目录下说「初始化 / 安装 / 修复」, `dev-rules` 会按需安装或修复全局提示词, 并提示是否需要初始化当前项目的技能与提示词。

> [!WARNING]
> 移动仓库位置
> - 本项目的安装基于链接，需要保持仓库路径稳定不变，建议克隆到惯用的固定目录下, 安装后避免移动或重命名。
> - 如果发生了移动或重命名，只需打开本仓库再走一次安装流程，它会自动修复失效的链接。


### 常驻技能一览

| 技能 | 职责 | 触发 |
| --- | --- | --- |
| `dev-rules` | 项目初始化、`AGENTS.md`、技能与全局提示词安装、前端与用户脚本工程 | 写代码、调试、重构、初始化、提交 |
| `writing-rules` | 文档、代码、注释、解释的写作规范 | 写到文档、代码、注释或需要解释时 |
| `system-fix` | 本机系统故障分诊：编码、locale、权限、端口、服务、代理 | 系统或工具行为不对时 |

前端工程已并入 `dev-rules`（`references/frontend/`、`assets/template/`），不再单独安装 `frontend-dev`；会话自检脚本已移除，改为按事件触发。

### 2. 安装项目技能 & 项目提示词

本仓库只全局安装 3 个技能，其余技能可在具体项目下按需安装/临时加载; 项目提示词由具体的项目技能自动生成;

> [!TIP]
> 安装好全局技能后:
> - 在任意项目目录下说「初始化」, `dev-rules` 会按项目场景交互式地完成项目技能的安装/临时加载；平时写代码、调试与提交时它会常驻生效。

安装完成后, 项目目录下会出现两个文件/目录:

- 项目技能路径: `<project>/.agents/skills/`
- 项目提示词路径: `<project>/AGENTS.md`

> [!NOTE]
> Copilot 特例
> 安装后为什么会多一个 `<project>/.github/copilot-instructions.md` 链接文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；
> - Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `dev-rules` 会在初始化时自动创建这个链接, 用来保证提示词被注入到会话顶部。
> - 该链接只在本机生效，会写入项目 `.gitignore`，不要提交；丢失时由 VS Code Copilot 会话按 `dev-rules` 的链接恢复步骤补建。
> - 如果你不使用 Copilot, 可以自行删除此文件, 不影响其他 Agent 使用。
