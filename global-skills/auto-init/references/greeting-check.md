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

`已链接`、`已就位` 等正常项不必处理，按下方速报格式汇报。

## 项目段

- `未提交改动：N` 报 N，最多点 3 个文件名；说「提交」后再走 [`submit-check.md`](submit-check.md)。
- `rules-ok：否` 或 `skills-ok：否` → 只提示「项目尚未初始化，需要时走 `project-init`」。
- `gitignore-ok：否` → 弹窗确认后把 `.agents/skills/` 追加到 `.gitignore`；`gitignore-ok：是` 静默通过。
- `AGENTS.md：缺失`、`.agents/skills：未建` 并入上一句提示，不在这里建文件。
- `.gitignore：缺失`、`README.md：缺失` 只报告；README 前 5 行原样转述关键信息，不展开全文。
- `copilot-ok` 只认指向 `../AGENTS.md` 的符号链接。`copilot-ok：否` 且 Agent 为 `vscode copilot` 时，弹窗确认后补建并验证，成功补一句「已补建 Copilot 指令链接」；其他 Agent 只提示。补建不加载 `project-init` 技能：

```bash
~/.agents/skills/global-skills/project-init/scripts/ensure-copilot-link.sh \
  && readlink .github/copilot-instructions.md \
  && git --no-pager status --short -- .github/copilot-instructions.md
```

## 速报格式

首行 `自检 <路径>`；其后按 `全局提示词`、`全局技能`、`项目提示词`、`项目技能` 各一行 `<状态> <项> <结论>`；最后 `项目情况` 一行，下挂 `git`、`.gitignore`、`README` 三个缩进两格的子条。

- 状态：`✅` 正常、`⚠️` 待处理（后接「→ 下一步」）；正常项只给结论，不贴脚本原文。
- 未提交只在 git 子条报数并点前 3 个文件；README 报行数与首行；`.gitignore` 报行数并说明是否忽略 `.agents/skills`；项目技能未建用 `⚠️` 并提示「说『初始化项目』走 `project-init`」，其余缺失同样用 `⚠️`。
- 非项目仓库只报前两行加目录角色。

```text
自检 /repo
✅ 全局提示词 opencode 内置，AGENTS.md 已链接
✅ 全局技能 已就位
✅ 项目提示词 AGENTS.md 18 行，rules/copilot 正常
⚠️ 项目技能 未建 → 说「初始化项目」走 project-init
✅ 项目情况
  ✅ git main，未提交 2
  ✅ .gitignore 5 行，已忽略 .agents/skills
  ✅ README 94 行，首行「# 我的 skills 与 GLOBAL-AGENTS.md 备份」
```
