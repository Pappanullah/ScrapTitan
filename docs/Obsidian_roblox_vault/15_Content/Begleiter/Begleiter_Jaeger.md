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

# Begleiter_Jaeger

TL;DR: Schnuffel: Begleiter mit Stat Kopfgeld, +4 Prozent je Stufe, Preis 120000 Cash und 60 gear, ab 8 Titanen.

## Werte (aus PetConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in PetConfig |
|---|---|---|---|
| `color` | rgb(140,220,110) | - |  |
| `flies` | nein | - |  |
| `label` | Kopfgeld | - |  |
| `material` | gear | - |  |
| `materialAmount` | 60 | - |  |
| `name` | Schnuffel | - |  |
| `needTitans` | 8 | - |  |
| `perLevel` | 0.04 | - |  |
| `percent` | ja | - |  |
| `price` | 120000 | Cash (aus Namen) |  |
| `stat` | bounty | - |  |

Definition: `src/shared/config/PetConfig.luau` bei Zeile 115.

## Wirkung
Stat `bounty` (Kopfgeld): +4 Prozent je Stufe, bis Stufe 10 = +40 Prozent (einfach hochgerechnet, Stufenformel in [[PetService]] nicht geprueft). Kauf: 120000 Cash plus 60x Material `gear`.

## Siehe auch
[[Content_Uebersicht]], [[Begleiter_Uebersicht]], [[PetConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[PetService]], [[GoldScrews]]
