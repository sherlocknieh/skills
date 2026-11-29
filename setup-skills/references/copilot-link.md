# Copilot 项目指令链接

Copilot 会读 `AGENTS.md`，但不保证最先加载；`.github/copilot-instructions.md` 保证最先注入。为它建指向项目 `AGENTS.md` 的符号链接，不复制正文。

```bash
mkdir -p .github
ln -sfn ../AGENTS.md .github/copilot-instructions.md
readlink .github/copilot-instructions.md   # 应为 ../AGENTS.md
```

- 用相对链接，仓库移动或重新 clone 后仍有效。
- 已有指向 `AGENTS.md` 的链接：跳过。
- 已有实体文件：内容与 `AGENTS.md` 相同就替换成链接；不同则先 `cp` 到 `.github/copilot-instructions.md.bak.<日期>` 再替换，并在报告里写出备份路径。
- 只处理 `.github/copilot-instructions.md`，不要动 `*.instructions.md` 等模块化指令。
