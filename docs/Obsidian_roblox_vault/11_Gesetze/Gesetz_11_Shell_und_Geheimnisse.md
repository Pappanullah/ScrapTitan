---
type: gesetz
status: aktuell
beweisstufe: D
bereich: werkzeuge
gesetz: 11
tags: [gesetz]
aliases: [Shell-Gesetz]
quelle: CLAUDE.md Abschnitt 2 und 3, .claude/rules/scraptitan-laws.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 11: PowerShell 5.1 und Geheimnisse

TL;DR: PowerShell-Befehle ohne && und ||, vor Rokit/Git den PATH setzen, API-Schluessel nie ausgeben, loggen, speichern oder committen.

## Text
- In PowerShell-5.1-Befehlen kein `&&`, kein `||`: `;` und `if ($LASTEXITCODE -eq 0) { ... }`.
- Vor Rokit- oder Git-Befehlen den PATH setzen:
```powershell
$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"
```
- `RBXCLOUD_API_KEY` und `ASPHALT_API_KEY` nie ausgeben, loggen, in Dateien schreiben oder committen. Keine `.env` lesen, nie `docs/roblox_backup_codes.txt`.

## Warum
Windows-Standardshell hat die Operatoren nicht. Schluessel in Logs oder Commits sind verloren (Stufe D).

## Pruefbefehl
- **Kein Test.** Auto-Modus der Desktop-App blockt `Read(**/.env*)`, `Bash(*ASPHALT_API_KEY*)`, `Bash(*RBXCLOUD_API_KEY*)` (Stufe D: Regelanzeige der Sitzung vom 24.12.2026, nicht per Test belegt).
- In der Git-Bash dieser Sitzung gelten `&&` und `||` technisch, die Regel betrifft Befehle fuer den Nutzer in PowerShell.

## Fundstellen im Code
- `tools/sync_all.ps1` setzt den PATH selbst, liest den Asphalt-Schluessel aus der Benutzer-Umgebung (Zeile 8) und setzt ihn nur fuer den eigenen Prozess und dessen Kindprozess `asphalt` (Zeile 10); der Wert wird nicht ausgegeben (Stufe D, Datei gelesen, Wert nicht angesehen)
- `tools/release_gate.ps1`

## Bekannte Verstoesse und Luecken
Keine bekannt.

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_02_Asphalt_Whitelist]], [[Gesetz_12_Release_Gate]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]]
