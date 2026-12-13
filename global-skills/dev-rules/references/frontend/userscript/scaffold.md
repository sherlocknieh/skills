# 新建用户脚本项目

从 [模板](../../../assets/template/) 初始化到当前项目根目录，之后按模板 README 写业务与发版；本页只管「建起来」这一步。

## 1. 确认目录

- 先按 [`safety.md`](../../safety.md) 确认当前目录角色；在 git 仓库中使用仓库根，否则使用当前目录。
- 用户明确要初始化时，直接运行，不再逐项询问名称、namespace、用途或站点。
- 目标目录可已存在；保留现有 README，合并 `package.json` 与 `.gitignore`，其他模板文件有同名冲突时先报告并停止，不覆盖任何文件。
- 名称从现有 `package.json.name` 或目录名生成；namespace、输出文件名和用途说明自动生成。站点无法安全推断时使用 `https://example.invalid/*`，明确提醒用户改成真实站点后再使用。
- 只有用户要求运行、测试或构建时才 `npm install`；模板要求 Node ≥ 20.11。

## 2. 初始化骨架

```bash
node "$SKILL_DIR/scripts/scaffold-userscript.mjs"
```

- 如需指定目录，把路径作为唯一参数传入；不传时使用当前目录。
- 初始化脚本保留现有 package 字段，以 `userscript:dev` 和 `userscript:build` 命名新增命令，并为新框架生成 `project.config.mjs`。

## 3. 改写与验证

- 检查脚本元数据和占位站点；把 `sites` 改成目标站点的 `@match`。
- 确认项目文件未被覆盖、没有示例 handler；依赖已装且用户要求构建时运行 `npm run userscript:build`，核对产物 `@version` 与 `.dev/version.txt` 一致。
