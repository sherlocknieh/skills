# 问候与测试时自检

适用：用户开场只说「你好」「hi」「hello」「测试」，或问「全局提示词装好了吗」「全局技能装好了吗」。

全局提示词检测与安装都在本技能内，检测直接跑脚本，用户确认后按 [`install-global.md`](install-global.md) 执行。每个会话最多一次；用户选过「跳过」就不再问。

1. 按 [`../SKILL.md`](../SKILL.md)「定位源仓库」拿到 `$REPO_ROOT`；定位不到就只回问候，不要追问仓库位置。
2. 只查当前 Agent，不要列举全部：

```bash
"$REPO_ROOT/global-skills/auto-init/scripts/install-agents.sh" --detect
```

3. 按输出处理：

| `--detect` 结果 | 动作 |
| --- | --- |
| 退出码 0，全局指令「已链接」 | 只回一句「全局提示词已就绪（<agent>）」，不弹窗、不读安装流程，继续用户的事 |
| 退出码 0，状态为「指向别处」「实体文件」「未建链接」 | 弹窗说明该 Agent 还没装好全局提示词，选项「安装/修复」/「跳过」；选执行就按 [`install-global.md`](install-global.md) 处理，选跳过就保持原样 |
| 退出码 0，但配置目录「不存在，未装该 Agent」 | 本机没有这个 Agent，不要提议装全局提示词；说明一句即可，等用户装了该 Agent 再处理 |
| 退出码 3（不在内置表或未识别） | 不要猜路径；说明识别结果，问用户是哪个 Agent 或直接给全局指令路径；用户不想处理就跳过 |

4. 顺手查一次全局技能链接，只看不装：

```bash
readlink -f ~/.agents/skills/global-skills 2>/dev/null
```

| 结果 | 动作 |
| --- | --- |
| 解析到 `$REPO_ROOT/global-skills` | 链接已就位，不提议安装 |
| 解析到别处，或为空 | 补一句「全局技能链接指向 <路径> / 未建链接」，问是否重建；选执行就转 `project-init` 的全局安装流程（`link-skills.sh --scenario global`），本技能不自己动手 |

5. 再按 [`../SKILL.md`](../SKILL.md)「目录角色」判一次启动目录（从子目录启动先上溯到 git 根），只补一句结论，不展开理由：
   - 技能源仓库 → 「当前目录是技能源仓库，只维护技能与项目规则、提交，所以本次没做项目初始化，也没重装全局技能链接；需要时走 `project-init`」
   - 项目仓库 → 「当前目录是项目仓库，需要项目级 `AGENTS.md` 时说一声就走 `project-init`」
   - 用户特殊目录 → 「当前目录是用户特殊目录，只临时加载技能，不写任何文件」
   - 系统目录 → 「当前目录是系统目录，按最小改动处理」
   - 无法判定 → 这句省略，不要猜

6. 启动目录是 git 仓库时，再只读地看一眼项目情况，不弹窗、不自动提交、不跑测试、不做 diff 分析：

```bash
TARGET=$(git -C "$PWD" rev-parse --show-toplevel 2>/dev/null)
git -C "$TARGET" status --short | wc -l
git -C "$TARGET" status --short | head -3
test -d "$TARGET/.agents/skills" && echo skills-ok
grep -q '^## 自动提交' "$TARGET/AGENTS.md" 2>/dev/null && echo rules-ok
[[ -L "$TARGET/.github/copilot-instructions.md" && $(readlink "$TARGET/.github/copilot-instructions.md") == ../AGENTS.md ]] && echo copilot-ok
```

| 看到的情况 | 补的一句 |
| --- | --- |
| 工作区干净 | 不必单说，跟目录角色那句带过 |
| 有未提交改动 | 「工作区有 N 处未提交改动」；最多点 3 个文件名，等用户说「提交」再走 [`submit-check.md`](submit-check.md) |
| 项目仓库且 `skills-ok`、`rules-ok` 缺失，或非 Copilot 会话缺 `copilot-ok` | 「项目尚未初始化，需要时走 `project-init`」，问候场景只提示不弹窗 |
| Copilot 会话只有 `copilot-ok` 缺失 | 自动转 `project-init` 补建 `.github/copilot-instructions.md`，不弹窗，补完只补一句「已自动补建 Copilot 指令链接」 |
| 技能源仓库 | 只报工作区状态，不谈项目初始化；Copilot 会话缺 `copilot-ok` 时自动转 `project-init` 补链接，其他 Agent 只提示 |

`copilot-ok` 仅 Copilot 会话（第 2 步 `--detect` 报 `vscode copilot`）要求：`.github/copilot-instructions.md` 必须是指向 `../AGENTS.md` 的符号链接，缺失、实体文件或指向别处都算未初始化。Copilot 会话检测到未初始化时，按 [`project-setup.md`](../../project-init/references/project-setup.md) 第 7 步自动转 `project-init` 补建，不弹窗；其他 Agent 跳过这一项，只提示不补建。

7. 纯问候不必长篇汇报，全局提示词、技能链接、目录角色、项目情况各一句即可；一旦执行安装，按 [`install-global.md`](install-global.md) 的「汇报」只讲实际发生的事。
