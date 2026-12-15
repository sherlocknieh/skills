# 建 AGENTS.md 与 Copilot 链接

适用：项目缺规则骨架，或需补 `.github/copilot-instructions.md` 链接。在项目根执行；先定 `AGENTS.md`，再建链接，已有 `AGENTS.md` 不覆盖正文。完整模板与替换合并见 [`dev-init.md`](../../../global-skills/dev-rules/references/dev-init.md)。

## 何时建骨架

- 无 `AGENTS.md` → 建最小骨架并立即建链接（完整模板改走 [`dev-init.md`](../../../global-skills/dev-rules/references/dev-init.md)）；已有 → 只补缺失约定，不改正文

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

## 补约定

已有 `AGENTS.md` 时只补缺失项，不改正文；缺整节时照「最小骨架」对应段落追加：

```bash
grep -q '^## 自动记录' AGENTS.md || echo '缺：自动记录'
grep -q '^## 自动提交' AGENTS.md || echo '缺：自动提交'
grep -q '^## 自动提交' AGENTS.md && ! grep -q '会话外改动' AGENTS.md && \
  sed -i '/^## 自动提交$/a - 提交前确认会话外改动；有则先问用户如何处理（仅本轮 / 一起 / 分批）。' AGENTS.md
```

## Copilot 链接

`.github/copilot-instructions.md` 指向项目 `AGENTS.md`，只建链接不复制正文。`AGENTS.md` 缺失时拒绝补链接与补约定。

```bash
mkdir -p .github
ln -s ../AGENTS.md .github/copilot-instructions.md          # POSIX
```

```powershell
cmd /c mklink /H ".github\copilot-instructions.md" "AGENTS.md"   # Windows 硬链接，需同一卷
```

- POSIX 用相对软链；Windows 不用符号链接（需 `SeCreateSymbolicLinkPrivilege`），不用 Junction 建文件
- 目标已存在且同源时跳过；实体文件内容相同改为链接；内容不同先备份成 `.bak.<日期>`
- 链接建好后把 `.github/copilot-instructions.md` 写入项目 `.gitignore`（只在本机生效，不入库）：

```bash
touch .gitignore
grep -qxF '.github/copilot-instructions.md' .gitignore || printf '.github/copilot-instructions.md\n' >> .gitignore
```

- 占位符（`<项目名>`、`<一句话…>`、`[待定]`）原样保留，是后续弹窗提问的触发点，不要预填或删掉
- 「自动记录」「自动提交」「会话外改动」是固定约定；已有自定义提交策略时只补缺失条目
- `AGENTS.md` 是链接时，追加到它指向的文件，不替换链接本身
- 骨架与链接同一次任务内完成；已有正确链接时直接结束；先备份成 `.bak.<日期>` 的要在报告里转述路径

## 校验

`.github/copilot-instructions.md` 必须是指向 `AGENTS.md` 的链接且不入库（Windows 硬链接无 `Target`，用 `Get-FileHash` 与 `AGENTS.md` 比对）：

```bash
readlink .github/copilot-instructions.md        # 应为 ../AGENTS.md
readlink -f .github/copilot-instructions.md     # 应等于项目根下的 AGENTS.md
git ls-files --error-unmatch .github/copilot-instructions.md 2>/dev/null && echo '错误：链接仍在版本库'
git check-ignore -q .github/copilot-instructions.md && echo '已忽略，未入库'
```

## 链接丢失时恢复

仅当会话是 VS Code Copilot（`AI_AGENT` 同时含 `copilot` 与 `vscode`）时执行；其他 Agent 跳过，不检查、不写文件。

- `AGENTS.md` 缺失 → 不建链接，报告后交给用户
- 链接缺失或指向错误 → 按「补约定」「Copilot 链接」补建，并在报告里转述备份路径
- 只处理 `.github/copilot-instructions.md`，不动 `*.instructions.md`
