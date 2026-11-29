# 项目初始化编排

本文件是 `project-init` 的详细流程，用户手动触发，或 Copilot 会话缺项目指令链接时由 `auto-init` 自动转入补建；只在用户要求初始化项目、切换项目类型或重建项目链接时读取。仓库根按 [`../SKILL.md`](../SKILL.md)「定位源仓库」解析，通常已拿到 `$REPO_ROOT`。

职责：初始化项目范围内的技能与提示词。

- **项目技能**：按项目场景调用本技能的 `link-skills.sh`，把本仓库的技能链接或复制到 `<project>/.agents/skills/`。
- **项目提示词**：`<project>/AGENTS.md` 缺失时，`dev` 场景由 `dev-init` 原样复制 `AGENTS-example.md`（保留占位符作为弹窗入口），其他场景建最小骨架；已有则只补缺失的「自动提交」小节；并建 `.github/copilot-instructions.md` 指向它的符号链接。

技能默认建链接，不复制内容；需要固定版本或在项目内修改技能时才用 `--copy` 复制。仓库更新后链接自动生效。项目 `AGENTS.md` 只在缺失时建一次，本流程不改已有正文，只补「自动提交」约定；`dev` 场景的正文由 `dev-init` 复制模板后逐步弹窗补齐。

全局常驻技能由 `project-init` 的 [`global-install.md`](global-install.md) 处理；全局 `GLOBAL-AGENTS.md` 由 `auto-init` 的 [`../../auto-init/references/install-global.md`](../../auto-init/references/install-global.md) 管理。本流程只处理项目级技能与 `AGENTS.md`。

分工：显式初始化、切换场景、重建链接由手动触发的 `project-init` 转入本流程执行；会话中按需识别工作类型并提议加载由 `auto-init` 的 [`../../auto-init/references/skill-loading.md`](../../auto-init/references/skill-loading.md) 负责。本流程只在用户明确要初始化时执行，不代做按需探测；唯 Copilot 会话缺 `.github/copilot-instructions.md` 时由 `auto-init` 自动转入，只执行第 7 步的链接补建。

## 何时执行

- 新项目或首次接入 AI，需要决定项目应加载哪些技能
- 项目类型变化，需要增删项目技能
- 全局 `GLOBAL-AGENTS.md` 缺失或链接失效时，先转 `auto-init` 的 [`../../auto-init/references/install-global.md`](../../auto-init/references/install-global.md)，不要用本流程补装
- 项目缺少 `AGENTS.md` 或 `.github/copilot-instructions.md`
- Copilot 会话检测到 `.github/copilot-instructions.md` 缺失或指向错误（由 `auto-init` 自动转入，无需用户确认）
- 项目里 `.agents/skills/` 缺失、链接失效或指向旧路径
- 用户说「提交」且项目未初始化时，先由 `auto-init` 的 [`../../auto-init/references/submit-check.md`](../../auto-init/references/submit-check.md) 判断并弹窗确认

会话中首次出现领域任务的按需加载提议由 `auto-init` 的 [`../../auto-init/references/skill-loading.md`](../../auto-init/references/skill-loading.md) 负责，不要用本流程代做。

已经能正常工作时不要执行，也不必每次会话都检查。本流程是幂等的，但没必要每次会话都跑。

## 1. 前置条件

「提交」的判断、弹窗与 skills 仓库特例都在 `auto-init` 的 [`../../auto-init/references/submit-check.md`](../../auto-init/references/submit-check.md)；本流程只在用户同意初始化后接管，Copilot 链接的自动补建直接接管。

仓库根目录必须同时有 `GLOBAL-AGENTS.md` 和 `global-skills/project-init/link-skills.sh`。两者都对不上时停下，告诉用户把本仓库 clone 到任意固定目录（如 `~/Projects/skills`），再把 `global-skills` 整目录链到 `~/.agents/skills/global-skills`。

## 2. 项目范围与职责边界

本流程只处理当前项目。用户要安装全局常驻技能时，读 [`global-install.md`](global-install.md)；需要安装或修复全局 `GLOBAL-AGENTS.md` 时，转 `auto-init` 的 [`../../auto-init/references/install-global.md`](../../auto-init/references/install-global.md)。不要在本流程里代做全局安装。

## 3. 项目技能安装入口

项目技能的场景选择与项目初始化由本流程编排；实际链接或复制通过本流程的脚本完成：

```bash
PROJECT_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/project-init/SKILL.md)")
"$PROJECT_INIT/link-skills.sh" --scenario dev
```

目标默认为当前项目的 `.agents/skills`；脚本会拒绝 `$HOME`、XDG 配置目录、系统目录与源仓库内部，特殊目录请改用临时加载。`global` 场景只能单独使用，全局场景与 `~/.agents/skills/global-skills` 由 [`global-install.md`](global-install.md) 单独管理。

