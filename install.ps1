# Installs or removes shared-ai-memory. Windows only, no administrator rights needed.
# ASCII only on purpose (PowerShell 5.1).
param(
    [ValidateSet('', 'Muse', 'Claude Code')]
    [string]$MainAI,     # the only AI that changes the main notes
    [string]$MemoryPath,
    [string]$BackupPath,
    [string]$BackupTime,
    [switch]$Yes,        # accept the defaults and do not ask anything
    [switch]$Uninstall,  # removes the automation, never the notes or the backups
    [string]$ClaudeHome = $(if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { "$env:USERPROFILE\.claude" }),
    [string]$StateFile = "$env:USERPROFILE\.shared-ai-memory.json",
    [string]$TaskName = 'Shared AI Memory Backup'
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false)
$startMark = '<!-- shared-ai-memory:start -->'
$endMark = '<!-- shared-ai-memory:end -->'
$settingsFile = "$ClaudeHome\settings.json"
$globalFile = "$ClaudeHome\CLAUDE.md"
$skillFile = "$ClaudeHome\skills\diary\SKILL.md"

function Read-Text([string]$Path) { [IO.File]::ReadAllText($Path) }
function Write-Text([string]$Path, [string]$Text) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
    [IO.File]::WriteAllText($Path, $Text, $utf8)
}
function Read-Answer([string]$Question, [string]$Default) {
    if ($Yes) { return $Default }
    $answer = Read-Host "$Question`n  [Enter = $Default]"
    if ([string]::IsNullOrWhiteSpace($answer)) { $Default } else { $answer.Trim().Trim('"') }
}
function Resolve-Folder([string]$Path) {
    if ($Path -notmatch '^[A-Za-z]:\\.+') { throw "Use a full path to a folder, such as C:\Users\you\shared-ai-memory. Got: $Path" }
    [IO.Path]::GetFullPath($Path).TrimEnd('\')
}
function Test-Inside([string]$Child, [string]$Parent) {
    "$Child\".StartsWith("$Parent\", [StringComparison]::OrdinalIgnoreCase)
}
function Set-Prop($Object, [string]$Name, $Value) {
    # An existing property keeps its place in the file.
    if ($Object.PSObject.Properties[$Name]) { $Object.$Name = $Value }
    else { $Object | Add-Member -NotePropertyName $Name -NotePropertyValue $Value }
}
function Read-Settings {
    if (-not (Test-Path -LiteralPath $settingsFile)) { return [pscustomobject]@{} }
    $text = Read-Text $settingsFile
    if ([string]::IsNullOrWhiteSpace($text)) { return [pscustomobject]@{} }
    try { $text | ConvertFrom-Json } catch { throw "Your Claude settings file is not valid JSON, so nothing was changed: $settingsFile" }
}
function Save-Settings($Settings) {
    $json = $Settings | ConvertTo-Json -Depth 100
    [void]($json | ConvertFrom-Json)
    Write-Text $settingsFile $json
}
function Backup-File([string]$Path) {
    if (Test-Path -LiteralPath $Path) {
        $copy = "$Path.before-shared-ai-memory-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -LiteralPath $Path -Destination $copy
        "  Safety copy: $copy"
    }
}
function Remove-OurHook($Settings, [string]$ScriptPath) {
    # Removes only our own hook and leaves any other in place.
    if (-not $Settings.hooks -or -not $Settings.hooks.SessionStart) { return }
    $groups = @()
    foreach ($g in @($Settings.hooks.SessionStart)) {
        $others = @($g.hooks | Where-Object { -not ($_.args -contains $ScriptPath) })
        if ($others.Count -eq @($g.hooks).Count) { $groups += $g }
        elseif ($others.Count) { Set-Prop $g 'hooks' ([object[]]$others); $groups += $g }
    }
    if ($groups.Count) { Set-Prop $Settings.hooks 'SessionStart' ([object[]]$groups) }
    else {
        $Settings.hooks.PSObject.Properties.Remove('SessionStart')
        if (-not @($Settings.hooks.PSObject.Properties).Count) { $Settings.PSObject.Properties.Remove('hooks') }
    }
}
function Get-WithoutBlock([string]$Text) {
    $pattern = '(\r?\n)*' + [regex]::Escape($startMark) + '[\s\S]*?' + [regex]::Escape($endMark) + '(\r?\n)?'
    [regex]::Replace($Text, $pattern, '')
}

$state = $null
if (Test-Path -LiteralPath $StateFile) { $state = Read-Text $StateFile | ConvertFrom-Json }

# ---------------------------------------------------------------- uninstall
if ($Uninstall) {
    if (-not $state) { 'shared-ai-memory is not installed for this user. Nothing to remove.'; exit 0 }
    $withClaude = $state.mainAI -eq 'Claude Code'
    'This removes the daily backup task and its scripts.'
    if ($withClaude) { 'It also removes the Claude Code hook, permissions, /diary skill and global instructions.' }
    'Your notes and your backups stay where they are.'
    if (-not $Yes -and (Read-Host 'Continue? (y/n)') -notmatch '^\s*y') { 'Cancelled. Nothing was changed.'; exit 0 }

    if ($withClaude) {
        $settings = Read-Settings
        Backup-File $settingsFile
        Backup-File $globalFile
        Remove-OurHook $settings "$($state.backupPath)\tools\count-inbox.ps1"
        if ($settings.permissions -and $settings.permissions.allow) {
            $left = @($settings.permissions.allow | Where-Object { $_ -notin @($state.addedRules) })
            if ($left.Count) { Set-Prop $settings.permissions 'allow' ([object[]]$left) }
            else {
                $settings.permissions.PSObject.Properties.Remove('allow')
                if (-not @($settings.permissions.PSObject.Properties).Count) { $settings.PSObject.Properties.Remove('permissions') }
            }
        }
        if (Test-Path -LiteralPath $settingsFile) { Save-Settings $settings }
        if (Test-Path -LiteralPath $globalFile) { Write-Text $globalFile (Get-WithoutBlock (Read-Text $globalFile)) }
        if ((Test-Path -LiteralPath $skillFile) -and (Read-Text $skillFile).Contains('<!-- shared-ai-memory -->')) {
            Remove-Item -LiteralPath $skillFile
            if (-not (Get-ChildItem -LiteralPath (Split-Path $skillFile) -Force)) { Remove-Item -LiteralPath (Split-Path $skillFile) }
        }
    }
    if (Get-ScheduledTask -TaskName $state.taskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $state.taskName -Confirm:$false
    }
    foreach ($n in 'backup.ps1', 'changes.ps1', 'count-inbox.ps1', 'config.json', 'registry.json') {
        $file = "$($state.backupPath)\tools\$n"
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    Remove-Item -LiteralPath $StateFile
    "Done. Your notes are still in:   $($state.memoryPath)"
    "Your backups are still in:       $($state.backupPath)"
    exit 0
}

# ---------------------------------------------------------------- questions
$defaultMemory = "$env:USERPROFILE\shared-ai-memory"
if ($state) { $defaultMemory = $state.memoryPath }
else {
    $cloud = foreach ($d in [IO.DriveInfo]::GetDrives()) {
        foreach ($n in 'My Drive', 'Meu Drive', 'Mi unidad') { "$($d.Name)$n" }
    }
    $cloud = @($cloud) + $env:OneDrive | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
    if ($cloud) { $defaultMemory = "$cloud\shared-ai-memory" }
    if (-not $MemoryPath -and (-not $cloud -or $cloud -eq $env:OneDrive)) {
        'NOTE: Google Drive for desktop was not found on this computer.'
        'It is strongly recommended: with it, all your AIs can use the same memory, even on your phone.'
        'You can stop now, install it from https://www.google.com/drive/download/ and run this again.'
        ''
    }
}
$defaultBackup = "$([Environment]::GetFolderPath('MyDocuments'))\shared-ai-memory-backups"
$defaultTime = '20:00'
if ($state) { $defaultBackup = $state.backupPath; $defaultTime = $state.backupTime }

if (-not $MainAI) {
    $defaultMain = if ($state -and $state.mainAI -eq 'Claude Code') { '2' } else { '1' }
    $choice = Read-Answer "Which AI will be the main one, the only one that changes your notes?`n  1 = Muse, by Meta (free plan, works through Google Drive)`n  2 = Claude Code (needs a paid Claude plan, works on this computer)" $defaultMain
    $MainAI = switch -Regex ($choice) { '^(1|muse)$' { 'Muse' } '^(2|claude( code)?)$' { 'Claude Code' } default { throw "Answer 1 or 2. Got: $choice" } }
}
$useClaude = $MainAI -eq 'Claude Code'
if (-not $MemoryPath) { $MemoryPath = Read-Answer 'Where should your memory folder be? Google Drive is recommended.' $defaultMemory }
if (-not $BackupPath) { $BackupPath = Read-Answer 'Where should the daily backups go? Keep them outside the memory folder.' $defaultBackup }
if (-not $BackupTime) { $BackupTime = Read-Answer 'At what time should the daily backup run? (24-hour format)' $defaultTime }

# ---------------------------------------------------------------- checks, before touching anything
$memory = Resolve-Folder $MemoryPath
$backup = Resolve-Folder $BackupPath
$repo = $PSScriptRoot.TrimEnd('\')
if ((Test-Inside $memory $backup) -or (Test-Inside $backup $memory)) { throw 'The memory folder and the backup folder must not be inside each other.' }
foreach ($p in $memory, $backup) {
    if ((Test-Inside $p $repo) -or (Test-Inside $repo $p)) { throw "Choose a folder outside the one you downloaded: $p" }
}
if ($BackupTime -notmatch '^([01]?\d|2[0-3]):[0-5]\d$') { throw "Invalid time: $BackupTime. Use the 24-hour format, such as 20:00." }
foreach ($p in $memory, $backup) {
    if (-not (Test-Path -LiteralPath $p.Substring(0, 3))) { throw "Drive not found: $($p.Substring(0, 3))" }
}
if ((Test-Path -LiteralPath $memory) -and -not (Test-Path -LiteralPath "$memory\MAP.md") -and
    @(Get-ChildItem -LiteralPath $memory -Force | Where-Object { $_.Name -ne 'desktop.ini' }).Count) {
    throw "This folder already has other files. Choose a new or empty folder: $memory"
}
if ($state -and ($state.memoryPath -ne $memory -or $state.backupPath -ne $backup)) {
    throw 'Already installed with other folders. Run uninstall.cmd first (it keeps your notes), then install again.'
}
if ($state -and $state.mainAI -eq 'Claude Code' -and -not $useClaude) {
    throw 'Claude Code is the main AI now. To switch to Muse, run uninstall.cmd first (it keeps your notes), then install again.'
}
$settings = if ($useClaude) { Read-Settings }
$skillIsTheirs = (Test-Path -LiteralPath $skillFile) -and -not (Read-Text $skillFile).Contains('<!-- shared-ai-memory -->')

''
'This is what will happen:'
"  Main AI:         $MainAI"
"  Memory folder:   $memory  (your notes are never overwritten)"
"  Backup folder:   $backup"
"  Daily backup at: $BackupTime"
if ($useClaude) {
    "  Claude Code:     adds instructions, the /diary skill, 6 permissions and 1 start hook to $ClaudeHome"
    '  Your current Claude settings are kept, and a safety copy is made first.'
}
if (-not $Yes -and (Read-Host 'Continue? (y/n)') -notmatch '^\s*y') { 'Cancelled. Nothing was changed.'; exit 0 }
''

# ---------------------------------------------------------------- memory folder and scripts
$tools = "$backup\tools"
$toolsQuoted = $tools.Replace("'", "''")
function Expand-Text([string]$Text) { $Text.Replace('{{TOOLS_PATH}}', $toolsQuoted).Replace('{{MEMORY_PATH}}', $memory) }

$template = "$repo\shared-ai-memory"
[void][IO.Directory]::CreateDirectory($memory)
$isNew = -not (Test-Path -LiteralPath "$memory\MAP.md")
foreach ($d in Get-ChildItem -LiteralPath $template -Recurse -Directory) {
    [void][IO.Directory]::CreateDirectory($memory + $d.FullName.Substring($template.Length))
}
if ($isNew) {
    # MAP.md goes last, so a half-copied folder never looks finished.
    $files = @(Get-ChildItem -LiteralPath $template -Recurse -File | Where-Object { $_.Name -ne '.gitkeep' } |
        Sort-Object { $_.Name -eq 'MAP.md' })
    foreach ($f in $files) { Write-Text ($memory + $f.FullName.Substring($template.Length)) (Expand-Text (Read-Text $f.FullName)) }
    '  Memory folder created.'
} else { '  Memory folder already there, notes kept as they are.' }

# Only this line of MAP.md is ever changed in an existing memory.
$mapText = Read-Text "$memory\MAP.md"
$newMap = [regex]::Replace($mapText, '(?m)^(- \*\*Main AI:\*\*)[^\r\n]*', "`$1 $MainAI")
if ($newMap -ne $mapText) { Write-Text "$memory\MAP.md" $newMap }

$scripts = @('backup.ps1')
if ($useClaude) { $scripts += 'changes.ps1', 'count-inbox.ps1' }
foreach ($n in $scripts) { Write-Text "$tools\$n" (Read-Text "$repo\scripts\$n") }
Write-Text "$tools\config.json" ([ordered]@{ memoryPath = $memory; backupPath = $backup } | ConvertTo-Json)
if ($useClaude -and -not (Test-Path -LiteralPath "$tools\registry.json")) { [void](& "$tools\changes.ps1" -RegisterAll) }
'  Scripts installed.'

# ---------------------------------------------------------------- Claude Code
# Saved before the changes, so uninstall works even if a later step fails.
function Save-State($Rules) {
    Write-Text $StateFile ([ordered]@{
        mainAI = $MainAI; memoryPath = $memory; backupPath = $backup; backupTime = $BackupTime
        taskName = $TaskName; addedRules = [object[]]@($Rules)
    } | ConvertTo-Json)
}
if (-not $useClaude) { Save-State @() }
else {
    Backup-File $settingsFile
    Backup-File $globalFile

    $slash = '//' + $memory.Substring(0, 1).ToLowerInvariant() + $memory.Substring(2).Replace('\', '/')
    $rules = @(
        "Read($slash/MAP.md)"
        "Read($slash/diary/**)"
        "Edit($slash/diary/**)"
        "PowerShell(& '$toolsQuoted\changes.ps1' -Check)"
        "PowerShell(& '$toolsQuoted\changes.ps1' -RegisterDiary)"
        'PowerShell(Get-Date *)'
    )
    if (-not $settings.permissions) { Set-Prop $settings 'permissions' ([pscustomobject]@{}) }
    $allow = @($settings.permissions.allow | Where-Object { $_ })
    $added = @($rules | Where-Object { $_ -notin $allow })
    Set-Prop $settings.permissions 'allow' ([object[]]($allow + $added))

    $hookScript = "$tools\count-inbox.ps1"
    Remove-OurHook $settings $hookScript
    if (-not $settings.hooks) { Set-Prop $settings 'hooks' ([pscustomobject]@{}) }
    $hook = [pscustomobject]@{
        matcher = 'startup|resume|clear'
        hooks   = [object[]]@([pscustomobject]@{
            type    = 'command'
            command = 'powershell.exe'
            args    = [object[]]@('-NoProfile', '-ExecutionPolicy', 'RemoteSigned', '-File', $hookScript)
            timeout = 15
        })
    }
    Set-Prop $settings.hooks 'SessionStart' ([object[]](@($settings.hooks.SessionStart | Where-Object { $_ }) + $hook))

    $allAdded = @(@($state.addedRules) + $added | Where-Object { $_ } | Select-Object -Unique)
    Save-State $allAdded
    Save-Settings $settings

    $current = ''
    if (Test-Path -LiteralPath $globalFile) { $current = (Get-WithoutBlock (Read-Text $globalFile)).TrimEnd() }
    if ($current) { $current += "`r`n`r`n" }
    Write-Text $globalFile ($current + $startMark + "`r`n" + (Expand-Text (Read-Text "$repo\claude\global-CLAUDE.md")).Trim() + "`r`n" + $endMark + "`r`n")

    if ($skillIsTheirs) { "  WARNING: you already have your own 'diary' skill, so it was kept and ours was not installed." }
    else { Write-Text $skillFile (Expand-Text (Read-Text "$repo\claude\skills\diary\SKILL.md")) }
    '  Claude Code configured.'
}

# ---------------------------------------------------------------- daily backup
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy RemoteSigned -File `"$tools\backup.ps1`""
$trigger = New-ScheduledTaskTrigger -Daily -At $BackupTime
$options = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 1)
[void](Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $options -Description 'Daily backup of the shared-ai-memory folder' -Force)
"  Daily backup scheduled at $BackupTime. Running the first one now:"
$result = & powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$tools\backup.ps1" -WaitMinutes 0
"  $result"
if ($LASTEXITCODE -ne 0) { throw 'The first backup failed. See the message above.' }

''
'All done. Your memory folder:'
"  $memory"
''
if ($useClaude) { 'Next: open this folder in Claude Code and send the first message from the README.' }
else { 'Next: connect Google Drive in Muse and send it the first message from the README.' }
