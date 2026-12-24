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

# Begleiter_Zahni

TL;DR: Zahni: Begleiter mit Stat Geld, +2 Prozent je Stufe, Preis 5000 Cash und 5 gear, ab 0 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(255,196,40) | - |  |
| `flies` | nein | - |  |
| `label` | Geld | - |  |
| `material` | gear | - |  |
| `materialAmount` | 5 | - |  |
| `name` | Zahni | - |  |
| `needTitans` | 0 | - |  |
| `perLevel` | 0.02 | - |  |
| `percent` | ja | - |  |
| `price` | 5000 | Cash (aus Namen) |  |
| `stat` | cash | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 57.

## Wirkung
Stat `cash` (Geld): +2 Prozent je Stufe, bis Stufe 10 = +20 Prozent (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 5000 Cash plus 5x Material `gear`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
