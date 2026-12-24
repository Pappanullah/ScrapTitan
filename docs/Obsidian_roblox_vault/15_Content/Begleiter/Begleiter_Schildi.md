---
type: content
status: aktuell
beweisstufe: C
bereich: begleiter
zone: 
system: PetService
tags: [content/begleiter]
aliases: []
quelle: src/shared/config/PetConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Begleiter_Schildi

TL;DR: Schildi: Begleiter mit Stat Schutz, +1 Prozent je Stufe, Preis 250000 Cash und 4 boss, ab 12 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(130,150,220) | - |  |
| `flies` | nein | - |  |
| `label` | Schutz | - |  |
| `material` | boss | - |  |
| `materialAmount` | 4 | - |  |
| `name` | Schildi | - |  |
| `needTitans` | 12 | - |  |
| `perLevel` | 0.01 | - |  |
| `percent` | ja | - |  |
| `price` | 250000 | Cash (aus Namen) |  |
| `stat` | guard | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 129.

## Wirkung
Stat `guard` (Schutz): +1 Prozent je Stufe, bis Stufe 10 = +10 Prozent (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 250000 Cash plus 4x Material `boss`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
