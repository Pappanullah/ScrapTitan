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

# Begleiter_Schnippi

TL;DR: Schnippi: Begleiter mit Stat Schnitt, +2 Prozent je Stufe, Preis 40000 Cash und 12 moor, ab 5 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(255,90,100) | - |  |
| `flies` | ja | - |  |
| `label` | Schnitt | - |  |
| `material` | moor | - |  |
| `materialAmount` | 12 | - |  |
| `name` | Schnippi | - |  |
| `needTitans` | 5 | - |  |
| `perLevel` | 0.02 | - |  |
| `percent` | ja | - |  |
| `price` | 40000 | Cash (aus Namen) |  |
| `stat` | cut | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 87.

## Wirkung
Stat `cut` (Schnitt): +2 Prozent je Stufe, bis Stufe 10 = +20 Prozent (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 40000 Cash plus 12x Material `moor`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
