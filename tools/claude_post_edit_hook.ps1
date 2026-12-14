# C:\Dev\Roblox\ScrapTitan\tools\claude_post_edit_hook.ps1
# "Continue": sonst bricht stderr von stylua/selene das Skript mit Code 1 ab; Claude blockiert erst bei 2
$ErrorActionPreference = "Continue"
$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"

$rawInput = [Console]::In.ReadToEnd()
if (-not $rawInput) { exit 0 }

$payload = $rawInput | ConvertFrom-Json
$filePath = $payload.tool_input.file_path
if (-not $filePath) { exit 0 }

# Nur bei .luau-Dateien unter src/ oder tests/ prüfen
if ($filePath -notmatch '\.luau$') { exit 0 }
if (-not (Test-Path -LiteralPath $filePath)) { exit 0 }

Set-Location C:\Dev\Roblox\ScrapTitan

# 1) Sofort stylua formatieren (oder nur prüfen)
stylua --check $filePath 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    [Console]::Error.WriteLine("[HOOK] StyLua Format-Abweichung in $filePath -> fuehre 'stylua $filePath' aus.")
    exit 2
}

# 2) Selene auf der geänderten Datei (schnell, < 0.3s)
if ($filePath -match '[\\/]src[\\/]') {
    $seleneOut = selene $filePath 2>&1
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine("[HOOK] Selene-Fehler in ${filePath}:`n$($seleneOut -join "`n")")
        exit 2
    }
}

exit 0
