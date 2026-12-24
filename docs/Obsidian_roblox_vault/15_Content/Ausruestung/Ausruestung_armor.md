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

# Ausruestung_armor

TL;DR: Ruestung: Stat health, 1500 Prozent je Stufe bis Stufe 5, Material boss.

## Werte (aus GearConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in GearConfig |
|---|---|---|---|
| `material` | boss | - | 80 |
| `name` | Ruestung | - | 76 |
| `perLevel` | 15 | - | 78 |
| `stat` | health | - | 77 |
| `text` | Leben +%d | - | 79 |

Test 33: 6 Teile, Kosten steigen, der Server bucht Geld und Material ([[GearService]]).

## Siehe auch
[[Content_Uebersicht]], [[Ausruestung_Uebersicht]], [[GearConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[GearService]], [[GearController]]
