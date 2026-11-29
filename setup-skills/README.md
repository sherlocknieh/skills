# setup-skills

一次性初始化技能。只在环境变化或项目接入时用一次，不常驻，也不链入 `~/.agents/skills/global-skills`，所以它们的 name 和 description 不会出现在日常会话里。

入口是常驻的 [`global-skills/project-init`](../global-skills/project-init/)：用户说「你好」「测试」时它先自检当前 Agent 的全局提示词，没装好才转到这里；说「初始化项目」「安装全局 AGENTS.md」「提交」时同样由它判断后临时读取下面对应的 `SKILL.md`。也可以直接打开本仓库让 Agent 读取对应文件，或跑脚本。

这些初始化技能只在项目目录执行；`$HOME`、`~/.config`、`~/.agents/skills`、`/etc`、`/usr` 等特殊目录由 `project-init` 先按 [`path-safety.md`](../global-skills/project-init/references/path-safety.md) 拦下，改用临时加载。

| 技能 | 用途 | 何时用 |
| --- | --- | --- |
| `agents-init` | 把仓库根目录的 `AGENTS.md` 以符号链接装到各 Agent 的全局提示词路径，或卸载 | 换机器、装新 Agent、仓库搬家、修链 |
| `dev-init` | 复制 `AGENTS-example.md` 生成项目 `AGENTS.md` | 项目初始化的 dev 场景 |
| `frontend-init` | 补齐前端工程默认配置 | 项目初始化的 dev 场景，前端项目 |
| `system-init` | 补齐项目 `AGENTS.md` 的「系统环境」章节 | 项目初始化的 system 场景 |
| `opencode-init` | OpenCode 用户设置与 MCP | 项目初始化需要时调用 |

调用链：

```mermaid
flowchart LR
  S[project-init<br/>常驻入口] --> A[agents-init]
  S --> PS[references/project-setup.md]
  PS --> D[dev-init]
  PS --> F[frontend-init]
  PS --> Y[system-init]
  PS --> O[opencode-init]
```

`dev-init` / `frontend-init` / `system-init` / `opencode-init` 是项目初始化的子步骤，通常不单独触发；用户点名时可以单独读取。

脚本：

```bash
setup-skills/agents-init/install-agents.sh --list      # 各 Agent 的安装与链接状态
setup-skills/agents-init/install-agents.sh --detect    # 只识别当前会话用的 Agent
setup-skills/agents-init/install-agents.sh --agent opencode
```

项目技能安装仍由 `global-skills/project-init/link-skills.sh --scenario <场景>` 完成；初始化技能不装进项目。常驻技能见 [`global-skills/`](../global-skills/)，领域技能见 `dev-skills/`、`system-skills/`、`learning-skills/`、`user-skills/`。
