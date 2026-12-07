# 我的 skills 与 AGENTS.md 备份


### 1. 安装全局技能 & 全局提示词

- 把本仓库克隆到本地, 安置到一个固定的目录下, 例如 `~/Projects/skills`;
- 用任意 Agent 中打开本仓库, 让它使用 `project-init` 技能进行安装。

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

 `project-init` 技能会检查电脑上安装了哪些 Agent, 并把本仓库下的 `GLOBAL.md` 链接到各 Agent 的默认路径下;


装好后在任意项目目录下打开新会话发「你好」或「测试」即可触发全局技能, 它会汇报目前的情况, 并提示你是否需要安装项目技能和项目提示词。

> [!WARNING]
> 移动仓库位置
> - 本项目的安装基于链接，需要保持仓库路径稳定不变，建议克隆到惯用的固定目录下, 安装后避免移动或重命名。
> - 如果发生了移动或重命名，只需打开本仓库再走一次安装流程，它会自动修复失效的链接。


### 2. 安装项目技能 & 项目提示词

本仓库只全局安装 3 个技能，其余技能可在具体项目下按需安装/临时加载; 项目提示词由具体的项目技能自动生成;

> [!TIP]
> 安装好全局技能后:
> - 在任意项目目录下说「你好」或「测试」, 会触发相应技能，根据项目场景交互式地完成项目技能的安装/临时加载。

安装完成后, 项目目录下会出现两个文件/目录:

- 项目技能路径: `<project>/.agents/skills/`
- 项目提示词路径: `<project>/AGENTS.md`

> [!NOTE]
> Copilot 特例
> 安装后为什么会多一个 `<project>/.github/copilot-instructions.md` 链接文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；
> - Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `project-init` 会在初始化时自动创建这个链接, 用来保证提示词被注入到会话顶部。
> - 该链接只在本机生效，会写入项目 `.gitignore`，不要提交；丢失时仅 VS Code Copilot 会话会自检恢复。
> - 如果你不使用 Copilot, 可以自行删除此文件, 不影响其他 Agent 使用。
