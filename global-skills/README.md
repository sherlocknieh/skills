# global-skills

常驻技能。整个目录链接到 `~/.agents/skills/global-skills`，每个项目会话都会加载它们的 name 和 description。

只有一个成员：`skills-init`。它是全局唯一入口——安装全局技能、初始化项目、安装/修复全局 `AGENTS.md`、按需加载领域技能都由它判断，再临时读取 [`setup-skills/`](../setup-skills/) 里对应的一次性技能。所有初始化技能（`agents-init`、`project-init`、`dev-init`、`frontend-init`、`system-init`、`opencode-init`）都不常驻。

`skills-init` 采用渐进披露：`SKILL.md` 只放意图路由与共用前置，具体流程在 `skills-init/references/`（`greeting-check` / `init-routing` / `skill-loading` / `global-install`），按任务只读一个；新增 reference 不需要重跑链接。

在仓库根目录运行：

```bash
global-skills/skills-init/link-skills.sh --scenario global
```

只产出 `~/.agents/skills/global-skills` 这一条目录链接（等价于 `ln -sfn <仓库>/global-skills ~/.agents/skills/global-skills`）。仓库换路径后重跑这条命令即可恢复，不需要逐个修技能链接。

链入后新开一个 Agent 会话：只说「你好」「测试」时，`skills-init` 会自检当前 Agent 的全局提示词，已装好就回一句已就绪、没装好才弹窗；说「初始化项目」或「提交」时转到 `setup-skills/project-init`；出现明确任务（如「修一下输入法」「这个 bug 帮忙看下」）时，它会识别工作类型，并提议临时加载、链接安装或复制安装对应场景的技能。

## 准入判据

三条判据同时满足才放这里：

1. **触发条件与项目类型无关**——写代码、修系统、学东西、做内容都可能用到；
2. **缺失会让行为明显变差**——不是「有时更方便」，而是没有它就会漏步骤或走错路；
3. **常驻成本可接受**——description 精简，全部加起来控制在 3KB 以内。

初始化类技能虽然也跨项目，但频率低（一次性或每项目一次），放 `setup-skills/`，由入口按需读取；领域专用技能（`dev-skills/`、`system-skills/`、`learning-skills/`、`user-skills/`）一律按项目安装。

## 当前成员

| 技能 | 为什么常驻 |
| --- | --- |
| `skills-init` | 全局唯一入口：全局技能安装、项目初始化路由、全局提示词安装、会话技能按需加载 |

`skills-init` 的 description 要覆盖所有入口关键词，保持精简；其余技能不得再加入本目录。

## 拆分记录

其余技能按域下沉，场景清单仍会按需暴露它们：

| 技能 | 去处 | 为什么不再常驻 |
| --- | --- | --- |
| `agents-init` | `setup-skills/` | 一次性引导：装新 Agent、换机器、仓库搬家或修链才用 |
| `project-init` | `setup-skills/` | 每项目一次，且只在用户要求初始化时用 |
| `dev-init` | `setup-skills/` | `project-init` 的 dev 子步骤 |
| `frontend-init` | `setup-skills/` | `project-init` 的 dev 子步骤 |
| `system-init` | `setup-skills/` | `project-init` 的 system 子步骤 |
| `opencode-init` | `setup-skills/` | `project-init` 的一次性子步骤 |
| `handoff` | `dev-skills/` | 项目收尾才用，不是每会话都发生 |
| `wizard` | `dev-skills/` | 一次性配置、迁移与凭据设置 |
| `diagnosing-bugs` | `dev-skills/` | 只在报错、变慢时启动，行为侵入性强 |
| `research` | `learning-skills/` | 以调研、学习为目的 |
| `wait-what` | `learning-skills/` | 重新解释与理解纠偏 |

`research`、`wait-what`、`wizard` 等仍被 dev/system/create 场景按需引用，只是不再常驻。

## 增删流程

1. 用 `git mv` 把技能目录移入或移出本目录（保留历史）；
2. 同步 `skills-init/link-skills.sh` 里 `global` 场景的清单；
3. 检查其他场景是否还引用旧路径（`--scenario <场景> --dry-run` 会报告缺失的 `SKILL.md`）；
4. 本机重跑 `skills-init/link-skills.sh --scenario global` 重建 `~/.agents/skills/global-skills`；仓库换路径后同样只需重跑这一条。
