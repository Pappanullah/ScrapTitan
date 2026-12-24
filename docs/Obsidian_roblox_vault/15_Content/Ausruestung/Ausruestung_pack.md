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

# Ausruestung_pack

TL;DR: Rucksack-Gurt: Stat carry, 600 Prozent je Stufe bis Stufe 5, Material sand.

## Werte (aus GearConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in GearConfig |
|---|---|---|---|
| `material` | sand | - | 56 |
| `name` | Rucksack-Gurt | - | 52 |
| `perLevel` | 6 | - | 54 |
| `stat` | carry | - | 53 |
| `text` | Traglast +%d kg | - | 55 |

Test 33: 6 Teile, Kosten steigen, der Server bucht Geld und Material ([[GearService]]).

## Siehe auch
[[Content_Uebersicht]], [[Ausruestung_Uebersicht]], [[GearConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[GearService]], [[GearController]]
