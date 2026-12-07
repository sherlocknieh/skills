---
name: linux-bluetooth
description: Linux 蓝牙排障：修复 Windows/Linux 双系统之间同一设备的配对冲突（经典蓝牙 LinkKey、BLE LTK/IRK/EDIV/Rand），以及让蓝牙耳机固定走 A2DP 高保真并彻底禁用 HFP/HSP 免提。适用于每次切换系统都要重新配对、Windows 用过之后 Linux 连不上或报 Permission denied/br-connection-canceled、耳机音质差变单声道、默认连成免提。关键词：蓝牙、双系统、配对、LinkKey、LTK、IRK、BLE、手柄、耳机、bluetoothctl、btmon、BTHPORT、A2DP、HFP、HSP、免提、WirePlumber、bluez5.roles。
---

# Linux 蓝牙排障

| 现象 | 读哪个 |
| --- | --- |
| 双系统切换后设备要重新配对，或 Windows 用过之后 Linux 连不上 | [`references/dual-boot/dual-boot.md`](references/dual-boot/dual-boot.md) |
| 耳机默认走免提/单声道，要强制 A2DP 并禁用 HFP | [`references/a2dp/a2dp.md`](references/a2dp/a2dp.md) |

## 共用前置

- 先确认设备类型：经典蓝牙（耳机/鼠标，LinkKey）与 BLE（手柄等，LTK/IRK）的密钥位置不同，按 dual-boot 参考里的分流处理。
- 改 `/var/lib/bluetooth` 下的文件要 root，改前备份；先收集 `bluetoothctl` 状态与 `btmon` 日志再动手。
- 改完重启蓝牙服务或重新配对后再验证；不要把密钥同步和 profile 调整混在同一轮。

## 边界

- 只处理本机已配对设备的连接与 profile，不涉及硬件兼容性结论。
- 需要跨系统读取密钥时先说明要挂载/进入哪个系统，由用户确认后再操作。
