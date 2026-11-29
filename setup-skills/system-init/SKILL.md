---
name: system-init
description: 为系统管理项目补齐 AGENTS.md 的「系统环境」章节：探测发行版、桌面、硬件与权限，写入环境表和约束。适用于 Linux/Fedora/GNOME 配置修复、缺少系统环境记录或换机器后更新事实时。关键词：system-init、系统环境、发行版、桌面环境、Wayland、硬件、双系统、权限。
metadata:
  types: [setup]
---

# system-init

非常驻；只补 `AGENTS.md` 的系统章节，不改业务代码和其他章节。

## 意图路由

| 情况 | 读哪个 |
| --- | --- |
| 探测环境、写入或补齐「系统环境」 | [`system-env.md`](references/system-env.md) |
| 为 Copilot 建项目指令链接 | [`copilot-link.md`](../references/copilot-link.md) |

流程 reference 结束后回到本页执行 Copilot 链接。

## 共用前置

- `system` 场景技能已链接；需要 root 时按 `opencode-askpass` 弹框；改任何配置前先备份。
- 只在项目根目录写文件；特殊目录与系统目录不初始化。

## 边界

- 只跑只读探测；重启、注销、切换显示协议或操作已登录桌面会话先弹窗，由用户执行。
- 不重写已有章节；文件已有「记忆落点」时不重复追加。
- 不把密码写进命令历史或文档。
