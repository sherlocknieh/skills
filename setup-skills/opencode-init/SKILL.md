---
name: opencode-init
description: 初始化用户级 OpenCode 配置：开启 TUI 图片预览、登记 MCP 服务器，并按需接续其他 OpenCode 技能。适用于新装 OpenCode、补 MCP 或调整用户设置时。关键词：opencode-init、OpenCode、cli.json、opencode.json、MCP、图片预览。
metadata:
  types: [setup]
---

# opencode-init

非常驻；只改 `~/.config/opencode` 的用户级配置，不动项目文件。动手前先备份该目录，`service.json` 除外：它含认证 token，不进仓库、不要备份。

## 1. TUI 图片预览

在 `~/.config/opencode/cli.json` 中添加：

```json
{
  "$schema": "https://opencode.ai/v2/cli.json",
  "prompt": {
    "imagePreview": true
  }
}
```

## 2. MCP 服务器

在 `~/.config/opencode/opencode.json` 中登记：`dida365` 走远程 URL，`browse` 调用本机可执行文件的 MCP 模式。先装好对应扩展，路径按实际位置调整：

```json
{
  "mcp": {
    "servers": {
      "dida365": {
        "type": "remote",
        "url": "https://mcp.dida365.com"
      },
      "browse": {
        "type": "local",
        "command": ["/home/who/.local/bin/browse", "mcp"],
        "environment": {
          "OPENCODE_BROWSER_RUNTIME": "auto-update"
        }
      }
    }
  }
}
```

`service.json` 由后台服务首次启动时自动生成，丢失后重启服务会重建。

## 3. 可选技能

问用户是否继续执行 OpenCode 相关技能（如 `opencode-askpass`、`opencode-service`），只读用户选中的那一个。
