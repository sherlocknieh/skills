# Copilot 项目指令链接

Copilot 会读 `AGENTS.md`，但不保证最先加载；`.github/copilot-instructions.md` 保证最先注入。为它建指向项目 `AGENTS.md` 的相对符号链接，不复制正文。

链接只在本机存在，不入库。建链接时同时写 `.gitignore`，已入库的先移出索引（保留文件）：

```bash
mkdir -p .github
ln -sfn ../AGENTS.md .github/copilot-instructions.md
readlink .github/copilot-instructions.md   # 应为 ../AGENTS.md

if ! grep -qxF '.github/copilot-instructions.md' .gitignore 2>/dev/null; then
  [[ -s .gitignore ]] && printf '\n' >> .gitignore
  printf '# Copilot 本地链接，不入库\n.github/copilot-instructions.md\n' >> .gitignore
fi
if git rev-parse --git-dir >/dev/null 2>&1; then
  git rm --cached --ignore-unmatch .github/copilot-instructions.md >/dev/null
fi
```

## 自检恢复

仅当会话是 VS Code Copilot（`AI_AGENT` 同时含 `copilot` 与 `vscode`）时执行；其他 Agent 跳过，不检查、不写文件。

```bash
agent=${AI_AGENT:-}
agent=${agent,,}
if [[ $agent == *copilot*vscode* || $agent == *vscode*copilot* ]] && [[ -e AGENTS.md ]]; then
  if [[ ! -e .github/copilot-instructions.md && ! -L .github/copilot-instructions.md ]] \
    || [[ -L .github/copilot-instructions.md && $(readlink .github/copilot-instructions.md) != ../AGENTS.md ]]; then
    mkdir -p .github
    ln -sfn ../AGENTS.md .github/copilot-instructions.md
  fi
  readlink .github/copilot-instructions.md   # 应为 ../AGENTS.md
fi
```

- 自检只补缺失或指向错误的链接；已是实体文件时不覆盖，报告后交给用户。
- 已有实体文件：内容与 `AGENTS.md` 相同就替换成链接；不同则先 `cp` 到 `.github/copilot-instructions.md.bak.<日期>` 再替换，并在报告里写出备份路径。
- 只处理 `.github/copilot-instructions.md`，不要动 `*.instructions.md` 等模块化指令。
