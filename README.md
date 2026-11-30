# 我的 skills 与 GLOBAL-AGENTS.md 备份

## 安装

### 1. 安装全局技能

全局技能是要暴露给所有 Agent 和所有项目的技能，本仓库把它精简到了三个:

- `project-init`：根据场景按需安装技能和提示词。提供了一个意义明确的名称供用户手动触发。
- `auto-init`：就是 `project-init` 的自动化入口。会话首条非提问消息自动触发自检流程，快速检查项目的准备情况（提示词、技能、git、`.gitignore`、README）, 有缺失时触发 `project-init` 进行安装补齐。
- `writing-rules`：写文档、代码、注释时自动加载的写作规范。文档是 Agent 的持久化记忆库，必然会被频繁读写，必需要设置读写规范，所以值得设为全局技能。

> [!NOTE] 手动安装
> - 各大主流 Agent 都支持 `~/.agents/skills` 技能目录。
> - 只需把 `global-skills` 目录链接过去即可：
>    ```bash
>    ln -sfn <仓库所在目录>/skills/global-skills/ ~/.agents/skills/
>    ```
> - 安装后得到 `~/.agents/skills/global-skills/` 符号链接。


> [!TIP] 自动安装
> - 用任意 Agent 打开本仓库，让它找到并执行 `project-init` 技能进行自动安装。
> - 装好后新会话的第一条消息只要不是纯提问，就会触发 `auto-init` 技能完成项目准备情况自检并报告，缺什么再提醒安装; 说「你好」或「测试」给完整速报，直接给任务时只报简要结论。

> [!WARNING] 移动仓库位置
> - 本项目的安装基于符号链接，需要保持仓库路径稳定不变，建议克隆到惯用的固定目录下, 安装后避免移动或重命名。
> - 如果发生了移动或重命名，只需打开本仓库再走一次安装流程，它会自动修复失效的符号链接。

### 2. 安装全局提示词

各种主流 Agent 默认加载的全局提示词路径不一:
我希望所有 Agent 读取同一份全局提示词, 于是以本仓库下的 `GLOBAL-AGENTS.md` 为唯一源文件，按需链接到各 Agent 的默认路径下;

| Agent | 路径 |
| --- | --- |
| VS Code Copilot | `~/.copilot/copilot-instructions.md` |
| Pi | `~/.pi/agent/AGENTS.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |
| DeepSeek Harness | `~/.dsh/AGENTS.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` |
| ... |... |

> [!TIP] 自动安装
> - 如果已完成全局技能的安装, 在新会话里说「你好」触发自检时就会弹出全局提示词的安装提示;
> - 如果未完成全局技能的安装, 用任意 Agent 打开本仓库并说要「安装全局提示词」(或直接跑下面脚本)，可自动检测安装情况并完成安装。

> [!NOTE] 手动安装
> - 手动创建符号链接 (以 OpenCode 为例)：
>   ```bash
>   ln -s <仓库所在目录>/skills/GLOBAL-AGENTS.md ~/.config/opencode/AGENTS.md
>   ```
> - 也可以直接跑脚本 (为常见 Agent 批量安装)：
>   ```bash
>   global-skills/auto-init/scripts/install-agents.sh --list
>   ```


### 3. 项目技能 & 项目提示词

本仓库只全局安装 3 个技能，其余技能可在具体项目下按需安装/临时加载; 项目提示词由具体的项目技能自动生成;

> [!TIP] 安装步骤
> 安装全局技能后:
> - 在任意项目目录下说「你好」或「测试」, 会触发相应技能，根据项目场景交互式地完成项目技能的安装/临时加载。

安装完成后, 项目目录下会出现两个文件/目录:

- 项目技能路径: `<project>/.agents/skills/`
- 项目提示词路径: `<project>/AGENTS.md`

> [!NOTE] Copilot 特例
> 安装后为什么会多一个 `<project>/.github/copilot-instructions.md` 符号链接文件？
> - VSCode Copilot 对 `<project>/AGENTS.md` 文件的加载会有延迟，会出现先读代码后读规则的情况；
> - Copilot 对 `<project>/.github/copilot-instructions.md` 的加载优先级更高, 所以 `project-init` 会在初始化时自动创建这个符号链接, 用来保证提示词被注入到会话顶部。
> - 该链接只在本机生效，会写入项目 `.gitignore`，不要提交；丢失时仅 VS Code Copilot 会话会自检恢复。
> - 如果你不使用 Copilot, 可以自行删除此文件, 不影响其他 Agent 使用。


## TODO

- [x] 完善 README.md: 理顺安装流程
- [x] 全局提示词迁移到 GLOBAL-AGENTS.md, 本仓库可被当作一般项目处理，使用自己的项目级提示词 `AGENTS.md`。

- [ ] 精简 skills 文档:
    - [ ] `AGENTS.md` 需要精简；
    - [ ] `writing-rules` 入口精简，规则拆分到子文档;

- [ ] 优化逻辑:
    - [ ] 再优化 auto-init 和 project-init 职责划分，缩短 auto-init 执行链路:
        - [ ] 从一句 hello 到自检完成的步骤太多太长，尤其是 Copilot 会话；

- [x] skills 分类优化: `SKILL.md` 的 `metadata.types` 支持一个技能归多个场景，`link-skills.sh` 按类型生成清单。