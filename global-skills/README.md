# global-skills

常驻技能。整个目录链接到 `~/.agents/skills/global-skills`，每个项目会话都会加载它们的 name 和 description。

三个成员，按「自动」「手动」与「通用规范」分工：

| 技能 | 定位 | 负责 |
| --- | --- | --- |
| `auto-init` | 自动检测层，常驻 | 一次只读自检快速摸清项目准备情况（全局/项目提示词与技能、git、`.gitignore`、README）；说「你好/测试」自检，出现任务时提议加载，说「提交」时确认可提交；安装/修复全局提示词 |
| `project-init` | 初始化入口（手动触发；Copilot 链接缺失时由 `auto-init` 确认后运行其 `scripts/ensure-copilot-link.sh`） | 用户点名或明确要求时，执行项目初始化、切换项目类型、重建链接、安装全局常驻技能 |
| `doc-rules` | 通用规范，常驻 | 写项目文档、技能文档时提供统一的写作与同步规则 |

`auto-init` 只检测、提议、临时加载，并执行用户确认后的全局提示词安装；发现需要项目初始化时只弹窗确认，用户同意后才调用 `project-init`。唯一例外：Copilot 会话缺 `.github/copilot-instructions.md` 时，弹窗确认后直接运行 `project-init/scripts/ensure-copilot-link.sh` 补建。`project-init` 不主动探测、不代做按需加载。`doc-rules` 只在写文档时读取正文。

三个技能都只把常用规则放正文，长流程放各自的 `references/`，按任务只读一个；新增 reference 不需要重跑链接。

- `auto-init/references/`：`greeting-check` / `skill-loading` / `submit-check` / `path-safety` / `install-global`
- `auto-init/scripts/`：`install-agents.sh`（全局提示词安装/检测）、`selfcheck.sh`（问候/测试一次性自检）
- `project-init/scripts/`：`ensure-copilot-link.sh`（幂等补建项目 Copilot 指令链接）
- `project-init/references/`：`init-routing` / `project-setup` / `global-install`
- `doc-rules/references/`：`writing-rules` / `skill-authoring` / `agents-authoring`
- 共用脚本：`project-init/link-skills.sh`

在仓库根目录运行：

```bash
global-skills/project-init/link-skills.sh --scenario global
```

只产出 `~/.agents/skills/global-skills` 这一条目录链接（等价于 `ln -sfn <仓库>/global-skills ~/.agents/skills/global-skills`），三个技能一起暴露。仓库换路径后重跑这条命令即可恢复，不需要逐个修技能链接。`link-skills.sh` 会拒绝写入 `$HOME`、XDG 配置目录与系统目录；`--force` 只对用户特殊目录生效，系统目录始终拒绝。

链入后新开一个 Agent 会话：

- 只说「你好」「测试」：`auto-init` 自检当前 Agent 的全局提示词，已装好就回一句已就绪，没装好才弹窗。
- 出现明确任务（如「修一下输入法」「这个 bug 帮忙看下」）：`auto-init` 识别工作类型，提议临时加载、链接安装或复制安装对应场景的技能。
- 说「提交」：`auto-init` 检查项目是否已初始化，未初始化才弹窗；Copilot 会话缺项目指令链接时弹窗确认后调用 `project-init` 补建。
- 说「初始化项目」或点名 `project-init`：`project-init` 读取 `references/project-setup.md` 执行完整初始化。

## 准入判据

三条判据同时满足才放这里：

1. **触发条件与项目类型无关**——写代码、修系统、学东西、做内容都可能用到；
2. **缺失会让行为明显变差**——不是「有时更方便」，而是没有它就会漏步骤或走错路；
3. **常驻成本可接受**——description 精简，全部加起来控制在 3KB 以内。

初始化类技能虽然也跨项目，但频率低（一次性或每项目一次），放 `setup-skills/` 或入口的 `references/`（如 `auto-init` 的全局提示词安装），按需读取；领域专用技能（`dev-skills/`、`system-skills/`、`learning-skills/`、`user-skills/`）一律按项目安装。

## 当前成员

| 技能 | 为什么常驻 |
| --- | --- |
| `auto-init` | 自动检测入口：项目准备情况快检、工作类型识别、按需加载提议、提交前检查、目录判定、全局提示词安装 |
| `project-init` | 初始化入口：手动触发；Copilot 缺项目指令链接时由 `auto-init` 确认后调用 |
| `doc-rules` | 通用规范：项目文档与技能文档的写作与同步 |

三个技能的 description 要各自覆盖自己的触发场景、互不重叠，保持精简；其余技能不得再加入本目录。

## 拆分记录

其余技能按域下沉，场景清单仍会按需暴露它们：

| 技能 | 去处 | 为什么不再常驻 |
| --- | --- | --- |
| `dev-init` | `setup-skills/` | 项目初始化的 dev 子步骤 |
| `frontend-init` | `setup-skills/` | 项目初始化的 dev 子步骤 |
| `system-init` | `setup-skills/` | 项目初始化的 system 子步骤 |
| `opencode-init` | `setup-skills/` | 项目初始化的一次性子步骤 |
| `handoff` | `dev-skills/` | 项目收尾才用，不是每会话都发生 |
| `wizard` | `dev-skills/` | 一次性配置、迁移与凭据设置 |
| `diagnosing-bugs` | `dev-skills/` | 只在报错、变慢时启动，行为侵入性强 |
| `comment-rules` | `dev-skills/` | 只在写代码注释时用，按项目安装即可 |
| `research` | `learning-skills/` | 以调研、学习为目的 |
| `wait-what` | `learning-skills/` | 重新解释与理解纠偏 |

`research`、`wait-what`、`wizard` 等仍被 dev/system/create 场景按需引用，只是不再常驻。

## 增删流程

1. 用 `git mv` 把技能目录移入或移出本目录（保留历史）；
2. 在 `SKILL.md` 的 `metadata.types` 写 `[global]`，`link-skills.sh --list` 会据此列出成员；
3. 检查其他场景是否还引用旧路径（`--scenario <场景> --dry-run` 会报告缺失的 `SKILL.md`）；
4. 本机重跑 `project-init/link-skills.sh --scenario global` 重建 `~/.agents/skills/global-skills`；仓库换路径后同样只需重跑这一条。
