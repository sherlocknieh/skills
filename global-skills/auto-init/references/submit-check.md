# 提交前的初始化检查

适用：用户说「提交」或「commit」。只判断项目有没有初始化，不代做初始化；唯一例外是 Copilot 会话缺 `.github/copilot-instructions.md` 时自动补建。

1. 当前仓库是技能源仓库（根目录同时有 `GLOBAL-AGENTS.md` 与 `global-skills/project-init/link-skills.sh`）时，直接提交现有工作区改动：跳过初始化检查与弹窗，不新增初始化文件；Copilot 会话缺 `.github/copilot-instructions.md` 时先按第 2 步补建再提交。
2. 其他项目里，手动说「提交」说明项目可能还没初始化自动提交约定，先确认三项：

```bash
grep -q '^## 自动提交' AGENTS.md && echo rules-ok
test -d .agents/skills && echo skills-ok
[[ -L .github/copilot-instructions.md && $(readlink .github/copilot-instructions.md) == ../AGENTS.md ]] && echo copilot-ok
```

- 三项都命中：不要重复初始化，直接按既有约定提交。`copilot-ok` 只在 Copilot 会话（`install-agents.sh --detect` 报 `vscode copilot`）下要求，其他 Agent 不看这一项。
- Copilot 会话只有 `copilot-ok` 缺失：自动转 `project-init` 补建 `.github/copilot-instructions.md`，不弹窗，补完继续提交。
- 其余缺失即视为未初始化：弹窗，标题写「检测到「提交」，正在触发 auto-init 技能：检查项目是否已初始化」，正文写：

> 本项目还未初始化（缺少自动提交规则 / 项目技能 / Copilot 指令链接），要现在初始化吗？

选项：「现在初始化（转 project-init）」/「跳过」。

- 选初始化：按 [`../../project-init/SKILL.md`](../../project-init/SKILL.md) 的「定位源仓库」拿到仓库根，再读 [`../../project-init/references/project-setup.md`](../../project-init/references/project-setup.md) 执行；本技能不直接写文件。
- 选跳过：只做本次提交，不补任何文件，本会话不再问。

目录角色先按 [`path-safety.md`](path-safety.md) 判定；特殊目录与系统目录不弹初始化选项，只做本次提交。
