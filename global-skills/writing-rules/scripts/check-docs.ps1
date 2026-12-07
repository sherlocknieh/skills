# writing-rules 校验：相对链接、单节行数、技能入口行数、变更注记。
param(
  [string]$Root = '.',
  [int]$MaxSection = 12,
  [int]$MaxEntry = 80
)

$Root = (Resolve-Path -LiteralPath $Root).Path
$script:errors = 0
$script:warnings = @()

function Get-LintIgnores([string]$Text, [string]$Token) {
  if ($Text -notmatch '(?s)^---\r?\n(.*?)\r?\n---') { return $false }
  return $Matches[1] -match [regex]::Escape($Token)
}

function Add-Warning([string]$Message) { $script:warnings += $Message }

$mdFiles = Get-ChildItem -Path $Root -Recurse -File -Filter '*.md' |
  Where-Object { $_.FullName -notmatch '\\\.git\\' }

foreach ($f in $mdFiles) {
  $text = Get-Content -LiteralPath $f.FullName -Raw
  if (-not $text) { continue }
  if (Get-LintIgnores $text 'ignore-links') { continue }
  $lines = Get-Content -LiteralPath $f.FullName
  $dir = Split-Path -Parent $f.FullName
  for ($i = 0; $i -lt $lines.Count; $i++) {
    foreach ($m in [regex]::Matches($lines[$i], '\]\(([^)]*)\)')) {
      $target = $m.Groups[1].Value.Trim()
      if ($target.StartsWith('<')) {
        $end = $target.IndexOf('>')
        if ($end -ge 0) { $target = $target.Substring(1, $end - 1) }
      } else {
        $target = ($target -split '\s+')[0]
      }
      $target = ($target -split '#')[0]
      if (-not $target) { continue }
      if ($target -match '^(https?://|mailto:|tel:|data:|/|#)') { continue }
      if ($target -match '\$|\{|\*') { continue }
      if ($target -match '%') {
        try { $target = [uri]::UnescapeDataString($target) } catch { }
      }
      $path = Join-Path $dir $target
      if (-not (Test-Path -LiteralPath $path)) {
        Write-Host "ERROR $($f.FullName):$($i + 1) 链接失效 -> $target"
        $script:errors++
      }
    }
  }
}

foreach ($f in $mdFiles) {
  $lines = Get-Content -LiteralPath $f.FullName
  $fence = $false
  $sec = $null
  $start = 0
  $count = 0
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    if ($line -match '^\s*(```|~~~)') { $fence = -not $fence; continue }
    if ($fence) { continue }
    if ($line -match '^##\s') {
      if ($null -ne $sec -and $count -gt $MaxSection) {
        Add-Warning "WARN $($f.FullName):$start 单节「$sec」$count 行（上限 $MaxSection）"
      }
      $sec = ($line -replace '^##\s+', '') -replace '\s+#+\s*$', ''
      $start = $i + 1
      $count = 0
      continue
    }
    if ($line -match '^#\s') {
      if ($null -ne $sec -and $count -gt $MaxSection) {
        Add-Warning "WARN $($f.FullName):$start 单节「$sec」$count 行（上限 $MaxSection）"
      }
      $sec = $null
      $count = 0
      continue
    }
    if ($null -ne $sec -and $line.Trim() -ne '') { $count++ }
  }
  if ($null -ne $sec -and $count -gt $MaxSection) {
    Add-Warning "WARN $($f.FullName):$start 单节「$sec」$count 行（上限 $MaxSection）"
  }
}

foreach ($f in (Get-ChildItem -Path $Root -Recurse -File -Filter 'SKILL.md' | Where-Object { $_.FullName -notmatch '\\\.git\\' })) {
  $n = (Get-Content -LiteralPath $f.FullName).Count
  if ($n -gt $MaxEntry) {
    Add-Warning "WARN $($f.FullName) $n 行（入口上限 $MaxEntry，细节建议移入 references/）"
  }
}

$changePat = '不需要先|已改为|不再是|现在改为|实现只有一处|本次改动|本次变更|改为调用'
foreach ($f in $mdFiles) {
  $text = Get-Content -LiteralPath $f.FullName -Raw
  if (-not $text) { continue }
  if (Get-LintIgnores $text 'ignore-change-notes') { continue }
  $lines = Get-Content -LiteralPath $f.FullName
  $fence = $false
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    if ($line -match '^\s*(```|~~~)') { $fence = -not $fence; continue }
    if ($fence) { continue }
    foreach ($m in [regex]::Matches($line, $changePat)) {
      Add-Warning "WARN $($f.FullName):$($i + 1) 变更注记「$($m.Value)」-> 改写为现状"
    }
  }
}

if ($script:warnings.Count -gt 0) { $script:warnings | ForEach-Object { Write-Host $_ } }
Write-Host '---'
Write-Host "结果：$($script:errors) 错误，$($script:warnings.Count) 警告"
if ($script:errors -gt 0) { exit 1 }
exit 0
