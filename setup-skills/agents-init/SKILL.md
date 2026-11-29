---
name: agents-init
description: 一次性引导（非常驻）：把仓库根目录的唯一 AGENTS.md 以符号链接装到各 Agent 的全局提示词路径，或卸载。只在换机器、装新 Agent、仓库搬家或修链时用一次。关键词：agents-init、全局 AGENTS.md、全局提示词、全局规则、安装全局提示词、修链。
---

## 0. 使用场景

本技能放在 `setup-skills/`，**不常驻**：它的 name 和 description 不会出现在日常会话里。原来自动触发的问候自检（「你好」「测试」）已交给常驻的 `auto-init`，本技能只负责执行安装。需要时按下列任一方式进来：

- `auto-init` 引导：问候自检发现当前 Agent 没装好、或用户要安装/修复/卸载全局提示词时，它会把入口指到这里。
- `project-init` 引导：用户手动要求安装/修复全局提示词时，由它转到这里。
- 用户点名：说「执行 agents-init」「安装全局 AGENTS.md」「修一下全局提示词链接」。
- 直接在仓库里跑脚本，不必加载本技能正文：`setup-skills/agents-init/install-agents.sh`。

典型时机：新机器首次配置、安装了一个新的 Agent、仓库目录改名或搬家导致软链失效。


## 1. 检测

调用本 `SKILL.md` 同一目录下的 `install-agents.sh`：

```bash
./install-agents.sh --list      # 已安装的 Agent 与链接状态，* 标出当前会话用的那个
./install-agents.sh --detect    # 只识别当前会话用的 Agent
```

下文 `$AGENT_INIT` 指本技能目录（`SKILL.md` 所在目录）；在别处执行就换成绝对路径。

内置 5 个：opencode、claude、codex、copilot、gemini。链接状态分 `已链接` / `指向别处` / `实体文件` / `无链接`。

识别当前 Agent 的顺序：`AGENTS_INIT_AGENT` → `AI_AGENT` → 各 Agent 的环境变量 → 父进程链。识别不出会直接说「未识别」，不要自己编一个。`--detect` 退出码：0 命中内置，3 不在内置表或未识别。

Agent 是否已安装只看配置目录是否存在，不看可执行文件在不在 PATH。路径以脚本输出为准，不要凭记忆填。

## 2. 当前 Agent 不在内置表

`--detect` 报「不在内置表」时（如 cursor、aider、windsurf），按顺序做：

1. 查该 Agent 官方文档，确认全局指令 / global rules / user-level memory 文件的实际路径。必须来自官方文档，不要猜、不要照抄别的 Agent 的目录结构。
2. 把查到的路径和出处告诉用户，问是否按该路径安装。
3. 同意后 `--target` 安装；不同意就只汇报结果。

```bash
"$AGENT_INIT/install-agents.sh" --target <路径> --dry-run   # 先预演
"$AGENT_INIT/install-agents.sh" --target <路径>             # 确认后执行
```

官方文档没写清、只有图形界面开关、或查到的路径与本地实际不符：停下来问用户要路径，不要硬写。

## 3. 询问

用当前 Agent 的提问工具连问两次，选项只取「已安装」组，默认勾上 `*` 标出的当前 Agent：

1. 选要处理的 Agent（多选）：标注链接状态，默认勾上非 `已链接` 的。
2. 选动作（单选）：`安装 / 修复` 或 `卸载`。

- 未安装的不进选项；用户点名要装，再加 `--force` 执行。
- 什么都不勾就回「保持原样」，不动手。
- 装一个、卸另一个：分两轮。

## 4. 执行

```bash
"$AGENT_INIT/install-agents.sh" --agent opencode --agent copilot       # 安装
"$AGENT_INIT/install-agents.sh" --agent opencode --uninstall           # 卸载
"$AGENT_INIT/install-agents.sh" --target ~/.config/myagent/RULES.md    # 自定义路径
"$AGENT_INIT/install-agents.sh" --agent all --dry-run                  # 预演
```

脚本幂等，直接跑，不用先探测：

- 安装：无链接就建（缺目录会创建）；已链接跳过；指向别处改指过来；实体文件内容相同改成链接，不同则备份为 `<目标>.bak.<日期>` 再改。
- 卸载：只删指向本源的链接；实体文件始终不删；指向别处的链接加 `--force` 才删。
- 未安装的 Agent 默认跳过，`--force` 才建目录并链接；`all` 默认也只处理已安装的。
- `--agent` 只认内置名；不在表内的 Agent 用 `--target`，别硬塞进 `--agent`。

## 5. 汇报

只讲本次真实发生的事：新建、改指向、替换（附备份路径）、移除、跳过。复核用 `diff -q <仓库>/AGENTS.md <目标>`，无输出即通过；卸载后确认目标已不存在。给未安装的 Agent 加了 `--force` 时，补一句「装好该 Agent 后才会读取」。

## Agent 差异

- **Copilot**：用 `~/.copilot/copilot-instructions.md`；不要写 `~/.copilot/instructions/*.instructions.md`，那是模块化指令，会重复注入。
- **其他 Agent**：不在内置表，走 `--target`；注意个例——Windsurf 的 `global_rules.md` 上限 6000 字符，超长被截断；Kiro 是目录式（`~/.kiro/steering/` 下 `*.md` 全部常驻）；dsh 还会读 `~/.agents/AGENTS.md`（那里是技能目录，不要放正文）；Pi 同目录的 `AGENTS.override.md` 优先。
- 只管全局路径：项目级 `<project>/.github/copilot-instructions.md` 由手动触发的 `project-init` 的项目初始化流程建，`dev-init` / `system-init` 兜底，不要代建。
