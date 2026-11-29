# 全局提示词安装与修链

适用：换机器、装新 Agent、仓库搬家、链接失效，或用户点名 `agents-init` / 要安装、修复、卸载全局 `GLOBAL-AGENTS.md`。

仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析，脚本位置固定：

```bash
INSTALL_SH="$REPO_ROOT/global-skills/auto-init/scripts/install-agents.sh"
test -f "$INSTALL_SH"
```

## 检测

```bash
"$INSTALL_SH" --list      # 已装 / 其它常见 Agent + 链接状态，* 标出当前会话
"$INSTALL_SH" --detect    # 只识别当前会话用的 Agent
```

内置 7 个：`copilot`、`opencode`、`claude`、`codex`、`gemini`、`pi`、`dsh`。`--list` 分两组：

- **本机已装**：配置目录存在即算已装，报 `已链接` / `指向别处` / `实体文件` / `未建链接`。
- **其它常见 Agent**：只报 `未装` 与配置目录，不报链接状态。
- 识别顺序：`AGENTS_INIT_AGENT` → `AI_AGENT` → 各 Agent 环境变量 → 父进程链；识别不出就说「未识别」。
- `--detect` 退出码：0 命中内置，3 不在内置表或未识别。

是否已装只看配置目录，不看 PATH；路径以脚本输出为准。

## 不在内置表

`--detect` 报「不在内置表」时（如 cursor、aider、windsurf）：

1. 查官方文档，确认全局指令 / global rules / user-level memory 的实际路径；不要猜或照抄别的 Agent。
2. 把路径和出处告诉用户，问是否按该路径安装。
3. 同意后预演并安装；不同意就只汇报。

```bash
"$INSTALL_SH" --target <路径> --dry-run
"$INSTALL_SH" --target <路径>
```

官方文档没写清、只有图形界面开关、或路径与本地实际不符：停下来问用户要路径，不要硬写。

## 询问

用当前 Agent 的提问工具连问两次，选项只取「本机已装」组，默认勾上 `*` 标出的当前 Agent：

1. 选要处理的 Agent（多选）：标注链接状态，默认勾上非 `已链接` 的。字段说明写明「检测不到的 Agent，请直接在填空行填写名称」。
2. 选动作（单选）：`安装 / 修复` 或 `卸载`。

- 本机未装的不进选项；用户点名要装，再加 `--force`。
- 填空行填了名称：按「不在内置表」处理，不要硬塞进 `--agent`。
- 什么都不勾、填空行也没填：回「保持原样」。
- 装一个、卸另一个：分两轮。

## 执行

```bash
"$INSTALL_SH" --agent opencode --agent copilot       # 安装
"$INSTALL_SH" --agent opencode --uninstall           # 卸载
"$INSTALL_SH" --target ~/.config/myagent/RULES.md    # 自定义路径
"$INSTALL_SH" --agent all --dry-run                  # 预演
```

脚本幂等，直接跑，不用先探测：

- 安装：未建链接就建（缺目录会创建）；已链接跳过；指向别处改指过来；实体文件内容相同改成链接，不同则备份为 `<目标>.bak.<日期>` 再改。
- 卸载：只删指向本源的链接；实体文件始终不删；指向别处的链接加 `--force` 才删。
- 本机未装的 Agent 默认跳过；`--force` 只建配置目录和链接，不能替代安装该 Agent；`all` 默认也只处理已装的。
- `--agent` 只认内置名；不在表内的 Agent 用 `--target`。

## 汇报

只讲本次真实发生的事：新建、改指向、替换（附备份路径）、移除、跳过。复核：

```bash
diff -q <仓库>/GLOBAL-AGENTS.md <目标>   # 无输出即通过
```

卸载后确认目标已不存在。给本机未装的 Agent 加了 `--force` 时，补一句「装好该 Agent 后才会读取」。

## Agent 路径差异

- **VS Code Copilot**（`copilot`）：`~/.copilot/copilot-instructions.md`，Copilot CLI 同路径；不要写 `~/.copilot/instructions/*.instructions.md`，那是模块化指令。
- **Pi**：`~/.pi/agent/AGENTS.md`；`AGENTS.override.md` 优先，`PI_CODING_AGENT_DIR` 会改变路径。
- **DeepSeek Harness（dsh）**：`~/.dsh/AGENTS.md`（`DSH_HOME` 默认 `~/.dsh`）；`~/.agents/AGENTS.md` 是技能目录，不要放正文。
- **其他**：走 `--target`。Windsurf `global_rules.md` 上限 6000 字符；Kiro 是目录式（`~/.kiro/steering/*.md` 全部常驻）。

## 边界

- 只改各 Agent 全局指令路径，不写项目 `AGENTS.md`、`.github/copilot-instructions.md` 或 `.agents/skills/`。
- 不猜 Agent 路径；官方文档查不到就问用户。
- 用户未明确要求时不用 `--force`。
