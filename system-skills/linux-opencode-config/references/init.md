# OpenCode 用户配置初始化

只改 `~/.config/opencode` 的用户级配置，不动项目文件。动手前先备份该目录，`service.json` 除外：它含认证 token，不进仓库、不要备份。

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
        "command": ["<家目录>/.local/bin/browse", "mcp"],
        "environment": {
          "OPENCODE_BROWSER_RUNTIME": "auto-update"
        }
      }
    }
  }
}
```

`service.json` 由后台服务首次启动时自动生成，丢失后重启服务会重建。

## 3. 后续步骤

问用户是否继续处理相关配置（密码弹框见 [`askpass.md`](./askpass.md)，后台服务见 [`service.md`](./service.md)），只读用户选中的那一份。
