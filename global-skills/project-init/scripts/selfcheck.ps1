# 只读自检：仓库、目录角色、全局提示词与技能、项目准备度。
# 判定与汇报格式见 ../references/selfcheck.md；不写任何文件。
$ErrorActionPreference = 'Continue'
$Marker = 'GLOBAL-MARKER'

$BriefFlag = $false
$IntentText = ''
$StartDir = ''
$i = 0
while ($i -lt $args.Count) {
    $a = [string]$args[$i]
    if ($a -eq '--brief') { $BriefFlag = $true }
    elseif ($a -eq '--intent') { $i++; if ($i -lt $args.Count) { $IntentText = [string]$args[$i] } }
    elseif ($a -like '--intent=*') { $IntentText = $a.Substring(9) }
    elseif ($a -in @('-h', '--help')) { Write-Output '用法: selfcheck.ps1 [--brief] [--intent <首条消息>] [目录]'; exit 0 }
    elseif ($a) { $StartDir = $a }
    $i++
}

$script:HasGit = [bool](Get-Command git -ErrorAction SilentlyContinue)

function Get-RealPath([string]$Path) {
    if (-not $Path) { return $Path }
    $full = [IO.Path]::GetFullPath($Path)
    $rootPart = [IO.Path]::GetPathRoot($full)
    $current = $rootPart
    foreach ($part in ($full.Substring($rootPart.Length) -split '[\\/]')) {
        if (-not $part) { continue }
        $current = Join-Path $current $part
        $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
        if ($item -and $item.LinkType -in @('Junction', 'SymbolicLink')) {
            $target = $item.Target
            if ($target -is [array]) { $target = $target[0] }
            if ($target) {
                if (-not [IO.Path]::IsPathRooted($target)) { $target = Join-Path (Split-Path -Parent $current) $target }
                $current = [IO.Path]::GetFullPath($target)
            }
        }
    }
    return $current
}

function Find-Root([string]$Start) {
    $dir = Get-RealPath $Start
    while ($dir) {
        if ((Test-Path -LiteralPath (Join-Path $dir 'GLOBAL.md') -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $dir 'global-skills') -PathType Container)) {
            return $dir
        }
        $parent = Split-Path -Parent $dir
        if (-not $parent -or $parent -eq $dir) { break }
        $dir = $parent
    }
    return $null
}

function Format-Short([string]$Path, [string]$HomeDir) {
    if ($Path -ieq $HomeDir) { return '~' }
    if ($Path.StartsWith($HomeDir + [IO.Path]::DirectorySeparatorChar, 'OrdinalIgnoreCase')) {
        return '~/' + ($Path.Substring($HomeDir.Length + 1) -replace '\\', '/')
    }
    return $Path
}

