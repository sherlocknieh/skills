# 初始化路由与全局提示词

## 初始化路由

一次性技能都放在 `<仓库>/setup-skills/`，不常驻、不装进 `~/.agents/skills`。需要时读取对应的 `SKILL.md` 按步骤执行，只读当前任务要用的那一个：

| 用户要做的事 | 读哪个 | 说明 |
| --- | --- | --- |
| 安装 / 修复 / 卸载全局 `AGENTS.md`；某个 Agent 读不到全局规则 | `setup-skills/agents-init` | 一次性，通常只跑脚本 |
| 初始化项目：项目技能 + 项目 `AGENTS.md` + Copilot 链接；切换项目类型；重建项目链接 | [`project-setup.md`](project-setup.md) | 项目初始化的总编排 |
| dev 场景建项目 `AGENTS.md` | `setup-skills/dev-init` | 项目初始化编排的子步骤 |
| 前端工程配置补全 | `setup-skills/frontend-init` | 项目初始化编排的子步骤 |
| 系统管理项目补「系统环境」章节 | `setup-skills/system-init` | 项目初始化编排的子步骤 |
| OpenCode 用户设置与 MCP | `setup-skills/opencode-init` | 项目初始化编排的子步骤 |

初始化项目前先按 [`path-safety.md`](path-safety.md) 判定目录角色；命中特殊目录时不进入 [`project-setup.md`](project-setup.md)，也不弹初始化选项。

`dev-init` / `frontend-init` / `system-init` / `opencode-init` 是项目初始化编排的子步骤：用户没有单独点名时，按 [`project-setup.md`](project-setup.md) 的编排走，不要跳过它直接改项目文件。

## 全局提示词

全局 `AGENTS.md` 由一次性技能 `setup-skills/agents-init` 负责，它**不常驻**，也不要装进 `~/.agents/skills`。用户要安装、修复或卸载全局提示词，或发现某 Agent 读不到全局规则时：

1. 按 [`../SKILL.md`](../SKILL.md)「定位源仓库」拿到 `$REPO_ROOT`；
2. 临时读取 `$REPO_ROOT/setup-skills/agents-init/SKILL.md`，按它的步骤执行（不建链接）；
3. 只想快速动手时，直接跑 `$REPO_ROOT/setup-skills/agents-init/install-agents.sh --list` 查看状态。

## 用户只说「提交」

当前仓库就是本 skills 仓库（根目录同时存在 `AGENTS.md` 与 `global-skills/project-init/`）时，只提交现有工作区改动：跳过初始化检查与弹窗，不新增初始化文件。

在其他项目里，手动说「提交」说明项目可能还没初始化自动提交约定。先确认：

```bash
grep -q '^## 自动提交' AGENTS.md && echo rules-ok
test -d .agents/skills && echo skills-ok
```

两条都命中时不要重复初始化，直接按既有约定提交。未命中时弹窗，标题写「检测到「提交」，触发 project-init 技能:」，正文两句话：

> 本项目还未初始化，所以没有自动提交规则。要现在初始化吗？

选项：「现在初始化（project）」/「跳过」。选前者读取 [`project-setup.md`](project-setup.md) 按它的流程执行；选跳过就只做本次提交，不要补任何文件。
