# 提交前的初始化检查

适用：用户说「提交」或「commit」。只判断项目有没有初始化，不代做初始化；唯一例外是 Copilot 会话缺 `.github/copilot-instructions.md` 时确认后补建。

1. 手动说「提交」说明项目可能还没初始化自动提交约定，先跑自检看「## 项目提示词」段的 `rules-ok`、`未初始化` 与技能状态：

```bash
~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh
```

- 三项都是「是」：不要重复初始化，直接按既有约定提交。`copilot-ok` 只在 Copilot 会话（`install-agents.sh --detect` 报 `vscode copilot`）下要求，其他 Agent 不看这一项。`README.md`、`docs/` 是可选项，缺失不触发初始化。
- Copilot 会话只有 `copilot-ok` 缺失：弹窗确认后运行 `project-init/scripts/ensure-copilot-link.sh`，补完继续提交。
- 其余缺失即视为未初始化：弹窗，标题写「检测到「提交」，正在触发 auto-init 技能：检查项目是否已初始化」，正文写：

> 本项目还未初始化（缺少三条固定约定 / 项目技能 / Copilot 指令链接），要现在初始化吗？

选项：「现在初始化（调用 project-init）」/「跳过」。

- 选初始化：调用 `project-init` 技能执行；本技能不直接写文件。
- 选跳过：只做本次提交，不补任何文件，本会话不再问。

目录角色先按 [`path-safety.md`](path-safety.md) 判定；特殊目录与系统目录不弹初始化选项，只做本次提交。
