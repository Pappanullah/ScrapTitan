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

# Ereignis_SharpBlades

TL;DR: SCHARFE KLINGEN: Geld x1, Schnitt-Schaden x1.5. Du schneidest schneller!

## Werte (aus WorldEventConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldEventConfig |
|---|---|---|---|
| `accentColor` | rgb(120,220,255) | - |  |
| `cashMultiplier` | 1 | Cash (aus Namen) |  |
| `cutDamageMultiplier` | 1.5 | HP (aus Namen) |  |
| `displayName` | SCHARFE KLINGEN | - |  |
| `subtitle` | Du schneidest schneller! | - |  |

Definition: `src/shared/config/WorldEventConfig.luau` ab Zeile 102.

## Takt
Erstes Ereignis nach 90 s, danach alle 210 bis 270 s, Dauer 60 s. Wichtig: der Schalter `WORLD_EVENTS` in [[Schalter_Atlas]] steuert, ob [[WorldEventService]] laeuft.

## Siehe auch
[[Content_Uebersicht]], [[Ereignisse_Uebersicht]], [[WorldEventConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[WorldEventService]], [[WeatherService]]
