---
type: gesetz
status: aktuell
beweisstufe: C
bereich: code
gesetz: 6
tags: [gesetz]
aliases: [Zirkel-Verbot]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:196
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 6: Keine zirkulaeren requires

TL;DR: DockTrophyService laedt SalvageService nicht. WorldBuilderService laedt tatsaechlich AnalyticsService, CarryService, PlayerDataService, SecurityAudit und ToolVisualService (`WorldBuilderService.luau:15-19`); Test 4 erlaubt genau diese fuenf Partner und sonst nichts.

## Text
- `WorldBuilderService.luau` darf keine Gameplay-Services per `require()` laden.
- `DockTrophyService.luau` darf `SalvageService.luau` nicht per `require()` laden.

## Warum
Zirkulaere `require()` blockieren oder liefern `nil` beim Start (Stufe D, allgemeines Luau-Wissen).

## Pruefbefehl
- Test 4 (24.12.2026 bestanden, Stufe C). Er erlaubt fuer WorldBuilderService diese Partner: AnalyticsService, CarryService, PlayerDataService, SecurityAudit, ToolVisualService.

## Fundstellen im Code
- `src/server/services/WorldBuilderService.luau`
- `src/server/services/DockTrophyService.luau`
- Test 4: Block ab `tests/run_all.luau:196`, Whitelist der fuenf Partner bei `:203-209`

## Bekannte Verstoesse und Luecken
Widerspruch: Das Gesetz sagt keine Gameplay-Services, der Test duldet fuenf Partner. Bei Zweifel gilt der Test (Code gewinnt).
Luecke des Tests (Stufe D, `tests/run_all.luau:215-219`): geprueft werden nur Zeilen, die `require(` und `script.Parent` enthalten. Ein Dienst, der ueber `Shared:WaitForChild(...)` oder einen anderen Weg geladen wird, bleibt ungeprueft.

## Siehe auch
[[Gesetze_Uebersicht]], [[WorldBuilderService]], [[DockTrophyService]], [[SalvageService]], [[Fallstricke]]
