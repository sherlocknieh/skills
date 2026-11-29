# Copilot 项目指令链接

Copilot 会读 `AGENTS.md`，但不保证最先加载；`.github/copilot-instructions.md` 保证最先注入。为它建指向项目 `AGENTS.md` 的相对符号链接，不复制正文。

链接与忽略规则统一由 `global-skills/project-init/scripts/ensure-copilot-link.sh` 处理。脚本幂等：已就位直接结束；实体文件先备份成 `.bak.<日期>` 再替换；自动补 `.gitignore`、`git rm --cached`，最后校验指向；拒绝系统目录与用户特殊目录。

```bash
~/.agents/skills/global-skills/project-init/scripts/ensure-copilot-link.sh [--dry-run] [目录]
```

## 自检恢复

仅当会话是 VS Code Copilot（`AI_AGENT` 同时含 `copilot` 与 `vscode`）时执行；其他 Agent 跳过，不检查、不写文件。

- `AGENTS.md` 缺失：不建链接，报告后交给用户。
- 链接缺失或指向错误：运行上面的脚本，报告里转述脚本输出（含备份路径）。
- 只处理 `.github/copilot-instructions.md`，不要动 `*.instructions.md` 等模块化指令。
