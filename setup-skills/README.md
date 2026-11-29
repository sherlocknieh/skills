# setup-skills

一次性引导技能。只在环境发生变化时用一次，不常驻、不链入 `~/.agents/skills/global-skills`，所以它们的 name 和 description 不会出现在日常会话里。

| 技能 | 用途 | 何时用 |
| --- | --- | --- |
| `agents-init` | 把仓库根目录的 `AGENTS.md` 以符号链接装到各 Agent 的全局提示词路径，或卸载 | 新机器首次配置、装了新的 Agent、仓库改名或搬家导致链接失效 |

用法：打开本仓库，让 Agent 读取 `agents-init/SKILL.md` 并按步骤执行；或直接跑脚本：

```bash
setup-skills/agents-init/install-agents.sh --list      # 查看各 Agent 的安装与链接状态
setup-skills/agents-init/install-agents.sh --detect    # 只识别当前会话用的 Agent
setup-skills/agents-init/install-agents.sh --agent opencode
```

常驻技能见 [`global-skills/`](../global-skills/)；项目技能按域见 `dev-skills/`、`system-skills/`、`learning-skills/`、`user-skills/`。
