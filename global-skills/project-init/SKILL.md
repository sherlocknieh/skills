---
name: project-init
description: 常驻自检与技能路由：每会话首条非闲聊消息运行只读自检；用户说你好、测试、自检、初始化、安装、修复、提交或写入文档时使用，也处理项目初始化与全局常驻技能安装修复。
---

# project-init

## 会话入口

- 每会话最多自检一次；已有本会话结果就跳过。纯提问或闲聊不自检。
- 其余首条消息运行只读自检：一般任务用 `--brief`；问候、测试或询问准备情况用完整输出；任务消息附上原文作为 `--intent`。
- 按 [`selfcheck.md`](references/selfcheck.md) 汇报并决定下一步；目录安全见 [`safety.md`](references/safety.md)，场景技能按需加载见 [`loading.md`](references/loading.md)。
- 安装、修复全局常驻技能或 `GLOBAL.md` 时按 [`install.md`](references/install.md) 操作。

```bash
~/.agents/skills/global-skills/project-init/scripts/selfcheck.sh --brief --intent "<首条消息原文>"
```

Windows:

```powershell
& "$HOME\.agents\skills\global-skills\project-init\scripts\selfcheck.ps1" --brief --intent "<首条消息原文>"
```

## 定位源仓库

自检首行 `仓库：` 即 `$REPO_ROOT`；链接断了时改用 `$PWD` 下的仓库。后续命令都用这个变量，不再另算。

Windows PowerShell:

```powershell
$REPO_ROOT = Split-Path -Parent (Split-Path -Parent "$HOME\.agents\skills\global-skills\project-init")
```

## 项目初始化

- 初始化项目、切换项目类型、重建项目链接，或判定初始化范围 → [`init-flow.md`](references/init-flow.md)。
- 建或替换项目 `AGENTS.md`（dev）→ [`dev-init.md`](references/dev-init.md)。
- 补 `AGENTS.md`「系统环境」章节（system）→ [`system-init.md`](references/system-init.md)。
- 建 `AGENTS.md` 骨架、补三条固定约定与 Copilot 链接 → [`project-agents.md`](references/project-agents.md)。

## 边界

- 先确认目录角色（[`safety.md`](references/safety.md)）；特殊目录与系统目录不做项目初始化。
- 用户未明确确认时不写文件；按需加载技能不等于初始化项目，不创建项目文件。
- 一次只读一个流程 reference；`dev-init` / `system-init` 是编排的子步骤，用户没点名时不单独跳步。
