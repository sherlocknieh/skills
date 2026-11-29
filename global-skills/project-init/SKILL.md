---
name: project-init
description: 用户手动触发的初始化入口：用户点名 project-init，或明确说「初始化项目 / 新建项目 / 切换项目类型 / 重建项目链接」，或要求安装全局技能、安装/修复全局 AGENTS.md、修链时才使用。不做问候自检、工作类型识别、按需加载提议或提交前检查，这些由常驻 auto-init 负责。关键词：project-init、初始化项目、新建项目、初始化、切换项目类型、重建项目链接、项目技能、全局技能、全局 AGENTS.md、全局提示词、修链、链接安装、复制安装、目录判定、特殊目录。
---

# project-init

用户手动触发的初始化入口。只在用户明确要求时执行；会话开场、招呼、普通任务里的自动识别与按需加载由常驻的 [`auto-init`](../auto-init/SKILL.md) 负责，本技能不主动弹窗、不代做探测。

正文只放路由与共用前置；具体流程在对应的 reference 里。一次只读一个，不要整组读完，也不要凭记忆补流程。

## 手动触发判据

命中任一条才进入本技能：

- 用户点名 `project-init`
- 用户说「初始化项目」「新建项目」「切换项目类型」「重建项目链接」
- 用户明确要求安装/修复全局常驻技能，或安装/修复全局 `AGENTS.md`
- `auto-init` 检测后用户选择「现在初始化」，转交本技能

其余情况不要自行执行项目初始化；需要判断目录或按需加载时回 [`auto-init`](../auto-init/SKILL.md)。

## 意图路由

| 用户要做的事 | 读哪个 |
| --- | --- |
| 初始化项目、切换项目类型、重建项目链接 | [`references/project-setup.md`](references/project-setup.md) |
| 不确定先做哪一步；安装 / 修复 / 卸载全局 `AGENTS.md` | [`references/init-routing.md`](references/init-routing.md) |
| 安装 / 修复全局常驻技能（换机器、换 Agent、仓库搬家） | [`references/global-install.md`](references/global-install.md) |
| 判断当前目录能不能初始化 | [`../auto-init/references/path-safety.md`](../auto-init/references/path-safety.md) |

意图不明确时先问一句，不要同时读多个 reference；一次任务只读一个。

## 定位源仓库

本技能位于仓库 `global-skills/project-init/`；全局安装时 `~/.agents/skills/global-skills` 是整个目录的符号链接，`readlink -f` 会解析回仓库：

```bash
PROJECT_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/project-init/SKILL.md 2>/dev/null || echo "$PWD/global-skills/project-init/SKILL.md")")
REPO_ROOT=$(dirname "$(dirname "$PROJECT_INIT")")
test -f "$REPO_ROOT/global-skills/project-init/link-skills.sh" && echo "$REPO_ROOT"
```

路径对不上时问用户仓库位置，不要猜；定位不到就跳过依赖仓库的操作。

## 共用前置：目录角色

先判启动目录，再走路由；特殊目录不做项目初始化：

| 角色 | 判定 | 处理 |
| --- | --- | --- |
| 技能源仓库 | 同时有 `AGENTS.md` 与 `global-skills/project-init/link-skills.sh` | 只维护/提交，不初始化 |
| 项目仓库 | `git -C <dir> rev-parse --show-toplevel` 成功 | 正常初始化 |
| 用户特殊目录 | `$HOME` 本身、`~/.config`、`~/.local`、`~/.cache`、`~/.agents`、XDG 用户目录 | 改用临时加载 |
| 系统目录 | `/etc`、`/usr`、`/opt` 等 | 不初始化，按系统技能处理 |

从子目录启动时先上溯到 git 根。判定不了或准备初始化时读 [`../auto-init/references/path-safety.md`](../auto-init/references/path-safety.md)；`link-skills.sh` 会拒写特殊目录，不要用 `--force` 绕过用户未明确要求的限制。

## 边界

- 自动检测、工作类型识别、按需加载与提交前检查由 `auto-init` 负责，本技能不重复。
- 一次性初始化技能（`agents-init` / `dev-init` / `frontend-init` / `system-init` / `opencode-init`）放 `setup-skills/`，不常驻、不装进 `~/.agents/skills`。
- `global-skills/` 只放常驻技能，当前只有 `auto-init` 与本技能。
- 只报告本次真实发生的事，不预告未执行的动作。
