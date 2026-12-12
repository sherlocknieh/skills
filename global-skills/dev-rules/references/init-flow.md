# 初始化编排

适用：用户确认初始化项目、切换项目类型、重建项目链接，或从子目录启动需要项目根。全局安装见 [`install.md`](install.md)。

## 何时执行

- 新项目或首次接入 AI，需要决定项目加载哪些技能
- 项目类型变化，需要增删项目技能
- 项目缺 `AGENTS.md`、`.github/copilot-instructions.md`，或 `.agents/skills/` 缺失、链接失效
- 用户点名 `dev-rules` 或明确要求初始化

会话中首次出现领域任务的按需加载见 [`loading.md`](loading.md)，不在本流程。能正常工作时不要执行；流程幂等。

## 前置

仓库根必须同时有 `GLOBAL.md` 与 `global-skills/`。对不上就停下，让用户把仓库 clone 到固定目录（如 `~/Projects/skills`），再把 `global-skills` 整目录链到 `~/.agents/skills/global-skills`。

## 1 目录角色与项目根

角色判定与写入边界全部以 [`safety.md`](safety.md) 为准，这里只解析项目根：

```bash
TARGET=$(git -C "${START_DIR:-$PWD}" rev-parse --show-toplevel 2>/dev/null \
  || realpath -m -- "${START_DIR:-$PWD}")
printf '目标项目根: %s\n' "$TARGET"
```

- 命中系统目录、用户特殊目录、一次性任务目录、非项目目录 → 停下，改用临时加载，不写任何项目文件
- 从子目录启动 → 用上面解析出的 `$TARGET`，项目文件写仓库根，不写 `$PWD`
- 写入前按 `safety.md` 自查；命中的目录直接停下，不建链接
- 已有链接保留不动：只补缺、改错指向，遇同名实体目录先问用户，不删除

## 2 现有内容

```bash
ls -la "$TARGET/.agents/skills" 2>/dev/null
```

- 已有链接保留不动：脚本只补缺、改错指向，遇同名实体目录跳过而不是删除
- 项目从子目录启动 Agent 时，`.agents/skills` 仍放在仓库根

## 3 询问场景

用提问工具让用户选，不要自行猜测。可多选，也可补单个技能。按项目当前主要做什么选：

| 场景 | 简要说明 |
| --- | --- |
| `dev` 软件开发 | 写代码、修 bug、用户脚本开发：调试、复盘、交接、脚本工程；代码与注释规范由常驻 `writing-rules` 覆盖 |
| `system` 系统管理 | Linux 桌面与硬件排障：Fedora、GNOME、蓝牙、输入法、远程桌面，以及 OpenCode 自身配置 |
| `learn` 学习 | 以理解概念、跟学技能为主：系统讲解、资料调研、要求重讲、追问式压测 |
| `other` 内容创作 / 其他 | 视频、PDF、文档等产出型工作；都不贴切时选，不装默认技能，按名补装所需技能 |

- 用户拿不准时，按项目实际内容给一项推荐并说明理由，不要一次列出全部场景让用户做选择题
- 选「其他」时只问要补哪些具体技能；没给技能名就说明 other 不装默认技能

## 4 安装场景技能

在 `$TARGET` 执行。默认目标 `$TARGET/.agents/skills`；从子目录启动时先 `cd "$TARGET"`。

场景技能取该场景对应目录：`system` → `system-skills/`、`learn` → `learning-skills/`、`other` → `other-skills/`；`dev` 不开分组目录，开发规则由全局常驻的 `dev-rules` 覆盖，不再装项目技能（仓库有 `dev-skills/` 时才按名补装）。逐个按 [`install.md`](install.md) 建链接到 `.agents/skills/<技能名>`；需要固定版本时改为复制目录。

- 默认建链接，仓库更新自动生效；复制成项目副本后需手工同步
- 用户特殊目录与系统目录不写；被拒说明该目录不该初始化
- `other` 不装默认技能，必须点名；`global` 常驻技能（`dev-rules`、`writing-rules`、`system-fix`）不装进项目
- 目标同名实体目录不会被覆盖：先和用户确认其中内容，再决定是否备份移走
- 安装后逐个确认 `.agents/skills/<name>/SKILL.md` 可读

`.agents/skills/` 必须被 git 忽略；未命中时追加一行，已有更宽规则时不重复：

```bash
git check-ignore -q .agents/skills/ || printf '\n.agents/skills/\n' >> .gitignore
```

移除不再需要的技能，确认是链接且指向本仓库后再删：

```bash
readlink -f .agents/skills/<name>
rm .agents/skills/<name>
```

## 5 提示词与 init 子步骤

- 建 `AGENTS.md`、补三条固定约定、建 Copilot 链接 → [`project-agents.md`](project-agents.md)
- 选中 `dev` → [`dev-init.md`](dev-init.md) 复制模板并维护项目文档
- 选中 `system` → [`system-init.md`](system-init.md) 补「系统环境」章节
- 选中 `dev` 且是前端项目 → 按 [`../SKILL.md`](../SKILL.md)「前端工程」读 [`frontend/web.md`](frontend/web.md)，只补缺失配置；用户脚本项目按其中的 `userscript/` 路由处理
- 目标包含 OpenCode 配置 → 读项目 `.agents/skills/linux-opencode-config/`；配置目录本身不建项目

执行顺序：`dev-init` 先建结构，前端工程规范只补配置，`system-init` 最后补环境章节，不重写已有内容。init 技能只建文档骨架，不写业务代码；失败不回滚已建链接，报告原因与下一步。

## 6 校验

只报告本次真实发生的事：新建、替换、跳过、因实体文件冲突未处理的各是哪些。

```bash
ls -la .agents/skills
git check-ignore -q .agents/skills/ && echo '已忽略'
grep -n '^## 自动记录\|^## 自动提交\|会话外改动' AGENTS.md   # 必须命中三行
```

链接应指向 `$REPO_ROOT/<分组>/<name>`；复制安装不是链接，确认目录内有 `SKILL.md` 即可。Copilot 链接的校验见 [`project-agents.md`](project-agents.md)。

## 边界

- 本流程不改 `AGENTS.md` 已有正文，只补三条固定约定；`dev` 场景的正文由 `dev-init` 负责
- 不代做全局安装，不代做按需加载探测
- 用户明确说只要「装技能链接」时，跳过第 5 步并写明
- 失败不回滚已建好的链接；报告原因与下一步
