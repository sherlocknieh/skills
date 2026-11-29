# setup-skills

一次性初始化技能。只在环境变化或项目接入时用一次，不常驻，也不链入 `~/.agents/skills/global-skills`，所以它们的 name 和 description 不会出现在日常会话里。

入口分两层：常驻的 [`global-skills/auto-init`](../global-skills/auto-init/) 负责自动检测与提议；常驻但平时只在用户手动触发时执行的 [`global-skills/project-init`](../global-skills/project-init/) 负责真正的初始化（Copilot 缺项目指令链接时由 `auto-init` 自动转入补建）。

- 用户说「你好」「测试」：`auto-init` 先自检当前 Agent 的全局提示词，没装好才转到这里。
- 用户说「提交」：`auto-init` 先判断项目是否已初始化，未初始化且用户确认后才转 `project-init`；Copilot 会话缺项目指令链接时直接自动补建。
- 用户说「初始化项目」或点名 `project-init`：由 `project-init` 判断后临时读取下面对应的 `SKILL.md`。
- 用户明确要「安装全局 GLOBAL-AGENTS.md」「修链」：`project-init` 或 `auto-init` 的问候自检把入口指到 `agents-init`。

也可以直接打开本仓库让 Agent 读取对应文件，或跑脚本。

这些初始化技能只在项目目录执行；`$HOME`、`~/.config`、`~/.agents/skills`、`/etc`、`/usr` 等特殊目录由 `auto-init` 先按 [`path-safety.md`](../global-skills/auto-init/references/path-safety.md) 拦下，改用临时加载。

| 技能 | 用途 | 何时用 |
| --- | --- | --- |
| `agents-init` | 把仓库根目录的 `GLOBAL-AGENTS.md` 以符号链接装到各 Agent 的全局提示词路径，或卸载 | 换机器、装新 Agent、仓库搬家、修链 |
| `dev-init` | 复制 `AGENTS-example.md` 生成项目 `AGENTS.md` | 项目初始化的 dev 场景 |
| `frontend-init` | 补齐前端工程默认配置 | 项目初始化的 dev 场景，前端项目 |
| `system-init` | 补齐项目 `AGENTS.md` 的「系统环境」章节 | 项目初始化的 system 场景 |
| `opencode-init` | OpenCode 用户设置与 MCP | 项目初始化需要时调用 |

调用链：

```mermaid
flowchart LR
  A[auto-init<br/>常驻自动检测] --> AG[agents-init]
  P[project-init<br/>手动入口] --> AG
  P --> PS[references/project-setup.md]
  PS --> D[dev-init]
  PS --> F[frontend-init]
  PS --> Y[system-init]
  PS --> O[opencode-init]
```

`dev-init` / `frontend-init` / `system-init` / `opencode-init` 是项目初始化的子步骤，通常不单独触发；用户点名时可以单独读取。

每个入口只放路由、共用前置与边界，流程在各自的 `references/`；Copilot 项目指令链接由 [`references/copilot-link.md`](references/copilot-link.md) 共用。

脚本：

```bash
setup-skills/agents-init/install-agents.sh --list      # 各 Agent 的安装与链接状态
setup-skills/agents-init/install-agents.sh --detect    # 只识别当前会话用的 Agent
setup-skills/agents-init/install-agents.sh --agent opencode
```

项目技能安装仍由 `global-skills/project-init/link-skills.sh --scenario <场景>` 完成；初始化技能不装进项目。常驻技能见 [`global-skills/`](../global-skills/)，领域技能见 `dev-skills/`、`system-skills/`、`learning-skills/`、`user-skills/`。
