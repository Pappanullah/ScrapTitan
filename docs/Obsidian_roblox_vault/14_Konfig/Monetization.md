---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Monetization.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Monetization

TL;DR: Robux-Angebote: Gamepaesse, Entwicklerprodukte, Multiplikatoren, Promo-Codes.

## Datei
`src/shared/config/Monetization.luau`, 166 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: GAMEPASSES (4), DEV_PRODUCTS, PROMO_CODES

## Abschnitte (Zahl der erkannten Skalare)
- `devProducts`: 56
- `VIP`: 4
- `DoubleCarrySpeed`: 4
- `AutoMagnet`: 4
- `DoubleLuck`: 4
- `LAUNCH100`: 1
- `TIKTOK250`: 1

## Werte (Zahlen, Schalter, Farben; erste 38 von 38 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `VIP.id` | `0` | 25 | - |  |
| `VIP.priceRobux` | `299` | 27 | Cash? (aus Namen) |  |
| `DoubleCarrySpeed.id` | `0` | 31 | - |  |
| `DoubleCarrySpeed.priceRobux` | `199` | 33 | Cash? (aus Namen) |  |
| `AutoMagnet.id` | `0` | 37 | - |  |
| `AutoMagnet.priceRobux` | `149` | 39 | Cash? (aus Namen) |  |
| `DoubleLuck.id` | `0` | 43 | - |  |
| `DoubleLuck.priceRobux` | `499` | 45 | Cash? (aus Namen) |  |
| `devProducts.StarterPack.id` | `0` | 52 | - |  |
| `devProducts.StarterPack.priceRobux` | `79` | 54 | Cash? (aus Namen) |  |
| `devProducts.BoostCash30.id` | `0` | 58 | - |  |
| `devProducts.BoostCash30.priceRobux` | `49` | 60 | Cash? (aus Namen) |  |
| `devProducts.BoostCash120.id` | `0` | 64 | - |  |
| `devProducts.BoostCash120.priceRobux` | `129` | 66 | Cash? (aus Namen) |  |
| `devProducts.BoostCut30.id` | `0` | 70 | - |  |
| `devProducts.BoostCut30.priceRobux` | `39` | 72 | Cash? (aus Namen) |  |
| `devProducts.BoostCut120.id` | `0` | 76 | - |  |
| `devProducts.BoostCut120.priceRobux` | `99` | 78 | Cash? (aus Namen) |  |
| `devProducts.Growth1.id` | `0` | 82 | - |  |
| `devProducts.Growth1.priceRobux` | `99` | 84 | Cash? (aus Namen) |  |
| `devProducts.Growth2.id` | `0` | 88 | - |  |
| `devProducts.Growth2.priceRobux` | `249` | 90 | Cash? (aus Namen) |  |
| `devProducts.Growth3.id` | `0` | 94 | - |  |
| `devProducts.Growth3.priceRobux` | `499` | 96 | Cash? (aus Namen) |  |
| `devProducts.EmergencySaveLoot.id` | `0` | 100 | - |  |
| `devProducts.EmergencySaveLoot.priceRobux` | `49` | 102 | Cash? (aus Namen) |  |
| `devProducts.ServerWideEvent.id` | `0` | 106 | - |  |
| `devProducts.ServerWideEvent.priceRobux` | `199` | 108 | Cash? (aus Namen) |  |
| `devProducts.Gift_VIP.id` | `0` | 112 | - |  |
| `devProducts.Gift_VIP.priceRobux` | `299` | 114 | Cash? (aus Namen) |  |
| `devProducts.Gift_DoubleCarrySpeed.id` | `0` | 119 | - |  |
| `devProducts.Gift_DoubleCarrySpeed.priceRobux` | `199` | 121 | Cash? (aus Namen) |  |
| `devProducts.Gift_AutoMagnet.id` | `0` | 126 | - |  |
| `devProducts.Gift_AutoMagnet.priceRobux` | `149` | 128 | Cash? (aus Namen) |  |
| `devProducts.Gift_DoubleLuck.id` | `0` | 133 | - |  |
| `devProducts.Gift_DoubleLuck.priceRobux` | `499` | 135 | Cash? (aus Namen) |  |
| `LAUNCH100` | `100` | 150 | - |  |
| `TIKTOK250` | `250` | 151 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 36.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
