# 项目技能安装

适用：把仓库里的领域技能装进项目 `.agents/skills/`，跟随仓库更新，或在项目内固定版本。仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析，链接与幂等规则见 [`install.md`](install.md)。

## 分组

| 分组 | 目录 | 典型场景 |
| --- | --- | --- |
| system | `system-skills/` | Fedora/GNOME、输入法、蓝牙、Wi-Fi、远程桌面、OpenCode 配置 |
| other | `other-skills/` | 视频、PDF、文档、封面、语音、排版 |

`global-skills/` 里的常驻技能（`dev-rules`、`grill-me`、`teach`、`writing-rules`、`system-fix`）不装进项目：它们由全局目录常驻，项目内再放副本会分叉。`system-skills/skill-installer` 本身是仓库维护技能，也不装进项目。

## 何时安装

先确认目录角色（`dev-rules` 的 [`safety.md`](../../../global-skills/dev-rules/references/safety.md)）：

- 项目仓库：可以安装，推荐链接。
- `$HOME` 点目录、桌面、下载、文档、系统目录：不写 `.agents/`，改为临时读取源仓库的 `SKILL.md`。

已在项目或全局技能目录里的技能不重复安装：

```bash
ls .agents/skills 2>/dev/null
ls ~/.agents/skills/global-skills 2>/dev/null
```

## 询问

用当前 Agent 的提问工具确认，选项标明源技能与目标路径：

| 选项 | 行为 |
| --- | --- |
| 链接安装 | 在 `.agents/skills/<技能名>` 建指向仓库的链接，跟随仓库更新 |
| 复制安装 | 复制成项目自有副本，可修改、可提交 |
| 临时加载 | 本次只读源仓库 `SKILL.md`，不写文件 |
| 跳过 | 不安装 |

默认选「链接安装」。需要固定版本或在项目内改技能时选「复制安装」。

## 链接安装

```bash
mkdir -p .agents/skills
ln -s "$REPO_ROOT/system-skills/fedora-rime" .agents/skills/fedora-rime
```

```powershell
cmd /c mklink /J ".agents\skills\fedora-rime" "$REPO_ROOT\system-skills\fedora-rime"
```

- 逐技能建链接，不链接整个分组目录
- 目标已存在时按 [`install.md`](install.md)「幂等」处理：同源跳过，指向别处改指，实体目录不覆盖先问用户
- 链接绝对路径指向仓库：仓库换位置后需重建；批量修复用 `readlink` 找出失效链接

## 复制安装

```bash
mkdir -p .agents/skills
cp -r "$REPO_ROOT/other-skills/pdf-toc-bookmarks" .agents/skills/pdf-toc-bookmarks
```

```powershell
Copy-Item -Recurse "$REPO_ROOT\other-skills\pdf-toc-bookmarks" ".agents\skills\pdf-toc-bookmarks"
```

- 只在目标不存在时复制；同名目录跳过并报告，不覆盖
- 复制后仓库更新不会同步；需要更新时先备份项目内改动，再删目录重新复制
- 复制产生的技能会入库，随项目提交

## 卸载

只删项目 `.agents/skills/` 下指向本仓库的链接，或经用户确认的复制副本：

```bash
rm .agents/skills/<技能名>            # 链接：只删链接本身
```

- 不 `rm -rf` 指向仓库的链接目标
- 指向别处的链接与实体目录不自动删，先问用户
- 卸载后目录为空时一并删掉空的 `.agents/skills`

## 校验与汇报

```bash
readlink .agents/skills/<技能名>                       # 链接目标
test -f .agents/skills/<技能名>/SKILL.md && echo '技能文件就绪'
```

汇报本次真实发生的事：装了哪些技能、用了哪种方式、目标路径、跳过与失败项。安装了技能不等于初始化项目，不在同一轮建 `AGENTS.md`。
