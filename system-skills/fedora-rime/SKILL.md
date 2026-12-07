---
name: fedora-rime
description: Fedora（GNOME/Wayland）上的 ibus-rime + 雾凇拼音：安装、启用、外观与输入方案配置，以及用户词典「记忆模型」的敏感词屏蔽、词频衰减、权重写回与记忆清理。适用于新装输入法、换机器、配置 rime-ice、输入法老冒出某些词、要清理记忆或加屏蔽词。关键词：ibus-rime、雾凇、rime-ice、输入法、GNOME、输入源、方案、皮肤、词频、用户词典、记忆模型、屏蔽词、敏感词、rime-hide、rime-memory、清空记忆、词库。
---

# Fedora Rime 输入法

| 要做的事 | 读哪个 |
| --- | --- |
| 安装/启用 ibus-rime 与雾凇拼音、调外观与方案 | [`references/ibus-rime/ibus-rime.md`](references/ibus-rime/ibus-rime.md) |
| 屏蔽敏感词、清理记忆、调词频衰减 | [`references/privacy-memory/privacy-memory.md`](references/privacy-memory/privacy-memory.md) |

## 共用前置

- 先确认用的是 ibus-rime（不是 fcitx5-rime）；改 `~/.config/ibus/rime/` 或用户目录下的 rime-ice 配置前先备份。
- 改完必须重新部署（Deploy）或重启 ibus 才生效；记忆清理只动用户词典，不改方案源文件。
- 需要 root 时按 `linux-opencode-config` 的提权规则走 askpass。

## 边界

- 只处理 ibus-rime 与雾凇拼音，不迁移其他输入法框架的用户词库。
- 记忆模型的参数改动要说明预期效果与观察期，不一次调多个维度。
