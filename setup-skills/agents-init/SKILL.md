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
./install-agents.sh --list      # 本机已装 / 其它常见 Agent + 链接状态，* 标出当前会话用的那个
./install-agents.sh --detect    # 只识别当前会话用的 Agent
```

下文 `$AGENT_INIT` 指本技能目录（`SKILL.md` 所在目录）；在别处执行就换成绝对路径。

内置 7 个：vscode copilot（键名 `copilot`，CLI 同路径，列表置顶）、opencode、claude、codex、gemini、pi、dsh。`--list` 分两组：

- **本机已装 N 个 Agent（配置目录存在视为已装）**：报链接状态 `已链接` / `指向别处` / `实体文件` / `未建链接`。
- **其它常见 Agent**：本机没有配置目录，只报 `未装` 和配置目录，不报链接状态——不代表「装了但没链接」。
- 内置表只覆盖这几个 Agent；用户用的不在这里时，按第 2 节 `--target` 处理，别猜路径。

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

用当前 Agent 的提问工具连问两次，选项只取「本机已装」组，默认勾上 `*` 标出的当前 Agent：

1. 选要处理的 Agent（多选）：标注链接状态，默认勾上非 `已链接` 的。字段说明里必须写明「检测不到的 Agent，请直接在填空行填写名称」——选项只覆盖本机已装的内置 Agent，用户实际用的可能不在表里，不提示就没法装。
2. 选动作（单选）：`安装 / 修复` 或 `卸载`。

- 本机未装的不进选项；用户点名要装，再加 `--force` 执行。
- 用户在填空行填了名称：按第 2 节处理（查官方文档确认路径，预演后 `--target`），不要硬塞进 `--agent`。
- 什么都不勾、填空行也没填就回「保持原样」，不动手。
- 装一个、卸另一个：分两轮。

## 4. 执行

```bash
"$AGENT_INIT/install-agents.sh" --agent opencode --agent copilot       # 安装
"$AGENT_INIT/install-agents.sh" --agent opencode --uninstall           # 卸载
"$AGENT_INIT/install-agents.sh" --target ~/.config/myagent/RULES.md    # 自定义路径
"$AGENT_INIT/install-agents.sh" --agent all --dry-run                  # 预演
```

脚本幂等，直接跑，不用先探测：

- 安装：未建链接就建（缺目录会创建）；已链接跳过；指向别处改指过来；实体文件内容相同改成链接，不同则备份为 `<目标>.bak.<日期>` 再改。
- 卸载：只删指向本源的链接；实体文件始终不删；指向别处的链接加 `--force` 才删。
- 本机未装的 Agent 默认跳过；`--force` 只建配置目录和链接，不能替代安装该 Agent；`all` 默认也只处理已装的。
- `--agent` 只认内置名；不在表内的 Agent 用 `--target`，别硬塞进 `--agent`。

## 5. 汇报

只讲本次真实发生的事：新建、改指向、替换（附备份路径）、移除、跳过。复核用 `diff -q <仓库>/AGENTS.md <目标>`，无输出即通过；卸载后确认目标已不存在。给本机未装的 Agent 加了 `--force` 时，补一句「装好该 Agent 后才会读取」。

## Agent 差异

- **VS Code Copilot**（键名 `copilot`）：用 `~/.copilot/copilot-instructions.md`，Copilot CLI 同路径；不要写 `~/.copilot/instructions/*.instructions.md`，那是模块化指令，会重复注入。
- **Pi**：用 `~/.pi/agent/AGENTS.md`；同目录的 `AGENTS.override.md` 优先，改过 `PI_CODING_AGENT_DIR` 时路径随该变量变，别硬套默认值。
- **DeepSeek Harness（dsh）**：用 `~/.dsh/AGENTS.md`（`DSH_HOME` 默认 `~/.dsh`）；它还会读 `~/.agents/AGENTS.md`，那里是技能目录，不要放正文。
- **其他 Agent**：不在内置表，走 `--target`；注意个例——Windsurf 的 `global_rules.md` 上限 6000 字符，超长被截断；Kiro 是目录式（`~/.kiro/steering/` 下 `*.md` 全部常驻）。
- 只管全局路径：项目级 `<project>/.github/copilot-instructions.md` 由手动触发的 `project-init` 的项目初始化流程建，`dev-init` / `system-init` 兜底，不要代建。
