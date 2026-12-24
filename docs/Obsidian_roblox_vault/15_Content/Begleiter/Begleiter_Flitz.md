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

# Begleiter_Flitz

TL;DR: Flitz: Begleiter mit Stat Lauf-Tempo, +0.3 je Stufe, Preis 15000 Cash und 12 sand, ab 3 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(80,210,255) | - |  |
| `flies` | ja | - |  |
| `label` | Lauf-Tempo | - |  |
| `material` | sand | - |  |
| `materialAmount` | 12 | - |  |
| `name` | Flitz | - |  |
| `needTitans` | 3 | - |  |
| `perLevel` | 0.3 | - |  |
| `percent` | nein | - |  |
| `price` | 15000 | Cash (aus Namen) |  |
| `stat` | speed | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 73.

## Wirkung
Stat `speed` (Lauf-Tempo): +0.3 je Stufe, bis Stufe 10 = +3 (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 15000 Cash plus 12x Material `sand`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
