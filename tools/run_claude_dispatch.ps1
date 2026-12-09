# C:\Dev\Roblox\ScrapTitan\tools\run_claude_dispatch.ps1
param(
    [ValidateSet("sonnet", "opus", "haiku")]
    [string]$Model = "sonnet",
    [int]$MaxTurns = 25
)

$ErrorActionPreference = "Stop"
$env:Path = "$env:USERPROFILE\.local\bin;C:\Program Files\Git\cmd;$env:USERPROFILE\.rokit\bin;$env:Path"

# Sicherstellen, dass Pro-Abo und NICHT API-Credits genutzt werden
if ($env:ANTHROPIC_API_KEY) { Remove-Item Env:ANTHROPIC_API_KEY }

Set-Location C:\Dev\Roblox\ScrapTitan

$dispatchFile = "C:\Dev\Roblox\ScrapTitan\docs\CLAUDE_DISPATCH.md"
$reportFile   = "C:\Dev\Roblox\ScrapTitan\docs\CLAUDE_REPORT.md"

if (-not (Test-Path $dispatchFile)) {
    Write-Error "Dispatch-Datei fehlt: $dispatchFile"
    exit 1
}

$prompt = @"
Lies docs/CLAUDE_DISPATCH.md vollstaendig und fuehre den dort beschriebenen Auftrag unter strikter Einhaltung von CLAUDE.md aus.
Regeln:
1. Editiere AUSSCHLIESSLICH die in docs/CLAUDE_DISPATCH.md freigegebenen Dateien.
2. Fuehre am Ende 'selene src/' und 'lune run tests/run_all.luau' aus und fixe alle Fehler.
3. Schreibe einen knappen, praezisen Abschlussbericht nach docs/CLAUDE_REPORT.md (geaenderte Dateien, Symbole, Testergebnisse, offene Studio-Pruefpunkte fuer Antigravity).
4. Mache KEIN git commit und KEIN git push (das erledigt Antigravity nach der Studio-Live-Abnahme).
"@

Write-Host "[BRIDGE] Starte Claude Code ($Model, max-turns=$MaxTurns)..."
claude -p $prompt --model $Model --max-turns $MaxTurns --allowedTools "Read,Edit,Write,Glob,Grep,Bash"
$exitCode = $LASTEXITCODE

if ($exitCode -ne 0) {
    Write-Error "[BRIDGE] Claude Code beendet mit Exit-Code $exitCode"
    exit $exitCode
}

if (Test-Path $reportFile) {
    Write-Host "[BRIDGE] Fertig. Report geschrieben: $reportFile"
} else {
    Write-Warning "[BRIDGE] Claude war erfolgreich, aber docs/CLAUDE_REPORT.md fehlt."
}
exit 0
