# 技能编写规范

本仓库与下游项目的 `SKILL.md` 编写约定，来源是实际维护 `project-init` 的经验。公开规范对照见文末。

## 1. 目录与文件

```text
<skill>/
  SKILL.md        # 入口：路由 + 共用前置 + 边界
  references/     # 详细流程，按任务拆分，一次只读一个
  scripts/        # 可执行脚本，按需生成后入库
  agents/         # 各 Agent 的元数据
```

- `SKILL.md` 只放三类内容：意图路由、共用前置（定位仓库、目录角色）、硬边界。
- 具体步骤写进 `references/`，入口只留指针，不复制流程。
- 一个 reference 只解决一类任务，文件名用 kebab-case。

### scripts/

- 脚本是缓存的产物，不是前置依赖：技能写契约（输入、输出、失败条件），Agent 到需要时按当前环境生成实现，不预先铺双平台。
- 入库命名 `<任务>.<平台后缀>`（`selfcheck.sh`、`selfcheck.ps1`、`check-docs.mjs`）；同任务补新平台沿用同一基名，SKILL.md 只指基名与契约。
- 只有必须跨环境一致的核心逻辑才保留固定实现，其余适配层不手写。

## 2. frontmatter

- 必备 `name` 与 `description`。`name` 1–64 字符，仅小写字母/数字/连字符，且必须等于目录名；不一致时部分客户端会静默不加载。
- `description` 上限 1024 字符，必须写清「做什么」与「何时用」；常驻技能控制在两句话以内。
- `description` 不写规则清单、字段复述或实现细节；删掉后不影响触发判断的内容一律不写，规则留在 `references/`。
- 场景与安装身份由所在目录决定，不写 `metadata`：`global-skills/` 常驻，`dev-skills/`、`system-skills/`、`learning-skills/`、`other-skills/` 按场景安装。
- 一个技能只放主场景目录；跨场景使用靠 `description` 关键词匹配，不在 frontmatter 里标多个场景。
- 关键词有助匹配，但不要整段重复触发句；只收用户真实会说的话（「你好」「提交」「初始化项目」），不写内部术语（`按需加载`、`目录判定`）。

## 3. 正文

- 不写自我介绍。`description` 已说明用途，H1 之后直接进入路由。
- 不写元描述（「正文只放路由」「一次只读一个」），除非它是可执行约束；能并进路由说明就并进去。
- 同一约束只出现一次，不要同时写在 `description`、开头和边界。
- 不描述兄弟技能的职责分工。用自述边界代替（「检测、按需加载不在本技能范围内」），避免两处同步。
- 逐项判断用「条件 → 动作」清单，不画表格（总则见 [`documents.md`](documents.md)）。
- 正文控制在 500 行内，超出拆到 `references/`；中文按字符估，超过 4000 字就拆。
- 引用分层：上级文档负责聚合与路由，任务级细则从最近入口（路由或上级文档）进入；同一主题只列一次，不重复。
- 超过 100 行的 reference 在顶部加目录。

## 4. 链接与路径

- 同技能引用用相对路径 `references/...`，链接文本省掉 `references/` 前缀。
- 跨技能引用用相对路径 `../other-skill/...`。
- 仓库根统一用「定位源仓库」代码块解析，不在各处手拼路径。

## 5. 必须写明的硬边界

- 什么情况下不执行：特殊目录、系统目录。
- 允许写哪里、不允许写哪里。
- 是否需要用户确认；用户未明确要求时不得为省一步跳过确认。

## 6. 提交前自检

```bash
# 1. frontmatter 可读：首行 ---，name 与目录名一致
sed -n '1p' SKILL.md | grep -qx -- '---'
name=$(sed -n '2,40p' SKILL.md | sed -n 's/^name:[[:space:]]*//p' | head -n1)
[ "$name" = "$(basename "$PWD")" ] && echo "name ok"

# 2. 相对链接都存在
grep -oE '\]\(([^)#]+)\)' SKILL.md | sed -E 's/^\]\(//;s/\)$//' \
  | while read -r p; do [ -e "$p" ] || echo "missing: $p"; done
```

含「定位源仓库」的入口，再跑一次该代码块确认能输出仓库根。

- `description` 自检：只看「做什么、何时用、关键词」能否判断该不该加载；能就不补，规则细节补进 `references/`。

## 7. 公开规范对照

来源：

- Agent Skills 开放规范：<https://agentskills.io/specification>
- Anthropic 最佳实践：<https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices>
- VS Code Copilot 自定义技能：<https://code.visualstudio.com/docs/copilot/customization/agent-skills>

- 目录内必需 `SKILL.md`，可选 `scripts/`、`references/`、`assets/`：一致，另用 `agents/` 放各端元数据。
- `name` ≤64 字符、小写/数字/连字符、等于目录名：一致。
- `description` ≤1024 字符、写清做什么与何时用：一致，且更短（常驻技能 ≤100 字）。
- description 用第三人称或祈使句、含具体关键词：中文统一「……时使用」，关键词不与触发句重复。
- 正文 <500 行，超出拆 reference：一致；中文按字符估，>4000 字即拆。
- 引用只保持一层深度：**不一致**，reference 之间互链，跨技能还有 `../../` 深链。
- 超过 100 行的 reference 顶部加目录：新增长 reference 时补。
- 路径统一用 `/`：一致。
- `skills-ref validate` 参考实现校验（官方注明仅演示）：**未接入**，靠第 6 节自检。

两点需留意：

- 全局安装把整个 `global-skills/` 链到 `~/.agents/skills/global-skills`，技能实际位于 `<skills-root>/global-skills/<skill>/SKILL.md`，比规范示例多一层。当前 VS Code 会话能发现，但只扫描一层的客户端可能漏载，换客户端后先验证。
- 非标准 frontmatter 字段（如 `disable-model-invocation`、`argument-hint`）不会报错但可能被忽略；本仓库不写自定义元数据，场景由目录决定。
