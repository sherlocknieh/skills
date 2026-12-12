# 新建用户脚本项目

从 [模板](../../../assets/template/) 复制骨架，之后按模板 README 写业务与发版；本页只管「建起来」这一步。

## 1. 先确认信息

- 目标路径、脚本名称、namespace、用途说明、适用站点 `@match`；缺哪项就问，不猜。
- 目标目录必须不存在。已存在或有歧义时停下让用户选，不覆盖、不清理现有文件。
- 只有用户要求运行、测试或构建时才 `npm install`；模板要求 Node ≥ 20.11。

## 2. 复制骨架

```bash
node scripts/scaffold-userscript.mjs <新项目目录>
```

- 脚本拒绝写在技能目录内，也拒绝已存在的目录。
- 路径写绝对路径或相对当前工作目录，不写相对技能目录的路径。

## 3. 改写与验证

- 按模板 README 的「快速开始」改 `project.config.js`、写 handler、删掉 `example.js`。
- 检查生成的目录与配置，确认没有残留示例文件。
- 依赖已装就 `npm run build`，产物 `@version` 与 `.dev/version.txt` 一致。
