# 链接与全局安装

适用：建/改/删链接、判定目标状态，或安装修复全局技能目录。仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析。全局提示词见 [`global-prompts.md`](global-prompts.md)，项目技能见 [`project-skills.md`](project-skills.md)，项目 `AGENTS.md` 与 Copilot 链接见 [`project-agents.md`](project-agents.md)。

## 链接原语

Windows 不需要管理员权限或开发者模式：

```powershell
cmd /c mklink /J "<目标>" "<源>"    # 目录用 Junction
cmd /c mklink /H "<目标>" "<源>"    # 文件用硬链接，要求同一卷
```

POSIX：

```bash
ln -s "<源>" "<目标>"
```

不用 Windows 符号链接：需要 `SeCreateSymbolicLinkPrivilege`，普通用户建不了。

## 判状态

```bash
readlink -- <目标>           # 链接指向；实体文件无输出
[ <目标> -ef <源> ]          # 硬链接是否同源
```

```powershell
(Get-Item -Force <目标>).LinkType   # Junction / SymbolicLink / HardLink
(Get-Item -Force <目标>).Target
fsutil hardlink list <目标>          # 硬链接的全部路径
```

三态：`linked`（同源）、`other`（指向别处或实体）、`missing`（不存在）。

## 幂等

- `missing` → 建链接
- `linked` → 跳过
- `other` + 链接 → 改指，先删旧链接
- `other` + 实体文件且内容相同 → 删掉改链接
- `other` + 实体文件内容不同 → 备份为 `<目标>.bak.<日期>` 再改链接
- `other` + 实体目录 → 不覆盖，问用户如何处理

删链接只删链接本身：`rm <目标>` / `Remove-Item <目标>`，不要 `rm -rf`，不要递归进目标。

## 全局技能

把整个 `global-skills` 目录链接到 `~/.agents/skills/global-skills`：

```bash
ln -sfn "$REPO_ROOT/global-skills" ~/.agents/skills/global-skills
```

```powershell
cmd /c mklink /J "$HOME\.agents\skills\global-skills" "$REPO_ROOT\global-skills"
```

- 扫描器把 `<扫描根>/<skill>/SKILL.md` 的第一段目录当 skill 名；`~/.agents/skills/global-skills/<skill>/` 多一层，嵌套链接能否识别取决于 harness
- VS Code Copilot Chat 扩展只扫用户级 `~/.copilot/skills`、`~/.claude/skills` 与工作区 `.github/skills`、`.claude/skills`（上游 main 相同）；VS Code 核心清单与 Codex/Local harness 含 `.agents/skills`、`~/.agents/skills`
- Copilot 再补整目录链接 `ln -sfn "$REPO_ROOT/global-skills" ~/.copilot/skills`（Windows `cmd /c mklink /J "$HOME\.copilot\skills" "$REPO_ROOT\global-skills"`）；或设置 `chat.agentSkillsLocations` 指向 `~/.agents/skills`
- 只产出这两条目录链接；旧版留下的逐技能散链接先删掉
- 仓库换路径后重建该链接，不要逐个修技能链接
- 链前确认 `~/.agents/skills`、`~/.copilot` 存在；同名实体目录不覆盖，先问用户
- 全局只暴露 `global-skills` 这一层，领域技能装到项目

复核：`readlink ~/.agents/skills/global-skills` 与 `readlink ~/.copilot/skills`（Windows `(Get-Item -Force).Target`）应指向仓库。

全局提示词（检测、安装、卸载）见 [`global-prompts.md`](global-prompts.md)。