## 4. 确认目标项目

### 4.1 目录角色

先判定当前目录，再确认场景；特殊目录不初始化，详见 [`../../auto-init/references/path-safety.md`](../../auto-init/references/path-safety.md)。

```bash
TARGET=$(realpath -m -- "${START_DIR:-$PWD}")
if git -C "$TARGET" rev-parse --show-toplevel >/dev/null 2>&1; then
  TARGET=$(git -C "$TARGET" rev-parse --show-toplevel)
fi
printf '目标项目根: %s\n' "$TARGET"
```

- 技能源仓库（含 `global-skills/project-init/link-skills.sh`）→ 跳过第 3、5、6 步；只补自身 `AGENTS.md` 与 Copilot 链接（第 7、9 步），不建 `.agents/skills/`、不改根 `GLOBAL-AGENTS.md`。
- `$HOME` 本身、`~/.config`、`~/.local`、`~/.cache`、`~/.agents/skills`、XDG 用户目录、`/etc`、`/usr`、`/opt` → 停，建议改用临时加载；不写任何项目文件。
- 从子目录启动 → 用上面解析出的 `$TARGET`，项目文件写仓库根，不写到 `$PWD`。
- 都不是 → 按非项目目录处理，不建 `.agents/`，只能临时加载。

脚本会二次校验；被拒时不要自行加 `--force`，除非用户明确要求在该目录初始化。

### 4.2 现有内容

- 在 `$TARGET` 执行；项目场景的链接目标默认为 `$TARGET/.agents/skills`（不在根目录时传 `--dest "$TARGET/.agents/skills"`）
- 先看现有内容：`ls -la "$TARGET/.agents/skills" 2>/dev/null`
- 已有链接保留不动，脚本只补缺、改错指向，遇到同名实体目录会跳过而不是删除
- 若项目实际从子目录启动 Agent，确认 `.agents/skills` 应放在仓库根目录

## 5. 询问场景

用提问工具让用户选择，不要自行猜测。可多选，也可以补充单个技能。按项目当前主要做什么来选：

| 场景 | 简要说明 |
| --- | --- |
| `dev` 软件开发 | 写代码、修 bug、做用户脚本的流程技能：代码规范、调试、复盘、向导、交接；初始化技能在 `setup-skills/`，按需临时读取，不装进项目 |
| `system` 系统管理 | Linux 桌面与硬件排障：Fedora、GNOME、蓝牙、输入法、远程桌面，以及 OpenCode 自身配置 |
| `learn` 学习 | 以理解概念、跟学一项技能为主：系统讲解、资料调研、要求重讲、追问式压测 |
| `create` 内容创作 | 视频、PDF、文档等产出型工作：视频制作、PDF 书签整理、资料调研、写作规范 |
| `other` 其他 | 以上都不贴切时选，不装默认技能；按名补装项目需要的技能，如 `other diagnosing-bugs` |

需要看每个场景包含哪些技能时，运行（命令自带源路径解析，不依赖上一条命令的变量）：

```bash
PROJECT_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/project-init/SKILL.md)")
"$PROJECT_INIT/link-skills.sh" --list
```

用户拿不准时，按项目实际内容给一项推荐，说明理由，再让用户确认。用户选择「其他」时，只问要补哪些具体技能；没给技能名就说明 other 不装默认技能，让用户补。

选中 `dev` 或 `system` 时，安装后会在第 8 节接续执行 `dev-init` / `system-init`；若本次目标包含 OpenCode 配置，再按需执行 `opencode-init`。用户不需要时当场确认跳过。

## 6. 安装

在 `$TARGET` 执行；从子目录启动时先 `cd "$TARGET"`，或给脚本追加 `--dest "$TARGET/.agents/skills"`。

```bash
cd "$TARGET"
PROJECT_INIT=$(dirname "$(readlink -f ~/.agents/skills/global-skills/project-init/SKILL.md)")
"$PROJECT_INIT/link-skills.sh" --scenario dev
# 多选：--scenario dev --scenario learn
# 复制安装（目标已有同名目录时跳过）：--scenario dev --copy
# 场景外补充：--scenario other diagnosing-bugs
```

