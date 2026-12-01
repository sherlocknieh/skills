# 系统环境章节

入口见 [`../SKILL.md`](../SKILL.md)；在项目根目录执行。需要 root 时按 `opencode-askpass` 弹框；改配置前先备份。

## 1. 探测事实

只记录命令的实际输出，不猜：

```bash
cat /etc/os-release
uname -r
echo "${XDG_CURRENT_DESKTOP:-unknown} ${XDG_SESSION_TYPE:-unknown}"
gnome-shell --version 2>/dev/null
hostnamectl 2>/dev/null | sed -n '1,12p'
```

按项目涉及范围补充：

- 硬件：`lspci -nn | grep -Ei 'vga|network|bluetooth'`、`lsusb`、`cat /sys/class/dmi/id/product_name`
- 双系统与安全启动：`mokutil --sb-state`、`lsblk -f`
- 显示与驱动：Wayland / X11、是否 NVIDIA
- 包管理：`dnf --version`、是否启用 rpmfusion / flatpak
- 权限：`sudo -n true` 是否免密；不免密时按 `opencode-askpass` 走弹框

## 2. 写入 AGENTS.md

- 没有 `AGENTS.md`：新建，写一句话介绍 + 系统章节 + 三条固定约定（自动记录 / 自动提交 / 会话外改动，内容以 [`../../../global-skills/project-init/references/project-setup.md`](../../../global-skills/project-init/references/project-setup.md) 第 7 步为准）；不要另起与 `dev-init` 模板冲突的标题结构。
- 已有：只补「系统环境」「约束」「系统操作约定」「验证」，缺三条固定约定时按同一步骤运行 `ensure-agent-rules.sh` 补齐，不动其他章节；已有「记忆落点」时不重复追加。
- 动手前列出要加的条目。

标题层级与 `../dev-init/AGENTS-example.md` 保持一致：

```markdown
## 系统环境

| 项 | 值 |
| --- | --- |
| 发行版 | ... |
| 内核 | ... |
| 桌面 / 显示协议 | GNOME ... / Wayland |
| 硬件 | ... |
| 包管理 | ... |
| 权限 | sudo 需要密码 / 免密 |

## 约束

- 不能破坏的东西：双系统引导、加密盘、厂商驱动、公司策略等
- 已知不生效或需重登才生效的路径

## 系统操作约定

- 改完配置不要自行重启、注销、切换显示协议或操作已登录的桌面会话，先弹窗询问用户。
- 只跑只读探测与检查命令；涉及重启、重登、改显示服务的验证由用户执行。
- 需要 root 时按 `opencode-askpass` 走密码弹框，不把密码写进命令历史或文档。

## 验证

| 改动范围 | 怎么确认生效 |
| --- | --- |
```

## 3. 校验与报告

- 环境表每一项都能对应到一条实际命令输出，没有占位符。
- 「验证」里的命令能原样执行，写清预期结果。
- 报告：新建还是补充了哪些章节、关键环境事实、建议接着执行哪些 `system` 场景技能。
