# skills 仓库的 Agent 规则

本仓库是 Agent 技能集合，不是业务代码项目。

## 验证

```bash
bash global-skills/writing-rules/scripts/check-docs.sh "$PWD"   # 文档规范，要求 0 错误
git ls-files '*.sh' | xargs -r -n1 bash -n                  # 全部脚本语法
bash global-skills/auto-init/scripts/selfcheck.sh           # 全局链接与 Agent 状态
```

`check-docs.sh` 只要求 0 错误，警告逐条判断；改软链或安装逻辑后看 `selfcheck.sh` 的「全局技能」段，或用 `readlink -f ~/.agents/skills/global-skills` 确认指向本仓库。

## 自动提交

- 仅 git 仓库；每轮改动后弹窗询问是否提交。
- 提交前确认没有会话外改动，有则先问（仅本轮 / 一起 / 分批）；仓库无发布脚本，确认后直接 `git commit`。
