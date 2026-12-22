# Daily backup of the memory folder as a dated .zip.
# Keeps the 30 most recent ones plus the last one of each month. ASCII only on purpose (PowerShell 5.1).
param(
    [int]$WaitMinutes = 15,
    [datetime]$Date = (Get-Date)
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$config = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'config.json')) | ConvertFrom-Json
$source = $config.memoryPath
$target = $config.backupPath
$log = Join-Path $target 'backup.log'

function Write-Log([string]$Text) {
    $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $Text"
    [IO.File]::AppendAllText($log, $line + [Environment]::NewLine)
    $line
}

$stamp = $Date.ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$name = "memory-$stamp.zip"
$final = Join-Path $target $name
$temp = "$final.partial"

try {
    # After the computer starts, a cloud drive can take a while to appear.
    $map = "$source\MAP.md"  # Join-Path fails when the drive does not exist
    $deadline = (Get-Date).AddMinutes($WaitMinutes)
    while (-not (Test-Path -LiteralPath $map)) {
        if ((Get-Date) -ge $deadline) { throw "Memory folder unavailable: $source. Is the cloud drive app open?" }
        Start-Sleep -Seconds 20
    }

    $root = (Get-Item -LiteralPath $source).FullName.TrimEnd('\')
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }

    $written = 0
    $skipped = @()
    $zip = [IO.Compression.ZipFile]::Open($temp, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($i in Get-ChildItem -LiteralPath $root -Recurse -Force) {
            $rel = $i.FullName.Substring($root.Length + 1).Replace('\', '/')
            if ($i.PSIsContainer) { [void]$zip.CreateEntry("$rel/"); continue }
            if ($i.Name -eq 'desktop.ini') { continue }
            # Google documents are only shortcuts and cannot be copied.
            if ($i.Extension -in '.gdoc', '.gsheet', '.gslides', '.gform', '.gdraw') { $skipped += $rel; continue }
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $i.FullName, $rel)
            $written++
        }
    } finally { $zip.Dispose() }

    # Check the file before giving it the final name.
    $zip = [IO.Compression.ZipFile]::OpenRead($temp)
    try { $read = @($zip.Entries | Where-Object { -not $_.FullName.EndsWith('/') }).Count } finally { $zip.Dispose() }
    if ($read -ne $written -or $written -eq 0) { throw "Check failed: $read of $written files." }
    Move-Item -LiteralPath $temp -Destination $final -Force

    # Cleanup: only touches files with the exact backup name.
    $all = @(Get-ChildItem -LiteralPath $target -File |
        Where-Object { $_.Name -match '^memory-\d{4}-\d{2}-\d{2}\.zip$' } | Sort-Object Name -Descending)
    $keep = @{}
    $all | Select-Object -First 30 | ForEach-Object { $keep[$_.Name] = $true }
    $all | Group-Object { $_.Name.Substring(7, 7) } | ForEach-Object { $keep[$_.Group[0].Name] = $true }
    $old = @($all | Where-Object { -not $keep.ContainsKey($_.Name) })
    $old | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }

    $warning = ''
    if ($skipped.Count) { $warning = " WARNING, Google documents not in the backup: $($skipped -join ', ')" }
    Write-Log "OK     $name, $written files, $($old.Count) old backups deleted.$warning"
    exit 0
} catch {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
    Write-Log "FAILED $($_.Exception.Message)"
    exit 1
}
