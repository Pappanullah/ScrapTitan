---
type: gesetz
status: aktuell
beweisstufe: C
bereich: code
gesetz: 3
tags: [gesetz]
aliases: [Trove-Import]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:783
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 3: Trove nur ueber Shared/utils

TL;DR: Trove wird nur ueber Shared:WaitForChild(utils):WaitForChild(Trove) geladen, nie ueber Packages.Trove.

## Text
Richtig:
```lua
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))
```
Verboten: `ReplicatedStorage.Packages.Trove` oder `Packages.Trove`.

## Warum
CLAUDE.md: der `_Index`-Pfad stuerzt zur Laufzeit ab (Stufe D, nicht selbst nachgestellt).

## Pruefbefehl
- Test 12 (0 Vorkommen von `Packages.Trove` in allen `src/**/*.luau`; 24.12.2026 bestanden, Stufe C)

## Fundstellen im Code
- Modul: `src/shared/utils/Trove.luau`
- Beispiele: `src/client/controllers/FtueGuideController.luau:10`, `src/client/ui/ContextOfferHud.luau:15`
- Mehrzeilige Schreibweise: `src/client/ui/ChipStack.luau:10`

## Bekannte Verstoesse und Luecken
Kein Code-Verstoss bekannt. M-0748: Das Werkzeug `vorab.py` meldete Trove-Texte in `tests/` faelschlich (Fehlalarm).

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_01_Strict]], [[FtueGuideController]], [[ContextOfferHud]], [[Fallstricke]]
