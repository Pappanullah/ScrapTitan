---
type: content
status: aktuell
beweisstufe: C
bereich: ausruestung
zone: 
system: GearService
tags: [content/ausruestung]
aliases: []
quelle: src/shared/config/GearConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Ausruestung_helmet

TL;DR: Helm: Stat guard, 5 Prozent je Stufe bis Stufe 5, Material moor.

## Werte (aus GearConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in GearConfig |
|---|---|---|---|
| `material` | moor | - | 72 |
| `name` | Helm | - | 68 |
| `perLevel` | 0.05 | - | 70 |
| `stat` | guard | - | 69 |
| `text` | Schaden an dir -%d%% | - | 71 |

Test 33: 6 Teile, Kosten steigen, der Server bucht Geld und Material ([[GearService]]).

## Siehe auch
[[Content_Uebersicht]], [[Ausruestung_Uebersicht]], [[GearConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[GearService]], [[GearController]]
