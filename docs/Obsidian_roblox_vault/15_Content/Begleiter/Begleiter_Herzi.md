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

# Begleiter_Herzi

TL;DR: Herzi: Begleiter mit Stat Leben, +4 je Stufe, Preis 60000 Cash und 18 moor, ab 6 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(255,130,190) | - |  |
| `flies` | nein | - |  |
| `label` | Leben | - |  |
| `material` | moor | - |  |
| `materialAmount` | 18 | - |  |
| `name` | Herzi | - |  |
| `needTitans` | 6 | - |  |
| `perLevel` | 4 | - |  |
| `percent` | nein | - |  |
| `price` | 60000 | Cash (aus Namen) |  |
| `stat` | health | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 101.

## Wirkung
Stat `health` (Leben): +4 je Stufe, bis Stufe 10 = +40 (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 60000 Cash plus 18x Material `moor`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
