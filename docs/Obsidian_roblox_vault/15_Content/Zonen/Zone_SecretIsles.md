---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: SecretIsles
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_SecretIsles

TL;DR: Geheiminseln (SecretIsles), Zone Nr. 10: Geld-Faktor 3.5, braucht 99 Titanen, empfohlene Schneid-Stufe 7, Boss Boss_GoldWhale.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(190,120,255) | - | 415 |
| `bossId` | Boss_GoldWhale | - | 425 |
| `cashMult` | 3.5 | Cash (aus Namen) | 423 |
| `enemyIds` | TreasureMimic, RiddleStatue, PirateDrone, GhostCrew | - | 427 |
| `markId` | SecretMark | - | 424 |
| `mood` | ueberraschend, jedes Mal anders | - | 414 |
| `name` | Geheiminseln | - | 413 |
| `needTitans` | 99 | - | 417 |
| `order` | 10 | - | 412 |
| `recommendedCutterLevel` | 7 | - | 422 |
| `secret` | Taegliche Zufalls-Insel mit seltener Beute | - | 441 |
| `targetHoursToReach` | 6 | Studs (aus Namen) | 421 |
| `titans` | MK3_AbyssalColossus | - | 426 |
| `weather` | Clear, Fog, Aurora | - | 428 |
| `wildlife` | TreasureMimic, Parrot, Crab, Turtle, Gull, Firefly, Fish, Dolphin, Ghost, Seahorse | - | 429 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 411.

## Gegner und Boss
- Gegner (enemyIds): keine ; nicht in EnemyConfig: TreasureMimic, RiddleStatue, PirateDrone, GhostCrew.
- Boss: `Boss_GoldWhale`.
- Titanen: [[Titan_MK3_AbyssalColossus]].
- Dekor-Tiere (wildlife, 10): TreasureMimic, Parrot, Crab, Turtle, Gull, Firefly, Fish, Dolphin, Ghost, Seahorse.

## Verbindungen
- nach [[Zone_Harbor]] per boat

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `SecretIsles` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
