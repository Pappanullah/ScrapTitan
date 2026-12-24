---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: LavaForge
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_LavaForge

TL;DR: Lava-Schmiede (LavaForge), Zone Nr. 5: Geld-Faktor 4.2, braucht 14 Titanen, empfohlene Schneid-Stufe 8, Boss Boss_MagmaSmith.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(255,90,40) | - | 217 |
| `bossId` | Boss_MagmaSmith | - | 229 |
| `cashMult` | 4.2 | Cash (aus Namen) | 227 |
| `center` | (-450, 0.75, -260) | - | 220 |
| `enemyIds` | EmberImp, LavaSlug, AnvilBrute, SparkSwarm | - | 231 |
| `markId` | ForgeMark | - | 228 |
| `mood` | rot, Rauch, Funken | - | 216 |
| `name` | Lava-Schmiede | - | 215 |
| `needTitans` | 14 | - | 219 |
| `order` | 5 | - | 214 |
| `recommendedCutterLevel` | 8 | - | 226 |
| `secret` | Schmiede-Meister Amboss: Handwerk-Rezepte | - | 245 |
| `targetHoursToReach` | 8 | Studs (aus Namen) | 225 |
| `titans` | MK4_AbyssalJuggernaut | - | 230 |
| `weather` | Ashfall, HeatWave, Clear | - | 232 |
| `wildlife` | EmberImp, LavaSlug, FireFly, MagmaCrab, SmokeWisp, ForgeBot, CoalBeetle, SalamanderBot, SparkBird, Gargoyle | - | 233 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 213.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_EmberImp]] (Glut-Kobold), [[Gegner_LavaSlug]] (Lava-Schnecke), [[Gegner_AnvilBrute]] (Amboss-Brocken), [[Gegner_SparkSwarm]] (Funken-Schwarm).
- Boss: [[Boss_MagmaSmith]].
- Titanen: [[Titan_MK4_AbyssalJuggernaut]].
- Dekor-Tiere (wildlife, 10): EmberImp, LavaSlug, FireFly, MagmaCrab, SmokeWisp, ForgeBot, CoalBeetle, SalamanderBot, SparkBird, Gargoyle.

## Verbindungen
- nach [[Zone_GearDesert]] per tunnel
- nach [[Zone_NeonRuins]] per train

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `LavaForge` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
