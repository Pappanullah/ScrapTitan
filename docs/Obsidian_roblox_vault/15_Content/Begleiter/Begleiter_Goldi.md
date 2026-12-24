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

# Begleiter_Goldi

TL;DR: Goldi: Begleiter mit Stat Geld, +3 Prozent je Stufe, Preis 900000 Cash und 12 boss, ab 20 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(255,230,90) | - |  |
| `flies` | ja | - |  |
| `label` | Geld | - |  |
| `material` | boss | - |  |
| `materialAmount` | 12 | - |  |
| `name` | Goldi | - |  |
| `needTitans` | 20 | - |  |
| `perLevel` | 0.03 | - |  |
| `percent` | ja | - |  |
| `price` | 900000 | Cash (aus Namen) |  |
| `stat` | cash | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 143.

## Wirkung
Stat `cash` (Geld): +3 Prozent je Stufe, bis Stufe 10 = +30 Prozent (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 900000 Cash plus 12x Material `boss`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
