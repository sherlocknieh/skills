# 我的 skills 与 AGENTS.md 备份


## 1. 安装全局提示词: [AGENTS.md](./AGENTS.md)

各种主流 Agent 默认加载的全局提示词路径不统一:

| Agent | 路径 |
| --- | --- |
| Pi | `~/.pi/agent/AGENTS.md` |
| Copilot | `~/.copilot/copilot-instructions.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |
| DeepSeek Harness | `~/.dsh/AGENTS.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` |
| ... |... |

我打算让所有 Agent 都加载同一份全局提示词;
以本仓库下的 `AGENTS.md` 为唯一源文件，按需链接到各 Agent 的默认路径下：

> [!NOTE] 手动安装
> - 以 OpenCode 为例：
>   ```bash
>   ln -s <仓库所在目录>/skills/AGENTS.md ~/.config/opencode/AGENTS.md
>   ```

> [!TIP] 自动安装
> - 用任意 Agent 打开本仓库，让它读取并执行 `setup-skills/agents-init` 技能，可自动检测并完成链接安装。
> - 也可以直接跑脚本：
>   ```bash
>   setup-skills/agents-init/install-agents.sh --list
>   ```

> [!WARNING] 移动仓库位置
> - 创建符号链接后，移动或重命名仓库导致路径变化时，符号链接会失效。变化后需重新安装一次。


## 2. 安装全局技能: [global-skills](./global-skills/)

全局技能的 name 和 description 会暴露给所有 Agent、所有项目和所有会话；

故只留了一个入口：`project-init` 做全局技能。Agent 会话默认工作在项目目录里，用这名字最贴近触发场景；它负责项目初始化、全局技能安装、全局提示词安装，并按会话任务提议加载对口技能。

初始化流程频率都低——要么一次性，要么每项目一次——所以入口只常驻一份简短路由：详细编排放 `project-init/references/`，其余初始化技能（`agents-init`、`dev-init`、`frontend-init`、`system-init`、`opencode-init`）下沉到 [`setup-skills`](./setup-skills/)，都由 `project-init` 按需临时读取。

> [!NOTE] 手动安装
> - 各大主流 Agent 都支持 `~/.agents/skills` 技能目录。
> - 只需把 `global-skills` 目录链接过去即可：
>    ```bash
>    ln -sfn <仓库所在目录>/skills/global-skills/ ~/.agents/skills/
>    ```
> - 安装后得到 `~/.agents/skills/global-skills/` 符号链接。


> [!TIP] 自动安装
> - 用任意 Agent 打开本仓库，让它读取并执行 `project-init` 技能进行自动安装。
> - 装好后在新会话里说「你好」或「测试」，`project-init` 会自检当前 Agent 的全局提示词；没装好才弹窗，装好就只回一句已就绪。


## 三、项目技能 & 项目提示词

- 项目技能 `<project>/.agents/skills/`
- 项目提示词 `<project>/AGENTS.md`
- 初始化技能 [`setup-skills`](./setup-skills/)，不常驻；换机器、装新 Agent、项目首次接入时由 `project-init` 按需读取

> [!TIP] 安装步骤
> 安装全局技能后:
> - 在任意项目目录下说「初始化项目」或「提交」，`project-init` 会按 `references/project-setup.md` 完成项目级技能与提示词的安装。
> - 在非开发目录下无需手动初始化，打开会话直接开始工作, `project-init` 技能会智能识别你的工作类型, 帮你加载相关技能。

> [!NOTE] Copilot 特例
> - `project-init` 后为什么会多一个 `<project>/.github/copilot-instructions.md` 文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `project-init` 会在初始化时自动创建这个符号链接, 用来保证提示词被注入到会话顶部。


## 四、目录约定

Agent 在哪个目录启动，决定它能做什么。`project-init` 先判定目录角色，再决定链接安装、临时加载，还是只做全局操作：

| 启动目录 | 典型工作 | 处理 |
| --- | --- | --- |
| 本仓库 | 维护技能、更新文档、提交 | 只改仓库文件，不做项目初始化 |
| 项目仓库根 | 开发、学习、创作 | 链接安装对应场景技能，建项目 `AGENTS.md` |
| 项目子目录 | 同上 | 先上溯 git 根，文件写到根目录 |
| 桌面、家目录、下载 | 排障、一次性任务 | 临时加载，不写 `.agents/` |
| `~/.config/*` | 改 Agent 或应用配置 | 全局安装/配置技能，先备份 |
| `~/.agents/skills` | 安装/修复全局技能 | 只跑 `--scenario global`，保留一条目录链接 |
| `/etc`、`/usr`、`/opt` | 系统配置 | 系统技能 + `sudo -A`，最小改动 |

`link-skills.sh` 默认拒绝把项目技能写进特殊目录；确需在用户目录（家目录、XDG 用户目录）初始化时加 `--force`。系统目录与技能源仓库内部始终拒绝。判定细节见 [`global-skills/project-init/references/path-safety.md`](./global-skills/project-init/references/path-safety.md)。
