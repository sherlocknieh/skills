# 我的 skills 与 AGENTS.md 备份


### 1. 安装全局技能 & 全局提示词

- 把本仓库克隆到本地, 安置到一个固定的目录下, 例如 `~/Projects/skills`;
- 用任意 Agent 打开本仓库, 让它使用 `global-skills/skills-manager` 技能进行安装。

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

 `skills-manager` 技能会检查电脑上安装了哪些 Agent, 并把本仓库下的 `GLOBAL.md` 链接到各 Agent 的默认路径下;



装好后在任意项目目录下说「安装 / 修复 / 更新」即可触发 `skills-manager` 技能, 它会检查并报告当前状态。

> [!WARNING]
> 移动仓库位置
> - 本项目的安装基于链接，需要保持仓库路径稳定不变，建议克隆到惯用的固定目录下, 安装后避免移动或重命名。
> - 如果发生了移动或重命名，只需打开本仓库再走一次安装流程，它会自动修复失效的链接。


### 常驻技能一览

| 技能 | 职责 | 触发 |
| --- | --- | --- |
| `dev-rules` | 开发规范：项目 `AGENTS.md` 完整模板与合并、开发流程、前端与用户脚本工程 | 写代码、调试、重构、初始化项目规则、提交 |
| `grill-me` | 围绕计划、决策或想法进行追问，帮助压力测试思考 | grill、grill-me、拷问我、压力测试 |
| `skills-manager` | 全局技能目录、全局提示词、项目技能与项目规则骨架的安装、修复、卸载，以及技能更新时的定位 | 安装，卸载，更新，修改技能，定位技能，修复链接，GLOBAL.md，项目技能，copilot-instructions，最小骨架 |
| `teach-me` | 在当前工作区内教一项新技能或概念，学习文档统一存放在 `.teach/` | 说 `/teach-me` 或想系统学习某主题 |
| `writing-rules` | 文档、代码、注释、解释的写作规范 | 写到文档、代码、注释或需要解释时 |
| `system-fix` | 本机系统管理统一入口：通用系统问题分诊与修复，子系统转对应技能 | 系统或工具行为不对、需要查看或调整本机系统设置时 |

`skills-manager` 负责全局技能目录、各 Agent 全局提示词、项目技能（`.agents/skills/`），以及项目 `AGENTS.md` 最小骨架与 Copilot 项目链接的安装、修复、卸载与更新时的技能定位；它位于仓库 `global-skills/skills-manager/`，随 `global-skills/` 常驻安装。

前端工程已并入 `dev-rules`（`references/frontend/`、`assets/template/`），不再单独安装 `frontend-dev`；会话自检、项目技能安装与项目规则文档骨架已从 `dev-rules` 移出，安装类操作专归 `skills-manager`。

### 2. 项目提示词

全局固定安装 `global-skills/` 下的 6 个技能；领域技能（`system-skills/`、`other-skills/`）默认按需临时读取，需要固定或留在项目里时由 `skills-manager` 链到或复制到项目 `.agents/skills/`。

> [!TIP]
> 安装好全局技能后:
> - 在任意项目目录下说「初始化」, `dev-rules` 会为该项目建 `AGENTS.md` 与开发约定；平时写代码、调试与提交时它常驻生效。

初始化后, 项目里会多出:

- 项目提示词路径: `<project>/AGENTS.md`（规则：流程、约定、命令与记忆落点）
- 需要长期使用的领域技能时，由 `skills-manager` 在 `<project>/.agents/skills/` 建链接（或按需复制副本）

> [!NOTE]
> Copilot 特例
> 安装后为什么会多一个 `<project>/.github/copilot-instructions.md` 链接文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；
> - Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `skills-manager` 建项目规则文档时会创建这个链接, 用来保证提示词被注入到会话顶部。
> - 该链接只在本机生效，会写入项目 `.gitignore`，不要提交；丢失时由 VS Code Copilot 会话按 `skills-manager` 的 `project-agents.md` 链接恢复步骤补建。
> - 如果你不使用 Copilot, 可以自行删除此文件, 不影响其他 Agent 使用。
