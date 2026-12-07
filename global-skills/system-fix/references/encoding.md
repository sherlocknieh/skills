# 编码与乱码

## 先分清症状

- 汉字变 `�`、`锟斤拷` 或问号方块 → 输出编码，见「控制台输出」。
- 文件在编辑器里打开就是乱码 → 文件本身编码，见「文件编码」。
- 中文路径显示成 `\346\226\207` → git 的 quotepath，见「git」。
- `set: pipefail: invalid option` 或 `bad interpreter` → CRLF，见「换行」。

## 控制台输出

诊断（Windows）：

```powershell
$PSVersionTable.PSVersion.ToString()
[Console]::OutputEncoding.WebName
[Text.Encoding]::Default.WebName
chcp
```

`OutputEncoding` 不是 `utf-8`（常见 `gb2312`、代码页 936）时，程序按 GBK 写 stdout，读取方按 UTF-8 解码，汉字就坏。

会话级修复（默认可直接做）：

```powershell
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$OutputEncoding = [Text.Encoding]::UTF8
chcp 65001 > $null
```

修完打印一行中文验证。

持久化（先确认）：

- 写进 `$PROFILE`，只影响当前用户的新会话。
- 或开启系统「使用 Unicode UTF-8 提供全球语言支持」（代码页 65001），需要重启；旧程序可能显示异常。

PowerShell 5.1 额外注意：无 BOM 的脚本按系统 ANSI 读取，含中文会解析错；保存为 UTF-8 with BOM，或读取时显式 `-Encoding utf8`。

## 管道与子进程

- `$OutputEncoding` 决定 PowerShell 传给原生程序的编码；`[Console]::OutputEncoding` 决定自己写出的编码，两者分开看。
- 输出被工具捕获时按 UTF-8 解码，所以命令前设置 `[Console]::OutputEncoding` 最稳。
- `chcp` 只改当前控制台代码页，不改 .NET 的编码对象。

## git

- 中文路径显示成 `\346\226\207` → `git config --global core.quotepath false`。
- 提交信息或 `git log` 乱码 → 先修「控制台输出」；git 本身按 UTF-8 存储。
- 只改显示、不改历史：不因乱码重写提交，除非用户明确要求。

## WSL

- WSL 与 Windows 的 locale 独立；`locale` 不含 `UTF-8` 时先修 WSL：
  - `/etc/locale.gen` 启用后 `locale-gen`，再设 `LANG=C.UTF-8`；或写入 `/etc/wsl.conf` 的 `[boot]` 段。
- `wsl.exe` 自己打印的中文在 Windows 侧解码，仍按「控制台输出」修。
- WSL 里看到 `/mnt/c/...`、链接状态与 Windows 侧不同，是环境差异，不是乱码，不要据此改仓库。

## 文件编码

- 判据：按 UTF-8 读取后中文正常即可；优先无 BOM。
- Windows PowerShell 5.1 的 `Out-File` 默认 UTF-16LE，跨工具读会花；写文件显式 `-Encoding utf8`。
- 中文 Windows 的 `cmd` 重定向默认 GBK；需要 UTF-8 时先 `chcp 65001`，并用支持 UTF-8 的工具处理。
- 只在用户要求时转码已有文件；转码前备份，不批量改。

## 换行

- bash 报 `set: pipefail: invalid option` 或 `bad interpreter` → 脚本是 CRLF。
- 修：把该文件转成 LF；仓库是否强制 LF 由该仓库约定，不代用户加 `.gitattributes`。
- PowerShell 脚本在 Windows 上用 CRLF 不影响运行。
