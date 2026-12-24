---
type: content
status: aktuell
beweisstufe: C
bereich: ereignis
zone: 
system: WorldEventService
tags: [content/ereignis]
aliases: []
quelle: src/shared/config/WorldEventConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Ereignis_IceFall

TL;DR: EIS-GEWITTER: Geld x1, Schnitt-Schaden x1. Frost-Splitter in der Eisfabrik!

## Werte (aus WorldEventConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldEventConfig |
|---|---|---|---|
| `accentColor` | rgb(130,210,255) | - |  |
| `cashMultiplier` | 1 | Cash (aus Namen) |  |
| `cutDamageMultiplier` | 1 | HP (aus Namen) |  |
| `displayName` | EIS-GEWITTER | - |  |
| `subtitle` | Frost-Splitter in der Eisfabrik! | - |  |

Definition: `src/shared/config/WorldEventConfig.luau` ab Zeile 217.

## Regen-Ereignis (rain)
| Feld | Wert | Einheit | Zeile in Datei |
|---|---|---|---|
| `color` | rgb(130,210,255) | - |  |
| `every` | 3 | - |  |
| `name` | Frost-Splitter | - |  |
| `value` | 150 | - |  |
| `weight` | 4 | - |  |
| `zone` | IceFactory | - |  |

## Takt
Erstes Ereignis nach 90 s, danach alle 210 bis 270 s, Dauer 60 s. Wichtig: der Schalter `WORLD_EVENTS` in [[Schalter_Atlas]] steuert, ob [[WorldEventService]] laeuft.

## Siehe auch
[[Content_Uebersicht]], [[Ereignisse_Uebersicht]], [[WorldEventConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[WorldEventService]], [[WeatherService]]
