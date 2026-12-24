---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: ReactorCore
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_ReactorCore

TL;DR: Reaktor-Kern (ReactorCore), Zone Nr. 9: Geld-Faktor 14, braucht 40 Titanen, empfohlene Schneid-Stufe 14, Boss Boss_CoreSovereign.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(255,220,60) | - | 373 |
| `bossId` | Boss_CoreSovereign | - | 385 |
| `cashMult` | 14 | Cash (aus Namen) | 383 |
| `center` | (620, 0.75, 0) | - | 376 |
| `enemyIds` | CoreGuard, PlasmaWisp, MeltdownBrute, ShardSwarm, RodCharger, FusionHopper | - | 387 |
| `markId` | CoreMark | - | 384 |
| `mood` | gluehend, bedrohlich, gross | - | 372 |
| `name` | Reaktor-Kern | - | 371 |
| `needTitans` | 40 | - | 375 |
| `order` | 9 | - | 370 |
| `recommendedCutterLevel` | 14 | - | 382 |
| `secret` | Endboss-Vorraum mit Rueckblick-Film | - | 408 |
| `targetHoursToReach` | 40 | Studs (aus Namen) | 381 |
| `titans` | MK5_SolarBehemoth | - | 386 |
| `weather` | RadiationPulse, Clear, Overload | - | 395 |
| `wildlife` | PlasmaWisp, CoreMoth, ReactorBot, SparkEel, GlowDust, Maintenance, Drone, Echo, Shard, Aura | - | 396 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 369.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_CoreGuard]] (Kern-Waechter), [[Gegner_PlasmaWisp]] (Plasma-Geist), [[Gegner_MeltdownBrute]] (Schmelz-Brocken), [[Gegner_ShardSwarm]] (Splitter-Schwarm), [[Gegner_RodCharger]] (Brennstab-Ramme), [[Gegner_FusionHopper]] (Fusions-Huepfer).
- Boss: [[Boss_CoreSovereign]].
- Titanen: [[Titan_MK5_SolarBehemoth]].
- Dekor-Tiere (wildlife, 10): PlasmaWisp, CoreMoth, ReactorBot, SparkEel, GlowDust, Maintenance, Drone, Echo, Shard, Aura.

## Verbindungen
- nach [[Zone_AbyssWreck]] per tunnel
- nach [[Zone_NeonRuins]] per tunnel

## Wirtschaft (EconomyConfig)
Profil vorhanden: extractionRiskMult=2.4, recommendedCutterLevel=4, wreckCashMult=2.5

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
