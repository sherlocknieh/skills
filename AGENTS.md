# skills 仓库的 Agent 规则

本仓库是 Agent 技能集合，不是业务代码项目。全局提示词在 `GLOBAL-AGENTS.md`，本文件只写本仓库的项目规则；两份冲突时以本文件为准。

## 目录职责

| 目录 | 职责 | 是否常驻 |
| --- | --- | --- |
| `global-skills/` | `auto-init`、`project-init`、`doc-rules`，链到 `~/.agents/skills/global-skills` | 常驻 |
| `setup-skills/` | 一次性初始化技能与脚本，用前临时读取 | 不常驻 |
| `dev-skills/` | 开发流程：编码、注释、调试、复盘、交接、用户脚本 | 按项目安装 |
| `learning-skills/` | 学习、调研、讲解、追问式压测 | 按项目安装 |
| `system-skills/` | Linux 桌面、硬件与 OpenCode 配置排障 | 按项目安装 |
| `user-skills/` | 内容生产：视频、PDF 等 | 按项目安装 |

各分组的能力清单见 [`global-skills/README.md`](global-skills/README.md) 与 [`setup-skills/README.md`](setup-skills/README.md)。

## 修改技能

- 先读目标 `SKILL.md` 与本次相关的 `references/`；入口只放路由、前置与边界，细节进 `references/`。
- `description` 写清何时用、能做什么和中文关键词，保证自动匹配命中。
- 每个 `SKILL.md` 用 `metadata.types` 声明适用场景（`dev`/`system`/`learn`/`create`；`global` 与 `setup` 专用），一个技能可标多个；场景清单由 `link-skills.sh` 读取，不在脚本里手写。
- 同一事实只维护一处，其余用链接；技能与文档同轮更新，规范见 `doc-rules`。
- 不复制技能正文到别处，不另存全局规则副本；新增技能前先确认现有技能不能承载。
- 全局提示词只改 [`GLOBAL-AGENTS.md`](GLOBAL-AGENTS.md)；各 Agent 路径下都是软链，改真源即可。

## VS Code Copilot 自检

仅当会话是 VS Code Copilot（`AI_AGENT` 同时含 `copilot` 与 `vscode`）时执行；其他 Agent 跳过。

- `.github/copilot-instructions.md` 是本地链接，已忽略、不入库；缺失或指向错误时，Copilot 会话（`AI_AGENT` 同时含 `copilot` 与 `vscode`）弹窗确认后运行 `global-skills/project-init/scripts/ensure-copilot-link.sh` 补建；其他 Agent 只提示、不自动创建。

## 验证

```bash
bash global-skills/doc-rules/scripts/check-docs.sh "$PWD"
bash -n global-skills/auto-init/scripts/install-agents.sh
bash -n global-skills/auto-init/scripts/selfcheck.sh
bash -n global-skills/project-init/scripts/ensure-copilot-link.sh
bash global-skills/auto-init/scripts/install-agents.sh --list
bash global-skills/auto-init/scripts/selfcheck.sh
bash global-skills/project-init/link-skills.sh --list
```

- `check-docs.sh` 要求 0 错误；告警逐条判断，不新增。
- 改软链或安装逻辑后，用 `readlink -f` 或 `--list` 确认仍指向本仓库。

## 自动提交

- 仅 git 仓库适用；当前目录不是 git 仓库时跳过提交询问。
- 每轮改动完成后弹窗询问是否提交。
- 提交前确认没有会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。
- 仓库没有发布脚本，确认后直接 `git commit`。
