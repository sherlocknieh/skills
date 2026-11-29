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

故只留了一个入口：`skills-init` 做全局技能。它负责安装全局技能、路由项目初始化、安装全局提示词，并按会话任务提议加载对口技能。

所有初始化技能（`agents-init`、`project-init`、`dev-init`、`frontend-init`、`system-init`、`opencode-init`）频率都低——要么一次性，要么每项目一次——统一下沉到 [`setup-skills`](./setup-skills/)，由 `skills-init` 按需临时读取。

> [!NOTE] 手动安装
> - 各大主流 Agent 都支持 `~/.agents/skills` 技能目录。
> - 只需把 `global-skills` 目录链接过去即可：
>    ```bash
>    ln -sfn <仓库所在目录>/skills/global-skills/ ~/.agents/skills/
>    ```
> - 安装后得到 `~/.agents/skills/global-skills/` 符号链接。


> [!TIP] 自动安装
> - 用任意 Agent 打开本仓库，让它读取并执行 `skills-init` 技能进行自动安装。
> - 装好后在新会话里说「你好」或「测试」，`skills-init` 会自检当前 Agent 的全局提示词；没装好才弹窗，装好就只回一句已就绪。


## 三、项目技能 & 项目提示词

- 项目技能 `<project>/.agents/skills/`
- 项目提示词 `<project>/AGENTS.md`
- 初始化技能 [`setup-skills`](./setup-skills/)，不常驻；换机器、装新 Agent、项目首次接入时由 `skills-init` 按需读取

> [!TIP] 安装步骤
> 安装全局技能后:
> - 在任意项目目录下说「初始化项目」或「提交」，`skills-init` 会转到 `setup-skills/project-init` 完成项目级技能与提示词的安装。
> - 在非开发目录下无需手动初始化，打开会话直接开始工作, `skills-init` 技能会智能识别你的工作类型, 帮你加载相关技能。

> [!NOTE] Copilot 特例
> - `project-init` 后为什么会多一个 `<project>/.github/copilot-instructions.md` 文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `project-init`（经 `skills-init` 调用）会在初始化时自动创建这个符号链接, 用来保证提示词被注入到会话顶部。
