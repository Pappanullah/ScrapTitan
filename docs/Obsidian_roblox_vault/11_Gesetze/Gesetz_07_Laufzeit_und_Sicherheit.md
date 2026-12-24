---
type: gesetz
status: aktuell
beweisstufe: C
bereich: sicherheit
gesetz: 7
tags: [gesetz]
aliases: [Runtime-Gesetz]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:374,462,507,661, src/server/services/SecurityAudit.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 7: Leistung, Physik und Sicherheit

TL;DR: Kein GetDescendants in Heartbeat, VFX-Pools bis 24, Barrierefreiheits-Schalter beachten, Charakter-Teile ohne Kollision, LightInfluence 0, jeder ProximityPrompt mit SecurityAudit.

## Text
- `0` `GetDescendants()` in `RenderStepped` oder `Heartbeat`.
- Alle VFX-Pools `MAX_* <= 24`.
- `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers` und `Players.PlayerRemoving`-Aufraeumen einhalten.
- Charakter-Anbauten: `Massless = true`, `CanCollide = false`, `CanQuery = false`, `Anchored = false` plus `WeldConstraint`.
- `LightInfluence = 0` auf jedem `SurfaceGui` und `BillboardGui`.
- Jeder neue `ProximityPrompt`: `SecurityAudit.isAlive(player)`, Rate-Limiter mit `PlayerRemoving`-Aufraeumen und `SecurityAudit.isWithinDistance(player, pos, 16, "<Tag>")`.

## Warum
Handy-Leistung, Missbrauchsschutz am Server (Stufe D, aus CLAUDE.md).

## Pruefbefehl
- Test 7 (0 `GetDescendants` in 30 Heartbeat/RenderStepped-Bloecken), Test 8 (34 `MAX_*`-Konstanten bis 24)
- Test 9 (17 SurfaceGuis) und Test 11 (12 ProximityPrompt-Handler) pruefen **nur** `WorldBuilderService.luau`
- Alle am 24.12.2026 bestanden (Stufe C)

## Fundstellen im Code
- SecurityAudit: `createLimiter` (Zeile 35), `isAlive` (81), `isWithinDistance` (94), `withTransferLock` (117) in `src/server/services/SecurityAudit.luau`
- Schalter im Code (Dateien mit Treffer, 24.12.2026): `LowVfxMode` 22, `DisableCameraShake` 9, `MuteAudio` 7, `HideDamageNumbers` 6
- `PlayerRemoving` kommt in 81 Dateien vor, `LightInfluence = 0` in 41
- `Massless = true` z. B. in `CombatVfxController.luau`, `EnemyFxController.luau`, `TitanDamageController.luau`

## Bekannte Verstoesse und Luecken
Luecke: BillboardGuis, SurfaceGuis und ProximityPrompts ausserhalb von WorldBuilderService sind durch keinen Test gedeckt. M-0766: Die Meldung `DropScrap` ohne SecurityAudit in `CarryService.luau` wurde widerlegt (Stufe C): Rate-Limiter 3 je 2 s, Aufraeumen und nur eigene Items vorhanden.

## Siehe auch
[[Gesetze_Uebersicht]], [[SecurityAudit]], [[CombatVfxController]], [[WorldBuilderService]], [[CarryService]], [[Gesetz_05_Register_Limit]], [[Fallstricke]]
