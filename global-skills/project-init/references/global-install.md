# 安装全局常驻技能

适用：用户明确要求安装全局技能、初始化新环境、切换 Agent，或仓库搬家后要恢复链接。

把整个 `global-skills` 目录链接到 `~/.agents/skills/global-skills`：

```bash
PROJECT_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/project-init/SKILL.md)")
"$PROJECT_INIT/link-skills.sh" --scenario global
```

`--scenario global` 只产出这一条目录链接，等价于 `ln -sfn <仓库>/global-skills ~/.agents/skills/global-skills`，顺带清掉旧版留下的逐技能散链接。仓库换路径后重跑该命令即可恢复，不要逐个修链接。`global` 只能单独使用，不能和项目场景或具体技能混用；脚本会拒绝把项目技能写进 `~/.agents/skills`。

仓库根目录需要同时包含 `AGENTS.md` 与 `global-skills/project-init/`。全局只暴露 `global-skills` 这一层，所以该目录只放常驻技能（当前是 `auto-init` 与 `project-init`）；初始化技能在 `setup-skills/`，领域技能按需安装到项目，不要把整个技能仓库链入全局目录。

自检与修复可用：

```bash
"$PROJECT_INIT/link-skills.sh" --scenario global --dry-run
```