- `--dest` 只在不能 `cd` 到项目根时用
- `--dry-run` 先看将执行的动作
- `--force` 只在用户明确要求于用户特殊目录（家目录、XDG 用户目录）初始化时用；系统目录与源仓库内部始终拒绝，加 `--force` 也无效
- 默认用绝对路径建链接；不要改成相对路径，否则仓库移动后会断
- `--copy` 复制成项目自有副本，可修改、可提交；目标已存在（含符号链接）时跳过，不覆盖。复制后仓库更新不会同步，需要更新时先备份项目内改动，再删目录重新复制
- 目标同名实体目录不会被覆盖；先和用户确认其中内容，再决定是否备份移走
- `other` 不装默认技能，必须跟技能名；只给 `--scenario other` 会报错退出
- `global` 只能单独使用，不能和项目场景或具体技能混用

安装后每个技能应满足 `.agents/skills/<name>/SKILL.md` 可读。

不再需要的技能，确认是符号链接且指向本仓库后再删：

```bash
readlink -f .agents/skills/<name>
rm .agents/skills/<name>
```

不要删仓库里的技能目录，也不要删别处的同名链接。

## 7. 建项目 AGENTS.md 与 Copilot 链接

在 `$TARGET` 执行。先确定 `AGENTS.md`，再建链接；已有 `AGENTS.md` 不覆盖。

`AGENTS.md` 缺失时按场景处理：

- `dev` 场景：本步不建文件、也不建 Copilot 链接，第 8 步 `dev-init` 会原样复制模板并建链接。提前建会留下指向不存在文件的悬空链接。
- 其他场景：建下面的最小骨架，再建链接。

```bash
# 第 5 步确认的场景，多个用空格分隔，如 "dev learn"
SCENARIOS="dev"

if [[ ! -e AGENTS.md && ! -L AGENTS.md ]] && [[ " $SCENARIOS " != *" dev "* ]]; then
  cat > AGENTS.md <<'EOF'
# <项目名>

<一句话：项目是什么、主要技术栈>

## 文档地图

| 要知道什么 | 去哪里 |
| --- | --- |
| 目录与文件职责 | 待补充 |

## 开工流程

1. 定位：按文档地图找承载文件，不改无关文件。
2. 实现：取最小完整集，能改现有代码就不新增实体。
3. 验证：跑本项目的构建 / 测试命令，如实报告结果。
4. 记录：重要结论写回本文件或 `docs/`。

## 自动提交

- 仅 git 仓库适用；当前目录不是 git 仓库时跳过提交询问。
- 每轮改动完成后弹窗询问是否提交。
- 提交前确认会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。
- 仓库有发布脚本时走发布脚本，不先单独 `git commit`。
EOF
fi

# 已有 AGENTS.md：只补缺失的「自动提交」小节（dev 模板自带该章节）
if [[ -e AGENTS.md ]] && ! grep -q '^## 自动提交' AGENTS.md; then
  printf '\n## 自动提交\n\n- 仅 git 仓库适用；当前目录不是 git 仓库时跳过提交询问。\n- 每轮改动完成后弹窗询问是否提交。\n- 提交前确认会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。\n- 仓库有发布脚本时走发布脚本，不先单独 `git commit`。\n' >> AGENTS.md
fi

# 文件已存在才建链接，避免 dev 场景留下悬空链接
if [[ -e AGENTS.md || -L AGENTS.md ]]; then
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
fi
```

- 占位符（`<项目名>`、`<一句话…>`、模板里的 `<...>` / `[待定]`）原样保留，它们是后续会话弹窗提问的触发点；不要预填，也不要为了"完整"删掉。
- 已有 `AGENTS.md` 时本步不改正文；选中 `dev` 时第 8 步执行 `dev-init`：先备份成 `docs/AGENTS-legacy.md`，再用模板替换，从备份剔掉已进新版的条目，最后询问用户自动合并还是手动合并。
- 「自动提交」小节是项目的固定约定，不是可选章节：骨架与 dev 模板都自带；已有 `AGENTS.md` 缺它时追加到末尾，已有则跳过（`grep -q '^## 自动提交'`）。
- `AGENTS.md` 是符号链接时，追加到它指向的文件，不要替换链接本身。
- `.github/copilot-instructions.md` 是 Copilot 项目指令的优先注入入口；用相对符号链接让它指向 `AGENTS.md`，避免重复维护指令正文。用户问起这个文件是什么时，再说明它是 Copilot 用来优先读取项目指令的入口，以及链接到 `AGENTS.md` 的作用。
- 链接不入库：`.gitignore` 加该路径，已入库的用 `git rm --cached` 移出；仅 VS Code Copilot 会话按 [`copilot-link.md`](../../../setup-skills/references/copilot-link.md) 自检恢复，其他 Agent 跳过。
- dev 场景的链接由 `dev-init` 建；若用户跳过 `dev-init`，本步结束时 `AGENTS.md` 与链接都未创建，报告里要写明。
- 已有指向 `AGENTS.md` 的链接：跳过。`auto-init` 自动转入时只做本节链接补建；`AGENTS.md` 缺失则停下说明项目尚未初始化，不自行选场景。
- 已有实体文件：内容与 `AGENTS.md` 相同就替换成链接；不同则先 `cp` 到 `.github/copilot-instructions.md.bak.<日期>` 再替换，并在报告里写出备份路径。
- 只处理 `.github/copilot-instructions.md`，不要动 `*.instructions.md` 等模块化指令。
- 用户明确说只要「装技能链接」时跳过本节，并在报告里写明跳过。

