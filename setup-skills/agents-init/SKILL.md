---
name: agents-init
description: 一次性把仓库根 GLOBAL-AGENTS.md 以符号链接安装到各 Agent 的全局提示词路径，或卸载、修链。只在换机器、装新 Agent、仓库搬家或链接失效时使用。关键词：agents-init、全局 GLOBAL-AGENTS.md、全局提示词、安装全局规则、修链。
---

# agents-init

非常驻；只改各 Agent 的全局提示词路径，不写项目级文件、不安装项目技能。

## 意图路由

| 情况 | 读哪个 |
| --- | --- |
| 检测安装状态、安装/修复/卸载、自定义路径、路径差异 | [`install.md`](references/install.md) |

直接跑脚本也可以，不必读正文：

```bash
setup-skills/agents-init/install-agents.sh --list
setup-skills/agents-init/install-agents.sh --detect
```

## 共用前置

`$AGENT_INIT` 取本 `SKILL.md` 所在目录；在别处执行时换成绝对路径：

```bash
AGENT_INIT=${AGENT_INIT:?先设为 setup-skills/agents-init 目录}
test -f "$AGENT_INIT/install-agents.sh"
```

## 边界

- 只处理全局提示词路径；项目 `AGENTS.md` 与 `.github/copilot-instructions.md` 不在这里建。
- 不猜 Agent 路径；官方文档查不到就问用户。
- 用户未明确要求时不用 `--force`。
