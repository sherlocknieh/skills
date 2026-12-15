---
name: linux-opencode-config
description: "OpenCode 自身的配置与运行维护：改 ~/.config/opencode 下的 opencode.json / cli.json（TUI 图片预览、MCP 服务器）、配置 askpass 密码弹框与 sudo/sudo-run 提权路径、排查 systemd 后台服务的状态与端口，以及「只改真源、不另存副本」的常驻工作规则。适用于新装 OpenCode、补 MCP、提权失败报 no new privileges、服务连不上或重启掐断会话、修改 GLOBAL.md。关键词：opencode 配置、opencode.json、cli.json、MCP、图片预览、askpass、zenity、sudo -A、sudo-run、NoNewPrivs、service.json、systemd、49374、opencode.service、重启服务、提权、GLOBAL.md。"
---

# OpenCode 配置与维护

这些规则针对 OpenCode 自身，不需要用户提醒，命中场景就执行。

| 要做的事 | 读哪个 |
| --- | --- |
| 新装 OpenCode、开 TUI 图片预览、登记 MCP | [`references/init.md`](references/init.md) |
| sudo/ssh 密码弹框、提权路径选择、root 问题报告格式 | [`references/askpass.md`](references/askpass.md) |
| 后台服务状态、端口、重建、重启与「重启掐断会话」 | [`references/service.md`](references/service.md) |

## 1. 配置真源

- `~/.config/opencode/` 下的 `opencode.json`、`cli.json`、`plugins/`、askpass 脚本，按 [`references/init.md`](references/init.md) / [`references/askpass.md`](references/askpass.md) 的说明直接改本机文件即可，不要在技能目录里另存配置副本。
- 例外：`service.json` 含认证 token，不进版本控制，重启服务会自动重建。
- 改的是全局规则 `GLOBAL.md` 时，注意它是多处分身：真源是仓库根目录的 `GLOBAL.md`（`dirname "$(readlink -f ~/.agents/skills/global-skills)"` 即仓库根），`~/.config/opencode/AGENTS.md` 与 `~/.copilot/copilot-instructions.md` 均为硬链接，只改真源，不要在任何技能里另存正文副本。全局提示词安装与修链走 [`skills-manager` 的 `global-prompts.md`](../../global-skills/skills-manager/references/global-prompts.md)；项目技能安装走同技能的 `project-skills.md`；项目规则文档由 `dev-rules` 负责。

## 2. 提权

执行 root 命令前先自检：

```bash
grep -m1 NoNewPrivs /proc/self/status
```

- 输出 `0`：用 `sudo -A <命令>`。
- 输出 `1`：用 `sudo-run <命令>`。
- 失败时按 [`references/askpass.md`](references/askpass.md) 的报告格式输出，不在提权方式上反复试。

## 3. 边界

- 只处理 OpenCode 自身的配置、提权与服务，不改其他 Agent 的用户配置。
- 代码与注释规范不属于 OpenCode 自身，见 `writing-rules` 技能的代码与注释子文档。
