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

# Begleiter_Packo

TL;DR: Packo: Begleiter mit Stat Kilo Tasche, +2 je Stufe, Preis 8000 Cash und 8 sand, ab 2 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(200,130,80) | - |  |
| `flies` | nein | - |  |
| `label` | Kilo Tasche | - |  |
| `material` | sand | - |  |
| `materialAmount` | 8 | - |  |
| `name` | Packo | - |  |
| `needTitans` | 2 | - |  |
| `perLevel` | 2 | - |  |
| `percent` | nein | - |  |
| `price` | 8000 | Cash (aus Namen) |  |
| `stat` | carry | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 59.

## Wirkung
Stat `carry` (Kilo Tasche): +2 je Stufe, bis Stufe 10 = +20 (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 8000 Cash plus 8x Material `sand`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
