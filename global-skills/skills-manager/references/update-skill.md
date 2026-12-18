# 技能更新与定位

适用：修改已有技能，或在具体项目内被要求更新技能时，先定位真实文件再动手。仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析；链接与安装方式见 [`install.md`](install.md)、[`project-skills.md`](project-skills.md)。

## 定位真实文件

按顺序查技能名，命中即停：

```bash
name=<技能名>
for p in ".agents/skills/$name" ".github/skills/$name" ".claude/skills/$name" \
         "$HOME/.copilot/skills/$name" "$HOME/.agents/skills/global-skills/$name"; do
  [ -e "$p" ] || [ -L "$p" ] || continue
  printf '%s -> %s\n' "$p" "$(readlink -f "$p")"
done
```

- 任一位置命中 → 用 `readlink -f` 的输出作为真实路径；链接安装会落回本仓库。
- 全部未命中 → 在源仓库按名字找：`find "$REPO_ROOT" -maxdepth 3 -path "*/$name/SKILL.md"`。
- 名字不确定 → 在源仓库按关键词找：`grep -rl '<关键词>' "$REPO_ROOT"/*-skills/*/SKILL.md`。
- 项目用非标准技能目录 → `find . -maxdepth 4 -path "*/$name/SKILL.md"` 兜底。
- 仓库里也找不到 → 报告并问是否安装，不凭空新建。

## 落点

- 真实路径在仓库 → 直接改仓库文件；指向它的项目与全局链接立即生效，不动链接本身。
- 真实路径在项目 `.agents/skills/` 实体目录 → 复制副本，改它即与仓库分叉；改前问用户只改项目副本，还是改仓库后重新复制。
- 用户要同步仓库最新 → 备份项目副本改动，删副本目录重新复制（[`project-skills.md`](project-skills.md)「复制安装」）。
- 技能目录改名或移动 → 同步目录名与 frontmatter `name`，再重建指向旧路径的失效链接（[`install.md`](install.md)）。

## 更新内容检查

- 场景或触发词变化 → 同步 `description` 关键词与 `SKILL.md` 路由行。
- 细节变多 → 移进 `references/` 并在 `SKILL.md` 留链接，入口只留路由。
- 只改受影响章节，不顺手重写无关内容。

## 校验与汇报

```bash
readlink -f <命中路径>                  # 真实路径
test -f <真实路径>/SKILL.md && echo '技能文件就绪'
```

汇报改动的真实路径、受影响的链接或副本，以及是否需要同步副本或重建链接。
