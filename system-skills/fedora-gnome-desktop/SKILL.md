---
name: fedora-gnome-desktop
description: 在 Fedora（GNOME/Wayland）桌面上定制与修复桌面行为：桌面图标(DING)、Nautilus/桌面右键菜单、Clipboard Indicator 粘贴与菜单定位补丁、InputActions 鼠标手势 overlay、临时锁键盘(kbdlk)、XDG 用户目录改英文实体名。适用于桌面右键菜单、扩展补丁、鼠标手势、剪贴板、键盘锁、中文目录迁移等场景，以及扩展升级后本地补丁被覆盖需要重打。关键词：DING、nautilus-python、右键菜单、用 VSCode 打开、用 OpenCode 打开、OpenCode Web UI、新建文本文件、Clipboard Indicator、粘贴失败、open-at-cursor、InputActions、鼠标手势、overlay、键盘锁、kbdlk、XDG user dirs、桌面、文档、下载、中文目录、扩展升级重打。
---

# Fedora GNOME 桌面

桌面定制与扩展补丁的常驻技能。先按下表定位，只读需要的那一份；每份参考自带脚本与文件清单。

| 要做的事 | 读哪个 |
| --- | --- |
| 桌面显示图标、右键菜单、DING 中文汉化 | [`references/menus/menus.md`](references/menus/menus.md) |
| Clipboard Indicator 粘贴不出来、菜单超出屏幕 | [`references/clipboard/clipboard.md`](references/clipboard/clipboard.md) |
| InputActions 鼠标手势与轨迹 overlay | [`references/gestures/gestures.md`](references/gestures/gestures.md) |
| 擦键盘时临时锁定键盘 | [`references/keyboard-lock/keyboard-lock.md`](references/keyboard-lock/keyboard-lock.md) |
| 中文用户目录迁移成英文实体名 | [`references/xdg-dirs/xdg-dirs.md`](references/xdg-dirs/xdg-dirs.md) |

## 共用前置

- 目标环境 Fedora + GNOME/Wayland；改扩展文件或配置前先备份，改完按对应参考热重启扩展或 shell。
- 需要 root 时按 `linux-opencode-config` 的提权规则走 askpass，不把密码写进命令历史。
- 优先读项目 `.agents/skills/fedora-gnome-desktop/` 副本；`SKILL_DIR` 按实际安装位置解析，参考里的示例路径要替换成当前路径。
- 扩展升级会覆盖本地补丁：失效时回到对应参考的「维护 / 重打」小节，不重新发明流程。

## 边界

- 只改桌面与扩展层，不动内核、驱动、网络与包管理。
- 重启 shell 或注销桌面会中断用户会话，先确认再执行。
- 参考里的文件清单只覆盖本技能自带的脚本与补丁，不接管扩展自身的数据目录。
