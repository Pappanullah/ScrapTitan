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

# Ereignis_Sandstorm

TL;DR: WUESTENSTURM: Geld x1, Schnitt-Schaden x1. Funde in der Wueste und 2-mal Kopfgeld!

## Werte (aus WorldEventConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldEventConfig |
|---|---|---|---|
| `accentColor` | rgb(240,190,90) | - |  |
| `bounty` | 2 | - |  |
| `cashMultiplier` | 1 | Cash (aus Namen) |  |
| `cutDamageMultiplier` | 1 | HP (aus Namen) |  |
| `displayName` | WUESTENSTURM | - |  |
| `subtitle` | Funde in der Wueste und 2-mal Kopfgeld! | - |  |

Definition: `src/shared/config/WorldEventConfig.luau` ab Zeile 265.

## Regen-Ereignis (rain)
| Feld | Wert | Einheit | Zeile in Datei |
|---|---|---|---|
| `color` | rgb(240,190,90) | - |  |
| `every` | 3 | - |  |
| `name` | Sand-Schatz | - |  |
| `value` | 70 | - |  |
| `weight` | 4 | - |  |
| `zone` | GearDesert | - |  |

## Takt
Erstes Ereignis nach 90 s, danach alle 210 bis 270 s, Dauer 60 s. Wichtig: der Schalter `WORLD_EVENTS` in [[Schalter_Atlas]] steuert, ob [[WorldEventService]] laeuft.

## Siehe auch
[[Content_Uebersicht]], [[Ereignisse_Uebersicht]], [[WorldEventConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[WorldEventService]], [[WeatherService]]
