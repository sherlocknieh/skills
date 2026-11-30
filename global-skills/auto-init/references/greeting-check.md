# 问候与测试时自检

```bash
~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh
```

输出七段：`仓库`、`全局提示词`、`全局技能`、`启动目录`、`项目提示词`、`项目技能`、`项目基本情况`（后三段仅项目仓库）。脚本只读；链接断了改用 `$REPO_ROOT/global-skills/auto-init/scripts/selfcheck.sh`。

## 逐段处理

- 全局提示词「指向别处 / 实体文件 / 未建链接」→ 弹窗「安装/修复」/「跳过」；执行则按 [`install-global.md`](install-global.md)。
- 全局提示词「配置目录…不存在，未装该 Agent」→ 不提议安装，说明一句即可。
- `detect_exit=3` → 不猜路径；问用户是哪个 Agent 或要全局指令路径。
- 全局技能「指向别处 / 未建链接」→ 问是否重建；执行则 `link-skills.sh --scenario global`。
- 启动目录为系统目录 / 用户特殊目录 → 各补一句结论，不提议项目初始化。
- 启动目录为非项目目录 → 说明只做全局检查，不提议项目初始化。
- 启动目录为项目仓库 → 补一句「需要项目级 `AGENTS.md` 时说一声走 `project-init`」。

`已链接`、`已就位` 等正常项不必处理；汇报按 [`SKILL.md`](../SKILL.md) 的速报。

## 项目段

- `未提交改动：N` 报 N，最多点 3 个文件名；说「提交」后再走 [`submit-check.md`](submit-check.md)。
- `rules-ok：否` 或 `skills-ok：否` → 只提示「项目尚未初始化，需要时走 `project-init`」。
- `AGENTS.md：缺失`、`.agents/skills：未建` 并入上一句提示，不在这里建文件。
- `.gitignore：缺失`、`README.md：缺失` 只报告；README 前 5 行原样转述关键信息，不展开全文。
- `copilot-ok` 只认指向 `../AGENTS.md` 的符号链接。`copilot-ok：否` 且 Agent 为 `vscode copilot` 时，弹窗确认后补建并验证，成功补一句「已补建 Copilot 指令链接」；其他 Agent 只提示。补建不加载 `project-init` 技能：

```bash
~/.agents/skills/global-skills/project-init/scripts/ensure-copilot-link.sh \
  && readlink .github/copilot-instructions.md \
  && git --no-pager status --short -- .github/copilot-instructions.md
```
