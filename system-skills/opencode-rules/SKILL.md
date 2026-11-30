---
name: opencode-rules
description: "OpenCode 自身的常驻工作规则：改 OpenCode 配置只改真源、不另存副本；执行 root 命令前自检 NoNewPrivs，按 0/1 选 sudo -A 或 sudo-run；以及 opencode 各类任务该交给哪个 skill。适用于修改 ~/.config/opencode 下的配置或全局规则 GLOBAL-AGENTS.md、需要提权/密码弹框、排查 opencode 后台服务、以及用户提到 opencode 配置、sudo、NoNewPrivs、service.json 时。关键词：opencode 配置、GLOBAL-AGENTS.md、opencode-askpass、opencode-service、opencode-init、NoNewPrivs、sudo -A、sudo-run、提权。"
metadata:
  types: [system]
---

# OpenCode 常驻规则

这些规则针对 OpenCode 自身，不需要用户提醒，命中场景就执行。

## 1. 配置真源

- `~/.config/opencode/` 下的 `opencode.json`、`cli.json`、`plugins/`、askpass 脚本，按 `setup-skills/opencode-init` / `system-skills/opencode-askpass` 的说明直接改本机文件即可，不要在技能目录里另存配置副本。
- 例外：`service.json` 含认证 token，不进版本控制，重启服务会自动重建。
- 改的是全局规则 `GLOBAL-AGENTS.md` 时，注意它是多处分身：真源是仓库根目录的 `GLOBAL-AGENTS.md`（`dirname "$(readlink -f ~/.agents/skills/global-skills)"` 即仓库根），`~/.config/opencode/AGENTS.md` 与 `~/.copilot/copilot-instructions.md` 均为软链，只改真源，不要在任何技能里另存正文副本。安装与修链走常驻 `auto-init` 的 [`install-global.md`](../../global-skills/auto-init/references/install-global.md)（脚本 `<仓库>/global-skills/auto-init/scripts/install-agents.sh`），不要靠 `project-init` 的项目级流程来装全局提示词；显式项目初始化看手动触发的 `project-init`。

## 2. 提权

执行 root 命令前先自检：

```bash
grep -m1 NoNewPrivs /proc/self/status
```

- 输出 `0`：用 `sudo -A <命令>`。
- 输出 `1`：用 `sudo-run <命令>`。
- 失败时按 `opencode-askpass` 的格式报告，不在提权方式上反复试。

## 3. 细则落点

本技能只放触发条件，具体步骤去对应 skill：

| 场景 | skill |
|---|---|
| sudo/ssh 密码弹框、no new privileges、sudo-run、root 问题报告格式 | `opencode-askpass` |
| opencode 后台服务（systemd）状态、端口、重启与「重启掐断会话」 | `opencode-service` |
| OpenCode 配置初始化、用户设置的细则 | `setup-skills/opencode-init` |

代码与注释规范不属于 OpenCode 自身，见 `writing-rules` 技能的代码与注释子文档。
