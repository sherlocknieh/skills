---
name: skills-init
description: 全局唯一入口：安装全局技能、初始化项目（项目技能 + AGENTS.md + Copilot 链接）、安装/修复全局 AGENTS.md，并按会话任务提议加载对口技能。用户只打招呼或说「测试」时顺带自检当前 Agent 的全局提示词是否已装好。关键词：skills-init、你好、hi、hello、测试、初始化、初始化项目、新项目、提交、全局技能、全局 AGENTS.md、全局提示词、修链、按需加载、临时加载、链接安装、复制安装、工作类型、修输入法、蓝牙、GNOME、调试、学习、做视频。
---

# skills-init

本仓库唯一常驻技能。安装全局技能、初始化项目、安装全局提示词、按需加载领域技能，都从这里进入。

正文只放路由与共用前置；具体流程在对应的 reference 里。一次只读一个，不要整组读完，也不要凭记忆补流程。

## 意图路由

| 用户在做的事 | 读哪个 |
| --- | --- |
| 只打招呼、说「测试」、问全局提示词装好没 | [`references/greeting-check.md`](references/greeting-check.md) |
| 安装 / 修复 / 卸载全局 `AGENTS.md`；某 Agent 读不到全局规则 | [`references/init-routing.md`](references/init-routing.md) |
| 初始化项目、切换项目类型、重建项目链接、说「提交」 | [`references/init-routing.md`](references/init-routing.md) |
| 出现具体任务，判断要不要加载领域技能 | [`references/skill-loading.md`](references/skill-loading.md) |
| 安装 / 修复全局常驻技能（换机器、换 Agent、仓库搬家） | [`references/global-install.md`](references/global-install.md) |

意图不明确时先问一句，不要同时读多个 reference；一次任务只读一个。

## 定位源仓库

`skills-init` 位于仓库 `global-skills/skills-init/`；全局安装时 `~/.agents/skills/global-skills` 是整个目录的符号链接，`readlink -f` 会解析回仓库：

```bash
SKILL_DIR=$(dirname "$(readlink -f ~/.agents/skills/global-skills/skills-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/skills-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$SKILL_DIR")")
test -f "$REPO_ROOT/global-skills/skills-init/link-skills.sh" && echo "$REPO_ROOT"
```

路径对不上时问用户仓库位置，不要猜；定位不到就跳过依赖仓库的操作。

## 边界

- 初始化技能放 `setup-skills/`，不常驻、不装进 `~/.agents/skills`；领域技能按项目安装。
- `global-skills/` 只放常驻技能，当前只有本技能。
- 只报告本次真实发生的事，不预告未执行的动作。
