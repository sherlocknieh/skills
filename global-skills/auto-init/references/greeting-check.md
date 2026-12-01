# 问候与测试时自检

```bash
~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh
```

输出顺序：`仓库`、`启动目录`、`全局提示词`、`全局技能`、`项目提示词`、`项目技能`、`项目基本情况`（后三段仅项目仓库）。脚本只读；链接断了改用 `$PWD/global-skills/auto-init/scripts/selfcheck.sh`。

## 逐段处理

- 启动目录是第二段，先看它再做别的：系统目录 / 用户特殊目录 / 一次性任务目录 / 非项目目录 → 只补一句结论，不提议项目初始化；项目仓库 → 继续看全局与项目段。
- 全局提示词「指向别处 / 实体文件 / 未建链接」→ 弹窗「安装/修复」/「跳过」；执行则按 [`install-global.md`](install-global.md)。
- 全局提示词「配置目录…不存在，未装该 Agent」→ 不提议安装，说明一句即可。
- `detect_exit=3` → 不猜路径；问用户是哪个 Agent 或要全局指令路径。
- 全局技能「指向别处 / 未建链接」→ 问是否重建；执行则 `link-skills.sh --scenario global`。
- 系统目录 / 用户特殊目录 / 一次性任务目录 / 非项目目录 → 各按脚本 `结论` 补一句，不提议项目初始化。
- 项目仓库 → 补一句「需要项目级 `AGENTS.md` 时说一声走 `project-init`」。

`已链接`、`已就位` 等正常项不必处理，按下方速报格式汇报。

## 项目段

- `未提交改动：N` 报 N，最多点 3 个文件名；说「提交」后再走 [`submit-check.md`](submit-check.md)。
- `AGENTS.md：缺失`、`rules-ok：否`、`.agents/skills：未建`、`skills-ok：否` → 计入未初始化，进入下方「补齐」；`未初始化：是` 时至少命中其中一项。
- `gitignore-ok：否` → 弹窗确认后把 `.agents/skills/` 追加到 `.gitignore`；`gitignore-ok：是` 静默通过。
- `.gitignore：缺失`、`README.md：缺失`、`docs：缺失` 只报告，不算未初始化：README 与 `docs/` 是可选项；README 前 5 行原样转述关键信息，`docs` 存在时报文件数。
- `copilot-ok` 只认指向 `../AGENTS.md` 的符号链接。`copilot-ok：否` 且 Agent 为 `vscode copilot` 时，弹窗确认后补建并验证，成功补一句「已补建 Copilot 指令链接」；其他 Agent 只提示。补建不加载 `project-init` 技能：

```bash
~/.agents/skills/global-skills/project-init/scripts/ensure-copilot-link.sh \
  && readlink .github/copilot-instructions.md \
  && git --no-pager status --short -- .github/copilot-instructions.md
```

## 补齐

先看自检 `意图` 与 `建议`，再定初始化深度：

- `长期` 或 `建议：完整初始化` → 缺项时走完整流程；`临时` 或 `建议：临时加载` → 只按 [`skill-loading.md`](skill-loading.md) 读技能，不建项目文件；`询问用户` → 两种做法并列。
- 用户原话明确说「初始化 / 新建项目 / 装项目技能」→ 按完整走 `project-init`（点名视为确认），覆盖自动判定。
- 路径优先于内容：用户特殊目录、系统目录、非项目目录不进入补齐。

完整速报里 `未初始化：是` 且建议完整 → 弹一次窗，标题「检测到项目未初始化，正在触发 auto-init 技能：调用 project-init 补齐」，正文列出缺项，选项「现在补齐（调用 `project-init`）」/「跳过」。

建议临时加载 → 不加载 `project-init`：需要技能时按 [`skill-loading.md`](skill-loading.md) 临时读取；这类仓库不建 `AGENTS.md`、`.agents/skills/`。用户仍要完整初始化时再走 `project-init`。

任务消息的 `--brief` 不弹窗，只带一句「项目类型 X（意图 Y），未初始化（缺 X），需要时我可临时加载技能或调用 `project-init`」，先继续用户任务。

## 速报格式

首行 `自检 <路径>`；第二行 `启动目录 <角色>（<结论>）`；项目仓库再报一行 `项目类型 <类型> → <建议>`；其后按 `全局提示词`、`全局技能`、`项目提示词`、`项目技能` 各一行 `<状态> <项> <结论>`；最后 `项目情况` 一行，下挂 `git`、`.gitignore`、`README`、`docs` 四个缩进两格的子条。

- 状态：`✅` 正常、`⚠️` 待处理（后接「→ 下一步」）；正常项只给结论，不贴脚本原文。
- 未提交只在 git 子条报数并点前 3 个文件；README 报行数与首行；`.gitignore` 报行数并说明是否忽略 `.agents/skills`；项目技能未建用 `⚠️` 并提示「已询问是否调用 `project-init` 补齐」，其余未初始化项同样用 `⚠️`。
- `docs` 只报现状：存在报文件数，缺失写「未建（可选）」，不加 `⚠️`，也不触发补齐；README 同理，缺失只报「未建」。
- 非项目角色（非项目目录、一次性任务目录、用户特殊目录、系统目录）只报 `自检`、`启动目录`、`全局提示词`、`全局技能` 与 `下一步`。

```text
自检 /repo
✅ 启动目录 项目仓库（可做项目初始化）
✅ 项目类型 软件项目（意图：长期）→ 完整初始化
✅ 全局提示词 opencode 内置，AGENTS.md 已链接
✅ 全局技能 已就位
✅ 项目提示词 AGENTS.md 18 行，rules/copilot 正常
⚠️ 项目技能 未建 → 已询问是否调用 project-init 补齐
✅ 项目情况
  ✅ git main，未提交 2
  ✅ .gitignore 5 行，已忽略 .agents/skills
  ✅ README 94 行，首行「# 我的 skills 与 GLOBAL.md 备份」
  ✅ docs 12 个文件
```
