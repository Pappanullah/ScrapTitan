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

# Ausruestung_boots

TL;DR: Stiefel: Stat speed, 100 Prozent je Stufe bis Stufe 5, Material moor.

## Werte (aus GearConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in GearConfig |
|---|---|---|---|
| `material` | moor | - | 64 |
| `name` | Stiefel | - | 60 |
| `perLevel` | 1 | - | 62 |
| `stat` | speed | - | 61 |
| `text` | Lauftempo +%d | - | 63 |

Test 33: 6 Teile, Kosten steigen, der Server bucht Geld und Material ([[GearService]]).

## Siehe auch
[[Content_Uebersicht]], [[Ausruestung_Uebersicht]], [[GearConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[GearService]], [[GearController]]
