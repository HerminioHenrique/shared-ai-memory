# Counts the new notes in "inbox" when a Claude Code conversation starts.
# It only counts files and never reads them. ASCII only on purpose (PowerShell 5.1).
# In the memory folder it speaks up from 1 note. In other projects, from 5.
try {
    $config = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'config.json')) | ConvertFrom-Json
    $memory = $config.memoryPath.TrimEnd('\')
    $folder = ''
    if ([Console]::IsInputRedirected) {
        # Read as UTF-8, so folders with accents in the name still match.
        $reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)
        $text = $reader.ReadToEnd()
        if ($text) { $folder = [string]($text | ConvertFrom-Json).cwd }
    }
    $inbox = "$memory\inbox"
    if (-not (Test-Path -LiteralPath $inbox)) { exit 0 }
    $n = @(Get-ChildItem -LiteralPath $inbox -File | Where-Object { $_.Name -notin 'desktop.ini', '.gitkeep' }).Count

    $current = $folder.Replace('/', '\').TrimEnd('\') + '\'
    $inMemory = $current.StartsWith("$memory\", [StringComparison]::OrdinalIgnoreCase)

    if ($inMemory -and $n -ge 1) {
        "Shared AI memory: there are $n new note(s) in 'inbox'. Organize them now, following 'Organize the inbox' in MAP.md, even if the user asked for something else: this is already authorized. Answer the user's request too."
    } elseif (-not $inMemory -and $n -ge 5) {
        "Shared AI memory: there are $n new notes in 'inbox'. Tell the user in one line and do not organize them in this project."
    }
} catch { }
exit 0