## 8. 按场景执行 init 技能

技能链接完成后，按本次选中的场景与项目目标接续执行对应的 init 技能，不要只装链接就结束：

| 触发条件 | init 技能 | 作用 |
| --- | --- | --- |
| 选中 `dev` | `dev-init` | 复制 `AGENTS-example.md` 为 `AGENTS.md`（占位符保留）；已有文件先备份到 `docs/AGENTS-legacy.md` 再替换，去重后询问合并方式 |
| 选中 `dev` 且项目是前端项目 | `frontend-init` | 补齐前端工程默认配置（Vite `server.open`、scripts、目录、lint/format、测试） |
| 选中 `dev` 且项目是用户脚本 | `userscript-dev` | 按用户脚本骨架检查目录分层、版本与发布、CSP 调试路径，不做前端工程默认值 |
| 选中 `system` | `system-init` | 探测系统环境，写入或补齐 `AGENTS.md` 的系统环境章节 |
| 本次目标包含 OpenCode 配置 | `opencode-init` | 初始化 OpenCode 配置与用户设置 |
| 其余情况 | 无 | 没有对应的 init 技能，跳过并说明 |

执行方式：`dev-init` / `frontend-init` / `system-init` / `opencode-init` 读取 `$REPO_ROOT/setup-skills/<name>/SKILL.md`；`userscript-dev` 是项目技能，读已链接的 `.agents/skills/userscript-dev/SKILL.md` 或源仓库 `dev-skills/userscript-dev/`。按其步骤继续执行；项目技能链接与仓库根此时都已就绪。

- `dev-init`：在项目根目录运行；把 `AGENTS-example.md` 原样复制为 `AGENTS.md`，占位符保留给后续会话弹窗自迭代；已有文件先备份到 `docs/AGENTS-legacy.md`，用模板替换并从备份剔掉新版已有条目，再问用户自动合并还是手动合并；Copilot 链接由 `dev-init` 自己建，不要重写。
- `frontend-init`：在 `dev-init` 之后运行，只补缺失的工程配置（含 `vite.config` 的 `server.open: true`）；已有工具链不替换，用户脚本项目交给 `userscript-dev`。
- `system-init`：同样只补缺失章节；与 `dev-init` 同时执行时先跑 `dev-init` 建基础结构，再由 `system-init` 补「系统环境」等章节，不要重写已有内容。
- `opencode-init`：属于全局配置，动手前先备份 `~/.config/opencode`（备份放本机，不进技能目录）。全局规则 `GLOBAL-AGENTS.md` 由 `auto-init` 的 [`../../auto-init/references/install-global.md`](../../auto-init/references/install-global.md) 以软链安装，只维护仓库真源，不要在任何技能里另存正文副本。
- 用户明确说只要「装技能链接」时跳过本节，并在报告里写明跳过。
- init 技能失败时不要回滚已建好的链接；报告失败原因与下一步。

## 9. 校验与报告

```bash
ls -la .agents/skills
```

逐项确认链接指向 `$REPO_ROOT/<分组>/<name>`，且 `SKILL.md` 存在。复制安装时目标不是符号链接，确认目录内有 `SKILL.md` 即可。只报告本次实际发生的事：新建了哪些、替换了哪些、跳过了哪些、哪些因实体文件冲突未处理。

项目范围还要确认 `.github/copilot-instructions.md` 是指向 `AGENTS.md` 的相对符号链接：

```bash
readlink .github/copilot-instructions.md   # 应为 ../AGENTS.md
readlink -f .github/copilot-instructions.md # 应等于项目根目录下的 AGENTS.md
git ls-files --error-unmatch .github/copilot-instructions.md 2>/dev/null && echo '错误：链接仍在版本库'
git check-ignore -q .github/copilot-instructions.md && echo '已忽略，未入库'
```

项目 `AGENTS.md`、其中的「自动提交」小节与 Copilot 链接由第 7 步处理；`dev` 场景由第 8 步 `dev-init` 复制模板时一并建好。收尾必须校验：缺小节就按第 7 步的追加命令补上；缺文件（如跳过 `dev-init`）就按最小骨架补建，再建 Copilot 链接。

```bash
grep -n '^## 自动提交' AGENTS.md   # 必须命中一行
```