function Test-Under([string]$Path, [string]$Parent) {
    $p = (Get-RealPath $Path).TrimEnd([char[]]@('\', '/'))
    $q = (Get-RealPath $Parent).TrimEnd([char[]]@('\', '/'))
    if ($p -ieq $q) { return $true }
    return $p.StartsWith($q + '\', 'OrdinalIgnoreCase') -or $p.StartsWith($q + '/', 'OrdinalIgnoreCase')
}

function Get-LinkState([string]$Path, [string]$Source) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if (-not $item) { return 'missing' }
    if ($item.LinkType -in @('Junction', 'SymbolicLink')) {
        $target = $item.Target
        if ($target -is [array]) { $target = $target[0] }
        if (-not $target) { return 'other' }
        if (-not [IO.Path]::IsPathRooted($target)) { $target = Join-Path (Split-Path -Parent $Path) $target }
        if ((Get-RealPath $target) -ieq (Get-RealPath $Source)) { return 'linked' }
        return 'other'
    }
    if (-not $item.PSIsContainer) {
        $resolved = Get-RealPath $Source
        $lines = & fsutil hardlink list $Path 2>$null
        foreach ($line in @($lines)) {
            if (-not $line) { continue }
            $full = Join-Path ([IO.Path]::GetPathRoot((Get-RealPath $Path))) ([string]$line)
            if ((Get-RealPath $full) -ieq $resolved) { return 'linked' }
        }
    }
    return 'other'
}

function Get-LinkTarget([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType -in @('Junction', 'SymbolicLink')) {
        $target = $item.Target
        if ($target -is [array]) { $target = $target[0] }
        return $target
    }
    return $null
}

function Test-SystemDir([string]$Path) {
    $t = (Get-RealPath $Path).ToLower()
    $drive = [IO.Path]::GetPathRoot($t)
    if ($t -eq $drive -or -not $t.Trim().TrimEnd([char[]]@('\', '/')) ) { return $true }
    foreach ($prefix in @('c:\windows', 'c:\program files', 'c:\programdata')) {
        if ($t -eq $prefix -or $t.StartsWith($prefix + '\')) { return $true }
    }
    return $false
}

function Get-Role([string]$Target, [string]$Repo, [string]$HomeDir) {
    if (Test-SystemDir $Target) { return @('系统目录', '不做项目初始化，按 system 技能最小改动') }
    $parent = Split-Path -Parent $Target
    $name = Split-Path -Leaf $Target
    if (($Target -ieq $HomeDir) -or (($parent -ieq $HomeDir) -and $name.StartsWith('.'))) {
        return @('用户特殊目录', '不按项目初始化，本次临时加载，不写项目文件')
    }
    foreach ($sub in @('Desktop', 'Documents', 'Downloads', '桌面', '文档', '下载')) {
        if (Test-Under $Target (Join-Path $HomeDir $sub)) {
            if ($Repo) { return @('一次性任务目录', '一次性任务常用目录，含 git 仓库也默认临时加载') }
            return @('一次性任务目录', '一次性任务常用目录，临时加载，不做项目初始化')
        }
    }
    if ($Repo) { return @('项目仓库', '可做项目初始化') }
    return @('非项目目录', '只做本次任务，不建项目文件')
}

$AgentKeys = @('opencode', 'claude', 'codex', 'copilot', 'gemini', 'pi', 'dsh')
$AgentLabels = @('opencode', 'claude', 'codex', 'vscode copilot', 'gemini', 'pi', 'deepseek harness')
$AgentHomes = @(
    (Join-Path $HOME '.config\opencode'), (Join-Path $HOME '.claude'), (Join-Path $HOME '.codex'),
    (Join-Path $HOME '.copilot'), (Join-Path $HOME '.gemini'), (Join-Path $HOME '.pi\agent'), (Join-Path $HOME '.dsh')
)
$AgentFiles = @(
    (Join-Path $HOME '.config\opencode\AGENTS.md'), (Join-Path $HOME '.claude\CLAUDE.md'),
    (Join-Path $HOME '.codex\AGENTS.md'), (Join-Path $HOME '.copilot\copilot-instructions.md'),
    (Join-Path $HOME '.gemini\GEMINI.md'), (Join-Path $HOME '.pi\agent\AGENTS.md'), (Join-Path $HOME '.dsh\AGENTS.md')
)
$AgentClues = @(
    @('OPENCODE'), @('CLAUDECODE', 'CLAUDE_CODE_ENTRYPOINT'), @('CODEX_HOME', 'CODEX_SANDBOX'),
    @('COPILOT_CLI', 'COPILOT_HOME'), @('GEMINI_CLI'), @('PI_CODING_AGENT'), @('DSH_HOME', 'DSH_PROFILE')
)

function Normalize-Agent([string]$Raw) {
    $key = $Raw.Trim().ToLower() -replace '\s+', '-'
    switch ($key) {
        'claude-code' { return 'claude' }
        'github-copilot' { return 'copilot' }
        'copilot-cli' { return 'copilot' }
        'vscode-copilot' { return 'copilot' }
        'gemini-cli' { return 'gemini' }
        'pi-coding-agent' { return 'pi' }
        'deepseek-harness' { return 'dsh' }
        default { return $key }
    }
}

function Get-AgentIndex([string]$Key) {
    for ($n = 0; $n -lt $AgentKeys.Count; $n++) {
        if ($AgentKeys[$n] -eq $Key) { return $n }
    }
    return -1
}

function Set-DetectedAgent([int]$Index, [string]$Evidence) {
    $script:DetKey = $AgentKeys[$Index]
    $script:DetLabel = $AgentLabels[$Index]
    $script:DetFile = $AgentFiles[$Index]
    $script:DetEvidence = $Evidence
}

function Get-DetectedAgent {
    $script:DetKey = ''
    $script:DetLabel = ''
    $script:DetFile = ''
    $script:DetEvidence = ''

    foreach ($var in @('SKILLKIT_AGENT', 'AGENTS_INIT_AGENT')) {
        $raw = [Environment]::GetEnvironmentVariable($var)
        if (-not $raw) { continue }
        $idx = Get-AgentIndex (Normalize-Agent $raw)
        if ($idx -ge 0) { Set-DetectedAgent $idx ("环境变量 $var") }
        else { $script:DetEvidence = "$var=$raw（不在内置表）" }
        return
    }

    $hint = [Environment]::GetEnvironmentVariable('AI_AGENT')
    if ($hint) {
        foreach ($word in ($hint.ToLower() -split '[^a-z0-9]+')) {
            $idx = Get-AgentIndex $word
            if ($idx -ge 0) { Set-DetectedAgent $idx ("环境变量 AI_AGENT=$hint"); return }
        }
        $script:DetEvidence = "AI_AGENT=$hint（不在内置表）"
        return
    }

    for ($n = 0; $n -lt $AgentKeys.Count; $n++) {
        foreach ($clue in $AgentClues[$n]) {
            if ([Environment]::GetEnvironmentVariable($clue)) {
                Set-DetectedAgent $n ("环境变量 $clue")
                return
            }
        }
    }
    $script:DetEvidence = '未识别到已知 Agent'
}

function Get-ProjectType([string]$Repo) {
    $files = @()
    if ($script:HasGit) {
        $listing = & git -C $Repo ls-files --cached --others --exclude-standard 2>$null
        if ($LASTEXITCODE -eq 0 -and $listing) { $files = @($listing | Where-Object { $_ }) }
    }
    $n = $files.Count
    $md = @($files | Where-Object { $_.ToLower().EndsWith('.md') }).Count
    $srcExt = @('sh', 'py', 'js', 'ts', 'tsx', 'jsx', 'go', 'rs', 'c', 'h', 'cpp', 'java', 'rb', 'php', 'lua', 'conf', 'toml', 'yaml', 'yml', 'json')
    $src = @($files | Where-Object { $srcExt -contains ($_.Split('.')[-1].ToLower()) }).Count

    foreach ($manifest in @('package.json', 'pyproject.toml', 'Cargo.toml', 'go.mod', 'Gemfile', 'pom.xml', 'build.gradle', 'CMakeLists.txt', 'Makefile')) {
        if (Test-Path -LiteralPath (Join-Path $Repo $manifest) -PathType Leaf) {
            $script:PType = '软件项目'
            $script:PBasis = "构建清单 $manifest"
            return
        }
    }

    $base = (Split-Path -Leaf $Repo).ToLower()
    $hint = ''
    if ($base -match 'dotfiles|config') { $hint = '配置仓库' }
    elseif ($base -match 'notes|wiki|docs|blog') { $hint = '文档仓库' }
    elseif ($base -match 'scripts') { $hint = '脚本仓库' }

    if ($hint) { $script:PType = $hint; $script:PBasis = "路径名 $base"; return }
    if ($n -eq 0) { $script:PType = '空仓库'; $script:PBasis = '暂无跟踪文件'; return }
    if ($n -le 20) { $script:PType = '简单仓库'; $script:PBasis = "$n 个文件，无构建清单"; return }
    if ($md * 10 -ge $n * 6) { $script:PType = '文档仓库'; $script:PBasis = "$n 个文件，文档 $md 个"; return }
    if ($src * 2 -ge $n) { $script:PType = '脚本/配置'; $script:PBasis = "$n 个文件，脚本配置 $src 个"; return }
    $script:PType = '待确认'
    $script:PBasis = "$n 个文件，无明确主类型"
}

function Get-IntentKind([string]$Text) {
    $script:IKind = '未明'
    $script:IBasis = ''
    if (-not $Text) { return }
    $lowered = $Text.ToLower()

    foreach ($phrase in @('不用初始化', '不要初始化', '不需要初始化', '无需初始化', '别初始化')) {
        if ($lowered.Contains($phrase)) { $script:IKind = '临时'; $script:IBasis = '明确不初始化'; return }
    }

    $longWords = @('初始化', '新建项目', '新项目', '建个项目', '搭个项目', '起个项目', '建仓库', '新仓库',
        '长期', '持续维护', '正式项目', '团队协作', '工程化', '产品化', '上线', '部署', '发布',
        '重构', 'init', 'initialize', 'long-term')
    $tempWords = @('临时', '一次性', '单次', '就这一次', '用完就删', '随便', '快速弄', '简单弄', '小脚本',
        '练手', '试试', '看一眼', '改个配置', '备份', '迁移', '清理', '顺手', 'temp', 'temporary', 'one-off')

    $longHits = @($longWords | Where-Object { $lowered.Contains($_) })
    $tempHits = @($tempWords | Where-Object { $lowered.Contains($_) })

    if ($longHits.Count -gt 0 -and $longHits.Count -ge $tempHits.Count) {
        $script:IKind = '长期'
        $script:IBasis = "关键词「$($longHits[0])」"
        return
    }
    if ($tempHits.Count -gt 0) {
        $script:IKind = '临时'
        $script:IBasis = "关键词「$($tempHits[0])」"
    }
}

function Get-Advice([string]$Kind, [string]$ProjectType) {
    if ($Kind -eq '长期') { return '完整初始化' }
    if ($Kind -eq '临时') { return '临时加载，不做全量初始化' }
    if ($ProjectType -eq '软件项目') { return '完整初始化' }
    if ($ProjectType -eq '待确认') { return '询问用户' }
    return '临时加载，不做全量初始化'
}

function Test-RulesOk([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $text = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($null -eq $text) { return $false }
    return $text.Contains('## 自动记录') -and $text.Contains('## 自动提交') -and $text.Contains('会话外改动')
}

function Get-LineCount([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return 0 }
    $lines = Get-Content -LiteralPath $Path -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($null -eq $lines) { return 0 }
    return @($lines).Count
}

function Get-PromptState([string]$Path, [string]$Source) {
    switch (Get-LinkState $Path $Source) {
        'linked' { return '已链接' }
        'other' { return '指向别处' }
        default { return '未建链接' }
    }
}

# ---------------------------------------------------------------- 主流程

$ScriptDir = Get-RealPath $PSScriptRoot
$Root = Find-Root $ScriptDir
if (-not $Root) { [Console]::Error.WriteLine('错误: 找不到仓库根（需含 GLOBAL.md 与 global-skills/）'); exit 2 }
$HomeDir = Get-RealPath $HOME

if ($StartDir) { $Target = Get-RealPath $StartDir } else { $Target = Get-RealPath (Get-Location).Path }

$Repo = $null
if ($script:HasGit) {
    $top = & git -C $Target rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0 -and $top) { $Repo = Get-RealPath ([string]($top | Select-Object -First 1)) }
}

$RoleInfo = Get-Role $Target $Repo $HomeDir
$Role = $RoleInfo[0]
$Note = $RoleInfo[1]
Get-DetectedAgent

$BundleLink = Join-Path $HomeDir '.agents\skills\global-skills'
switch (Get-LinkState $BundleLink (Join-Path $Root 'global-skills')) {
    'linked' { $GsState = '已就位' }
    'other' {
        $t = Get-LinkTarget $BundleLink
        if (-not $t) { $t = $BundleLink }
        $GsState = "指向别处（$t）"
    }
    default { $GsState = '未建链接' }
}

if ($BriefFlag) {
$Lines = New-Object System.Collections.Generic.List[string]
$add = { param($text) $Lines.Add($text) }

& $add "仓库：$Root"
if ($Repo) {
    if ($Repo -ieq $Target) { & $add "启动目录：项目仓库（$Repo），$Note" }
    else { & $add "启动目录：项目仓库（$Repo），从子目录 $Target 启动，$Note" }
} else {
    & $add "启动目录：$Target（$Role），$Note"
}

if ($script:DetKey) {
    & $add ("全局提示词：{0} {1}，全局指令 {2}（生效看上下文有无 {3}）" -f $script:DetLabel, (Get-PromptState $script:DetFile (Join-Path $Root 'GLOBAL.md')), (Format-Short $script:DetFile $HomeDir), $Marker)
} else {
    & $add "全局提示词：未识别 Agent（$($script:DetEvidence)）"
}
& $add "全局技能：$GsState"

if ($Repo) {
    Get-ProjectType $Repo
    Get-IntentKind $IntentText
    & $add "项目类型：$($script:PType)（$($script:PBasis)）→ $(Get-Advice $script:IKind $script:PType)（意图：$($script:IKind)）"

    $agentsMd = Join-Path $Repo 'AGENTS.md'
    $skillsDir = Join-Path $Repo '.agents\skills'
    $agentsLines = Get-LineCount $agentsMd
    $rules = if (Test-RulesOk $agentsMd) { '是' } else { '否' }
    $copilot = if ((Get-LinkState (Join-Path $Repo '.github\copilot-instructions.md') $agentsMd) -eq 'linked') { '是' } else { '否' }
    $hasSkills = if ((Test-Path -LiteralPath $skillsDir) -or (Get-LinkTarget $skillsDir)) { '是' } else { '否' }
    $ignored = '否'
    if ($script:HasGit) {
        & git -C $Repo check-ignore -q -- .agents/skills/ 2>$null
        if ($LASTEXITCODE -eq 0) { $ignored = '是' }
    }
    $uninit = if ($rules -eq '是' -and $hasSkills -eq '是') { '否' } else { '是' }
    $agentsText = if ($agentsLines -gt 0) { "$agentsLines 行" } else { '缺失' }
    & $add "项目：AGENTS.md $agentsText，rules $rules，copilot $copilot，技能 $hasSkills，gitignore $ignored，未初始化 $uninit"

    $readme = Join-Path $Repo 'README.md'
    $readmeText = if (Test-Path -LiteralPath $readme -PathType Leaf) { "$(Get-LineCount $readme) 行" } else { '缺失' }
    $docs = Join-Path $Repo 'docs'
    $docsText = if (Test-Path -LiteralPath $docs -PathType Container) {
        "$(@(Get-ChildItem -LiteralPath $docs -Recurse -File -Force -ErrorAction SilentlyContinue).Count) 个文件"
    } else { '缺失' }
    & $add "可选文档：README $readmeText，docs $docsText"
    & $add '下一步：判场景技能（学习/开发/系统/创作），见 references/loading.md'
} elseif ($Role -eq '系统目录') {
    & $add '下一步：按 system 技能最小改动，不做项目初始化'
} else {
    & $add '下一步：临时加载，不做项目初始化，见 references/safety.md'
}
$Lines | ForEach-Object { Write-Output $_ }
exit 0
}

$Lines = New-Object System.Collections.Generic.List[string]
$add = { param($text) $Lines.Add($text) }

& $add "仓库：$Root"
& $add ''
& $add '## 启动目录'
& $add "角色：$Role"
& $add "结论：$Note"
if ($Repo) {
    if ($Repo -ine $Target) { & $add "子目录：$Target" }
    & $add "仓库根：$Repo"
}

& $add ''
& $add '## 全局提示词'
if ($script:DetKey) {
    & $add "当前 Agent：$($script:DetLabel)"
    & $add "依据：$($script:DetEvidence)"
    & $add '状态：内置'
    & $add "全局指令：$(Format-Short $script:DetFile $HomeDir)（$(Get-PromptState $script:DetFile (Join-Path $Root 'GLOBAL.md'))）"
} else {
    & $add '当前 Agent：未识别'
    & $add "依据：$($script:DetEvidence)"
}
& $add "全局提示词加载：由 Agent 识别 $Marker 判断（脚本只能报告链接状态）"

& $add ''
& $add '## 全局技能'
& $add "状态：$GsState"

if (-not $Repo) {
    & $add ''
    & $add '## 结论'
    if ($Role -eq '系统目录') { & $add '下一步：按 system 技能最小改动' }
    else { & $add '下一步：临时加载，不做项目初始化' }
    $Lines | ForEach-Object { Write-Output $_ }
    exit 0
}

Get-ProjectType $Repo
Get-IntentKind $IntentText
& $add ''
& $add '## 项目类型'
& $add "类型：$($script:PType)（$($script:PBasis)）"
if ($IntentText) {
    $basis = if ($script:IBasis) { $script:IBasis } else { '无关键词' }
    & $add "用户意图：$($script:IKind)（$basis）"
} else {
    & $add '用户意图：未提供（按仓库基线）'
}
& $add "建议：$(Get-Advice $script:IKind $script:PType)"

$agentsMd = Join-Path $Repo 'AGENTS.md'
$skillsDir = Join-Path $Repo '.agents\skills'
& $add ''
& $add '## 项目提示词'
if (Test-Path -LiteralPath $agentsMd -PathType Leaf) { & $add "AGENTS.md：存在（$(Get-LineCount $agentsMd) 行）" }
else { & $add 'AGENTS.md：缺失' }
& $add "rules-ok：$(if (Test-RulesOk $agentsMd) { '是' } else { '否' })"
$ready = (Test-RulesOk $agentsMd) -and ((Test-Path -LiteralPath $skillsDir) -or (Get-LinkTarget $skillsDir))
& $add "未初始化：$(if ($ready) { '否' } else { '是' })"
& $add "copilot-ok：$(if ((Get-LinkState (Join-Path $Repo '.github\copilot-instructions.md') $agentsMd) -eq 'linked') { '是' } else { '否' })"

& $add ''
& $add '## 项目技能'
$skillsTarget = Get-LinkTarget $skillsDir
if ($skillsTarget) {
    & $add ".agents/skills：链接 → $skillsTarget"
    & $add 'skills-ok：是'
} elseif (Test-Path -LiteralPath $skillsDir -PathType Container) {
    $count = @(Get-ChildItem -LiteralPath $skillsDir -Force -ErrorAction SilentlyContinue | Where-Object { $_.PSIsContainer -or $_.LinkType }).Count
    & $add ".agents/skills：目录（$count 个技能）"
    & $add 'skills-ok：是'
} else {
    & $add '.agents/skills：未建'
    & $add 'skills-ok：否'
}
$gitignoreOk = '否'
if ($script:HasGit) {
    & git -C $Repo check-ignore -q -- .agents/skills/ 2>$null
    if ($LASTEXITCODE -eq 0) { $gitignoreOk = '是' }
}
& $add "gitignore-ok：$gitignoreOk"

& $add ''
& $add '## 项目基本情况'
& $add "项目路径：$Target"
$branch = ''
if ($script:HasGit) { $branch = [string](& git -C $Repo branch --show-current 2>$null) }
if (-not $branch) { $branch = '（游离）' }
& $add "git 分支：$branch"
$changes = @()
if ($script:HasGit) { $changes = @(& git -C $Repo status --short 2>$null | Where-Object { $_ }) }
& $add "未提交改动：$($changes.Count)"
foreach ($line in ($changes | Select-Object -First 3)) { & $add "  $line" }
$gitignore = Join-Path $Repo '.gitignore'
if (Test-Path -LiteralPath $gitignore -PathType Leaf) { & $add ".gitignore：存在（$(Get-LineCount $gitignore) 行）" }
else { & $add '.gitignore：缺失' }
$readme = Join-Path $Repo 'README.md'
if (Test-Path -LiteralPath $readme -PathType Leaf) { & $add "README.md：存在（$(Get-LineCount $readme) 行）" }
else { & $add 'README.md：缺失' }
$docs = Join-Path $Repo 'docs'
if (Test-Path -LiteralPath $docs -PathType Container) {
    & $add "docs：存在（$(@(Get-ChildItem -LiteralPath $docs -Recurse -File -Force -ErrorAction SilentlyContinue).Count) 个文件）"
} else { & $add 'docs：缺失' }

$Lines | ForEach-Object { Write-Output $_ }
