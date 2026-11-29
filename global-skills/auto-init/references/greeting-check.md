# 问候与测试时自检

适用：用户开场只说「你好」「hi」「hello」「测试」，或问「全局提示词装好了吗」「全局技能装好了吗」。

一条只读脚本拿全事实，安装只在用户确认后按 [`install-global.md`](install-global.md) 执行。每个会话最多一次；用户选过「跳过」就不再问。

## 1. 跑自检

```bash
~/.agents/skills/global-skills/auto-init/scripts/selfcheck.sh
# 链接断了就用仓库内路径：$REPO_ROOT/global-skills/auto-init/scripts/selfcheck.sh（先按 ../SKILL.md 定位）
```

输出五段：`仓库`、`## Agent`、`## 全局技能链接`、`## 启动目录`、`## 项目`（仅项目仓库）。

## 2. 逐段处理

| 段落 | 看到 | 动作 |
| --- | --- | --- |
| Agent | 全局指令「已链接」 | 回「全局提示词已就绪（<agent>）」，不弹窗、不读安装流程 |
| Agent | 「指向别处」「实体文件」「未建链接」 | 弹窗「安装/修复」/「跳过」；执行则按 `install-global.md` |
| Agent | 「配置目录…不存在，未装该 Agent」 | 不提议装全局提示词，说明一句即可 |
| Agent | `detect_exit=3` | 不猜路径；问用户是哪个 Agent 或要全局指令路径 |
| 全局技能链接 | 已就位 | 不提 |
| 全局技能链接 | 指向别处 / 未建链接 | 补一句，问是否重建；执行则 `link-skills.sh --scenario global` |
| 启动目录 | 系统目录 / 用户特殊目录 | 各补一句结论，不提议项目初始化 |
| 启动目录 | 项目仓库 | 补一句「需要项目级 `AGENTS.md` 时说一声走 `project-init`」 |

## 3. 项目段

只有启动目录是项目仓库时才有这一段：

| 看到 | 补的一句 / 动作 |
| --- | --- |
| `未提交改动：0` | 不必单说，跟目录角色那句带过 |
| `未提交改动：N` | 报 N，最多点 3 个文件名；等用户说「提交」再走 [`submit-check.md`](submit-check.md) |
| `skills-ok：否` 或 `rules-ok：否` | 「项目尚未初始化，需要时走 `project-init`」，只提示不弹窗 |
| `copilot-ok：否`，且 Agent 段为 `vscode copilot` | 弹窗确认后按下方命令补建并验证，成功后补一句「已补建 Copilot 指令链接」 |
| `copilot-ok：否`，其他 Agent | 只提示，不补建 |

一条命令完成补建与验证，失败即报错，无需预检：

```bash
S=~/.agents/skills/global-skills/project-init/scripts/ensure-copilot-link.sh
"$S" && readlink .github/copilot-instructions.md \
  && git --no-pager status --short -- .github/copilot-instructions.md
```

`copilot-ok` 只认指向 `../AGENTS.md` 的符号链接：缺失、实体文件、指向别处都算未初始化。补建只运行脚本，不加载 `project-init` 技能。
