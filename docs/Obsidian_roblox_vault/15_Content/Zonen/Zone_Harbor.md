---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: Harbor
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_Harbor

TL;DR: Schrotthafen (Harbor), Zone Nr. 1: Geld-Faktor 1, braucht 0 Titanen, empfohlene Schneid-Stufe 1, Boss Boss_RustKraken.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(255,176,32) | - | 76 |
| `bossId` | Boss_RustKraken | - | 87 |
| `cashMult` | 1 | Cash (aus Namen) | 85 |
| `enemyIds` | RustMouse, ScrapCrab, GullDrone, BoltHopper | - | 89 |
| `markId` | HarborMark | - | 86 |
| `mood` | freundlich, bunt, Spielplatz-Gefuehl | - | 75 |
| `name` | Schrotthafen | - | 74 |
| `needTitans` | 0 | - | 78 |
| `order` | 1 | - | 73 |
| `recommendedCutterLevel` | 1 | - | 84 |
| `secret` | Versteckte Goldschraube hinter der Schmiede | - | 103 |
| `targetHoursToReach` | 0 | Studs (aus Namen) | 83 |
| `titans` | MK1_RostKrake | - | 88 |
| `weather` | Clear, Rain, Blackout | - | 90 |
| `wildlife` | GullDrone, ScrapCrab, RustMouse, Firefly, HarborCat, RepairBot, Pigeon, Dragonfly, TugBoat, WorkerBot | - | 91 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 72.

## Gegner und Boss
- Gegner (enemyIds): keine ; nicht in EnemyConfig: RustMouse, ScrapCrab, GullDrone, BoltHopper.
- Boss: [[Boss_RustKraken]].
- Titanen: [[Titan_MK1_RostKrake]].
- Dekor-Tiere (wildlife, 10): GullDrone, ScrapCrab, RustMouse, Firefly, HarborCat, RepairBot, Pigeon, Dragonfly, TugBoat, WorkerBot.

## Verbindungen
- nach [[Zone_GearDesert]] per boat
- nach [[Zone_AcidSwamp]] per walk

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `Harbor` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
