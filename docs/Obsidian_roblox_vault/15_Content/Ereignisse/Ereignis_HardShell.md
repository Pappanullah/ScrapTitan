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

# Ereignis_HardShell

TL;DR: HARTE SCHALEN: Geld x2, Schnitt-Schaden x0.7. Schneiden ist schwerer, aber doppelt so viel wert!

## Werte (aus WorldEventConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldEventConfig |
|---|---|---|---|
| `accentColor` | rgb(190,190,200) | - |  |
| `cashMultiplier` | 2 | Cash (aus Namen) |  |
| `cutDamageMultiplier` | 0.7 | HP (aus Namen) |  |
| `displayName` | HARTE SCHALEN | - |  |
| `subtitle` | Schneiden ist schwerer, aber doppelt so viel wert! | - |  |

Definition: `src/shared/config/WorldEventConfig.luau` ab Zeile 118.

## Takt
Erstes Ereignis nach 90 s, danach alle 210 bis 270 s, Dauer 60 s. Wichtig: der Schalter `WORLD_EVENTS` in [[Schalter_Atlas]] steuert, ob [[WorldEventService]] laeuft.

## Siehe auch
[[Content_Uebersicht]], [[Ereignisse_Uebersicht]], [[WorldEventConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[WorldEventService]], [[WeatherService]]
