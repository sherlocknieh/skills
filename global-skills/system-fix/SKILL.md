---
name: system-fix
description: 本机系统故障的统一入口：乱码与编码、locale、换行与路径、权限、端口、服务、代理与环境变量；输入法、蓝牙、Wi-Fi、远程桌面等子系统在这里分诊后转给对应系统技能。系统或工具行为不对时自动触发，会话级修复直接做，持久化或系统设置改动先确认；关键词：乱码、编码、UTF-8、GBK、chcp、locale、权限、端口、服务、代理、环境变量、输入法、蓝牙、Wi-Fi、远程桌面。
---

# 环境修复

1. 乱码、编码、换行、路径转义 → [`encoding.md`](references/encoding.md)。
2. 其它通用故障按只读优先定位：权限 → 端口 → 服务 → 代理与环境变量。
3. 具体子系统（输入法、蓝牙、Wi-Fi、远程桌面、桌面菜单、OpenCode 自身配置）先分诊，再转给 `system-skills/` 下的场景技能：
   - 项目 `.agents/skills/` 已装 → 直接读对应 `SKILL.md`。
   - 未装 → 按 [`loading.md`](../project-init/references/loading.md) 临时加载源仓库 `system-skills/<技能>/SKILL.md`；源仓库定位见 [`../project-init/SKILL.md`](../project-init/SKILL.md) 的「定位源仓库」。
   - 按用户症状与各技能 `description` 匹配；不确定时先列 `system-skills/` 下的目录名，不猜。
4. 修完复现一次原现象，正常才结束。

## 通用定位

- 权限：Linux 先看 `sudo -n true` 是否免密；Windows 看当前会话是否管理员。
- 端口：Linux 用 `ss -ltnp`，Windows 用 `Get-NetTCPConnection -State Listen`；确认占用进程再决定换端口还是结束。
- 服务：Linux 用 `systemctl status <unit>`、`journalctl -u <unit> -n 50`；Windows 用 `Get-Service`。
- 代理与环境变量：`env | grep -i proxy`、`echo $PATH`；Windows 用 `$env:HTTP_PROXY`、`$env:PATH`。
- 一次只改一个变量，改完立即验证，避免多个改动叠在一起无法归因。

## 边界

- 只做分诊与通用修复；子系统细节以对应系统技能为准，子系统清单不在这里维护。
- 不改项目文件、业务配置或其它 Agent 的用户配置。
- 不自动改系统区域设置、注册表或重启机器。
