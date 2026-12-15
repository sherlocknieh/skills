# 目录角色与写入边界

先判目录角色：只有项目仓库可做项目初始化，其余目录只产出本次任务文件。

## 判定顺序

- 系统目录（`/`、`/etc`、`/usr`、`/opt`、`/boot`、`/sys`、`/proc`、`/dev`、`/run`）→ 转 system 技能，`sudo -A`，不做项目初始化。
- `$HOME` 本身或 `$HOME` 下点目录（含其中的 git 仓库）→ 按配置目录处理，改前备份，不初始化。
- 桌面、下载、文档（读 `~/.config/user-dirs.dirs`，缺项回退 `Desktop` / `Downloads` / `Documents` 及 `桌面` / `下载` / `文档`）→ 一次性任务，不初始化，其中的 git 仓库也一样。
- 其他 git 仓库 → 项目仓库，文件写到仓库根；非仓库目录 → 只产出本次任务文件。

Copilot 缺 `.github/copilot-instructions.md` 时，只对项目仓库弹窗确认后按 `skills-manager` 的 [`project-agents.md`](../../skills-manager/references/project-agents.md) 补链接；其他目录只提示。

## 从子目录启动

项目文件一律写仓库根：

```bash
TARGET=$(git -C "${START_DIR:-$PWD}" rev-parse --show-toplevel 2>/dev/null \
  || realpath -m -- "${START_DIR:-$PWD}")
```

确认后 `cd "$TARGET"`。

## 报告

命中特殊目录或一次性任务目录时只报告一句，不弹初始化选项：

> 当前目录是 <角色>，不按项目初始化；本次不写任何项目文件。

用户明确要求时才处理用户特殊目录，先说明风险；系统目录始终拒绝。
