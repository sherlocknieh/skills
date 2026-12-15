# 建 AGENTS.md 与 Copilot 链接

适用：项目缺规则骨架，或需补 `.github/copilot-instructions.md` 链接。在项目根执行；先定 `AGENTS.md`，再建链接，已有 `AGENTS.md` 不覆盖正文。完整模板与替换合并见 [`dev-init.md`](../../../global-skills/dev-rules/references/dev-init.md)。

## 何时建骨架

| 情况 | 做法 |
| --- | --- |
| 无 `AGENTS.md` | 建下方最小骨架，再建链接；要完整模板时改走 [`dev-init.md`](../../../global-skills/dev-rules/references/dev-init.md) |
| 已有 `AGENTS.md` | 只补缺失的固定约定，不改正文 |

## 最小骨架

```bash
if [[ ! -e AGENTS.md && ! -L AGENTS.md ]]; then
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

## 自动记录

- 每轮改动完成后，询问是否把获得的新信息、新状态写入文档。

## 自动提交

- 仅 git 仓库适用；当前目录不是 git 仓库时跳过提交询问。
- 每轮改动完成后弹窗询问是否提交。
- 提交前确认会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。
- 仓库有发布脚本时走发布脚本，不先单独 `git commit`。
EOF
fi
```

已有文件时跳过整段，改用下一节的补约定。

## 补约定与建链接

```bash
# 已有 AGENTS.md：补缺失的三条固定约定；幂等，不改已有正文
# 缺「## 自动记录」「## 自动提交」或「会话外改动」时，按本文骨架追加
[[ -e AGENTS.md || -L AGENTS.md ]] && grep -c '^## 自动记录\|^## 自动提交\|会话外改动' AGENTS.md

# AGENTS.md 就绪后再按下方「Copilot 链接」补 .github/copilot-instructions.md 链接
```

补建链接用下方「Copilot 链接」的链接原语；`AGENTS.md` 缺失时拒绝补链接。

## Copilot 链接

`${TARGET:-.}/.github/copilot-instructions.md` 指向项目 `AGENTS.md`，只建链接不复制正文。

```bash
mkdir -p .github
ln -s ../AGENTS.md .github/copilot-instructions.md          # POSIX
```

```powershell
cmd /c mklink /H ".github\copilot-instructions.md" "AGENTS.md"   # Windows 硬链接，需同一卷
```

- POSIX 用相对软链；Windows 不用符号链接（需要 `SeCreateSymbolicLinkPrivilege`），且不要用 Junction 建文件。
- 目标已存在且同源时跳过；实体文件内容相同改为链接；内容不同先备份成 `.bak.<日期>`。

- 占位符（`<项目名>`、`<一句话…>`、`[待定]`）原样保留，它们是后续会话弹窗提问的触发点；不要预填，也不要为「完整」删掉
- 「自动记录」「自动提交」「会话外改动」是固定约定，不是可选章节；已有自定义提交策略时不改写，只补缺失条目
- `AGENTS.md` 是链接时，追加到它指向的文件，不替换链接本身
- 需要完整模板时，`AGENTS.md` 由 [`dev-init.md`](../../../global-skills/dev-rules/references/dev-init.md) 复制后建链接；未复制则两者都未创建，报告里要写明
- 已有正确链接时直接结束；实体文件先备份成 `.bak.<日期>`，报告里转述备份路径
- 只处理 `.github/copilot-instructions.md`，不动 `*.instructions.md` 等模块化指令
- 骨架与链接同一次任务内完成：`AGENTS.md` 建好后立即补链接，不留下有骨架无链接的中间态
- 本文只写 `AGENTS.md` 与 Copilot 链接；全局技能与提示词安装走 [`../SKILL.md`](../SKILL.md)

## 校验

`.github/copilot-instructions.md` 必须是指向 `AGENTS.md` 的链接且不入库：

```bash
readlink .github/copilot-instructions.md        # 应为 ../AGENTS.md
readlink -f .github/copilot-instructions.md     # 应等于项目根下的 AGENTS.md
git ls-files --error-unmatch .github/copilot-instructions.md 2>/dev/null && echo '错误：链接仍在版本库'
git check-ignore -q .github/copilot-instructions.md && echo '已忽略，未入库'
```

Windows 上是硬链接，没有 `Target`，比对内容：`Get-FileHash` 与 `AGENTS.md` 一致即通过。

## 链接丢失时恢复

仅当会话是 VS Code Copilot（`AI_AGENT` 同时含 `copilot` 与 `vscode`）时执行；其他 Agent 跳过，不检查、不写文件。

- `AGENTS.md` 缺失：不建链接，报告后交给用户。
- 链接缺失或指向错误：按「补约定与建链接」补建，报告里转述备份路径。
- 只处理 `.github/copilot-instructions.md`，不要动 `*.instructions.md` 等模块化指令。
