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

# Ereignis_OrbitalRain

TL;DR: ORBITAL-SCHROTTREGEN: Geld x1, Schnitt-Schaden x1. Kapseln schlagen ein - Ueberladen/Radioaktiv Drops!

## Werte (aus WorldEventConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldEventConfig |
|---|---|---|---|
| `accentColor` | rgb(255,130,50) | - |  |
| `cashMultiplier` | 1 | Cash (aus Namen) |  |
| `cutDamageMultiplier` | 1 | HP (aus Namen) |  |
| `displayName` | ORBITAL-SCHROTTREGEN | - |  |
| `subtitle` | Kapseln schlagen ein - Ueberladen/Radioaktiv Drops! | - |  |

Definition: `src/shared/config/WorldEventConfig.luau` ab Zeile 62.

## Takt
Erstes Ereignis nach 90 s, danach alle 210 bis 270 s, Dauer 60 s. Wichtig: der Schalter `WORLD_EVENTS` in [[Schalter_Atlas]] steuert, ob [[WorldEventService]] laeuft.

## Siehe auch
[[Content_Uebersicht]], [[Ereignisse_Uebersicht]], [[WorldEventConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[WorldEventService]], [[WeatherService]]
