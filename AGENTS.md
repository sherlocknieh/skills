# skills 仓库的 Agent 规则

本仓库是 Agent 技能集合，不是业务代码项目。

## 验证

```bash
bash global-skills/doc-rules/scripts/check-docs.sh "$PWD"
bash -n global-skills/auto-init/scripts/install-agents.sh
bash -n global-skills/auto-init/scripts/selfcheck.sh
bash -n global-skills/project-init/scripts/ensure-copilot-link.sh
bash global-skills/auto-init/scripts/install-agents.sh --list
bash global-skills/auto-init/scripts/selfcheck.sh
bash global-skills/project-init/link-skills.sh --list
```

`check-docs.sh` 要求 0 错误；改软链或安装逻辑后用 `--list` 或 `readlink -f` 确认仍指向本仓库。

## 自动提交

- 仅 git 仓库；每轮改动后弹窗询问是否提交。
- 提交前确认没有会话外改动，有则先问（仅本轮 / 一起 / 分批）；仓库无发布脚本，确认后直接 `git commit`。
