---
name: auto-init
description: 常驻检测：会话首条非提问消息时自检项目准备（不弹窗），按意图、路径与仓库内容判断临时/长期项目；缺项确认后转 project-init 补齐。关键词：你好、测试、初始化、自检、安装、重装、修复、提交、写入文档。
metadata:
  types: [global]
---

# auto-init

## 意图路由

- 纯提问、闲聊 → 不跑自检。
- 首条消息为问候、测试、命令或任务 → 每会话跑一次 `~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh`（已有自检结果就跳过）：问候、测试、问准备情况用完整速报，其余加 `--brief`；任务消息追加 `--intent "<首条消息原文>"`。
- `--brief` 先按 [`skill-loading.md`](references/skill-loading.md) 判场景、查已装技能再动手；讲解、原理、概念、带学某章都算「学习」。缺技能弹窗，已装继续。
- 项目类型与补齐深度、速报格式 → [`greeting-check.md`](references/greeting-check.md)：简单仓库只临时加载，`完整初始化` 才转 `project-init` 补齐。
- 桌面、下载、文档里的一次性任务，或软件配置目录里的一次性维护 → 只临时加载，不做项目初始化。
- 说「提交」，或确认项目是否已初始化 → [`submit-check.md`](references/submit-check.md)。
- 目录角色与写入边界 → [`path-safety.md`](references/path-safety.md)；速报第二行已给结论，直接用，边角情形再查。
- 安装/修复/卸载全局 `GLOBAL.md`，或某 Agent 读不到全局规则 → [`install-global.md`](references/install-global.md)。

意图或路径不明确先问。

## 定位源仓库

自检脚本首行 `仓库：` 即 `$REPO_ROOT`；链接断了改用 `$PWD/global-skills/auto-init/scripts/selfcheck.sh`。其它流程用：

```bash
AUTO_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/auto-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/auto-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$AUTO_INIT")")
test -f "$REPO_ROOT/global-skills/project-init/link-skills.sh" && echo "$REPO_ROOT"
```

## 边界

- 每类场景每会话最多问一次，选过「跳过」就不再问；用户明确选择前不写文件。
