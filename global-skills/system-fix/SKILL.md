---
name: system-fix
description: 本机系统管理的统一入口：乱码与编码、locale、换行与路径、权限、端口、服务、进程、代理与环境变量等通用系统问题，以及输入法、蓝牙、Wi-Fi、远程桌面等子系统的分诊与转交。系统或工具行为不对、需要查看或调整本机系统设置时自动触发；会话级修复直接做，持久化或系统设置改动先确认；关键词：系统、本机、设置、乱码、编码、UTF-8、GBK、chcp、locale、权限、端口、服务、代理、环境变量、输入法、蓝牙、Wi-Fi、远程桌面。
---

# 系统管理

## 路由

- 乱码、编码、换行、路径转义 → [`encoding.md`](references/encoding.md)。
- 通用系统问题（权限、端口、服务、进程、代理与环境变量、磁盘与资源等）→ 按只读优先定位，见「通用定位」。
- 子系统问题（输入法、蓝牙、Wi-Fi、热点、远程桌面、桌面菜单、桌面环境、OpenCode 自身配置等）→ 先分诊，再转给 `system-skills/` 下的场景技能：
  - 项目 `.agents/skills/` 已有 → 直接读对应 `SKILL.md`。
  - 否则读源仓库里的 `system-skills/<技能>/SKILL.md`；仓库根按 [`../dev-rules/SKILL.md`](../dev-rules/SKILL.md)「定位技能目录」解析。
  - 按用户症状与各技能 `description` 匹配；不确定时先列 `system-skills/` 下的目录名，不猜。
- 完成后复现一次原现象或目标状态，正常才结束。

## 通用定位

- 权限：Linux 先看 `sudo -n true` 是否免密；Windows 看当前会话是否管理员。
- 端口：Linux 用 `ss -ltnp`，Windows 用 `Get-NetTCPConnection -State Listen`；确认占用进程再决定换端口还是结束。
- 服务：Linux 用 `systemctl status <unit>`、`journalctl -u <unit> -n 50`；Windows 用 `Get-Service`。
- 进程与资源：Linux 用 `ps`、`free -h`、`df -h`；Windows 用 `Get-Process`、`Get-CimInstance Win32_OperatingSystem`。
- 代理与环境变量：`env | grep -i proxy`、`echo $PATH`；Windows 用 `$env:HTTP_PROXY`、`$env:PATH`。
- 一次只改一个变量，改完立即验证，避免多个改动叠在一起无法归因。

## 边界

- 只做分诊与通用处理；子系统细节以对应系统技能为准，子系统清单不在这里维护。
- 不改项目文件、业务配置或其它 Agent 的用户配置。
- 不自动改系统区域设置、注册表或重启机器。
