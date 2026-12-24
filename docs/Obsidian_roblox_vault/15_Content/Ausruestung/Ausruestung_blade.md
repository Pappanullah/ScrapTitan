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

# Ausruestung_blade

TL;DR: Klinge: Stat cut, 6 Prozent je Stufe bis Stufe 5, Material sand.

## Werte (aus GearConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in GearConfig |
|---|---|---|---|
| `material` | sand | - | 48 |
| `name` | Klinge | - | 44 |
| `perLevel` | 0.06 | - | 46 |
| `stat` | cut | - | 45 |
| `text` | Schnitt-Kraft +%d%% | - | 47 |

Test 33: 6 Teile, Kosten steigen, der Server bucht Geld und Material ([[GearService]]).

## Siehe auch
[[Content_Uebersicht]], [[Ausruestung_Uebersicht]], [[GearConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[GearService]], [[GearController]]
