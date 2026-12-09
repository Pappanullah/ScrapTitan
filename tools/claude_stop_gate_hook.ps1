# C:\Dev\Roblox\ScrapTitan\tools\claude_stop_gate_hook.ps1
$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"
Set-Location C:\Dev\Roblox\ScrapTitan

$out = lune run tests/run_all.luau 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error "[STOP-HOOK] Lune 14-Check QA fehlgeschlagen!`n$out"
    exit 2
}
exit 0
