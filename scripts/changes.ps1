# Change control for the main notes.
#   -Check               shows what changed since the last registration
#   -RegisterDiary       registers only today's diary
#   -Register 'a','b'    registers only these files (paths relative to the memory folder)
#   -RegisterAll         registers everything as it is now (used by the installer)
# The "inbox" and ".obsidian" folders stay out. ASCII only on purpose (PowerShell 5.1).
param(
    [switch]$Check,
    [string[]]$Register,
    [switch]$RegisterDiary,
    [switch]$RegisterAll
)
$ErrorActionPreference = 'Stop'

$config = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'config.json')) | ConvertFrom-Json
$source = $config.memoryPath
$registry = Join-Path $PSScriptRoot 'registry.json'

if (-not (Test-Path -LiteralPath "$source\MAP.md")) {
    throw "Memory folder unavailable: $source. Is the cloud drive app open?"
}
$root = (Get-Item -LiteralPath $source).FullName.TrimEnd('\')

function Get-Fingerprint([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}
function Get-MainNote {
    foreach ($f in Get-ChildItem -LiteralPath $root -Recurse -File -Force) {
        $rel = $f.FullName.Substring($root.Length + 1)
        if ($rel -like 'inbox\*' -or $rel -like '.obsidian\*' -or $f.Name -eq 'desktop.ini') { continue }
        [pscustomobject]@{ Rel = $rel; File = $f }
    }
}

$saved = @{}
if (Test-Path -LiteralPath $registry) {
    $json = [IO.File]::ReadAllText($registry) | ConvertFrom-Json
    foreach ($p in $json.PSObject.Properties) { $saved[$p.Name] = $p.Value }
}

if ($RegisterAll) { $saved = @{}; $Register = @(Get-MainNote | ForEach-Object { $_.Rel }) }
if ($RegisterDiary) {
    $today = (Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $Register = @($Register | Where-Object { $_ }) + "diary\$today.md"
}

if ($Register) {
    foreach ($item in $Register) {
        $rel = $item.Replace('/', '\').TrimStart('\')
        $path = Join-Path $root $rel
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            $saved[$rel] = Get-Fingerprint $path
            "REGISTERED  $rel"
        } elseif ($saved.ContainsKey($rel)) {
            $saved.Remove($rel)
            "REMOVED     $rel"
        } else {
            throw "File not found: $rel"
        }
    }
    $sorted = [ordered]@{}
    foreach ($k in ($saved.Keys | Sort-Object)) { $sorted[$k] = $saved[$k] }
    [IO.File]::WriteAllText($registry, ($sorted | ConvertTo-Json))
}

if ($Check) {
    $changes = 0
    $seen = @{}
    foreach ($n in Get-MainNote) {
        $rel = $n.Rel
        $seen[$rel] = $true
        if (-not $saved.ContainsKey($rel)) {
            "NEW         $rel"; $changes++
        } else {
            try { $now = Get-Fingerprint $n.File.FullName } catch { $now = $null }
            if (-not $now) { "UNREADABLE  $rel"; $changes++ }
            elseif ($now -ne $saved[$rel]) { "CHANGED     $rel (at $($n.File.LastWriteTime))"; $changes++ }
        }
    }
    foreach ($rel in ($saved.Keys | Sort-Object)) {
        if (-not $seen.ContainsKey($rel)) { "MISSING     $rel"; $changes++ }
    }
    if ($changes -eq 0) { "OK: no main note changed outside the registry ($($saved.Count) files)." }
}
