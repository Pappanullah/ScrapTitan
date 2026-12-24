---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: SkyArchipelago
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_SkyArchipelago

TL;DR: Himmelsschiff-Archipel (SkyArchipelago), Zone Nr. 6: Geld-Faktor 5.5, braucht 18 Titanen, empfohlene Schneid-Stufe 9, Boss Boss_StormAdmiral.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(150,210,255) | - | 252 |
| `bossId` | Boss_StormAdmiral | - | 265 |
| `cashMult` | 5.5 | Cash (aus Namen) | 263 |
| `center` | (-580, 0.75, 0) | - | 255 |
| `enemyIds` | KiteDrone, CloudSniper, BalloonBomber, WindWisp | - | 267 |
| `markId` | SkyMark | - | 264 |
| `mood` | Wolken, Bruecken, Ballons | - | 251 |
| `name` | Himmelsschiff-Archipel | - | 250 |
| `needTitans` | 18 | - | 254 |
| `order` | 6 | - | 249 |
| `recommendedCutterLevel` | 9 | - | 262 |
| `secret` | Versteckte Wolken-Insel, nur mit Gleiter | - | 281 |
| `targetHoursToReach` | 12 | Studs (aus Namen) | 261 |
| `titans` | MK4_AbyssalJuggernaut, MK5_SolarBehemoth | - | 266 |
| `weather` | Clear, Storm, Aurora | - | 268 |
| `wildlife` | KiteDrone, CloudWhale, BalloonFish, SkyGull, AirshipCruiser, Sprite, Butterfly, PaperPlane, Kite, Cloudling | - | 269 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 248.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_KiteDrone]] (Drachen-Drohne), [[Gegner_CloudSniper]] (Wolken-Schuetze), [[Gegner_BalloonBomber]] (Ballon-Bomber), [[Gegner_WindWisp]] (Wind-Geist).
- Boss: [[Boss_StormAdmiral]].
- Titanen: [[Titan_MK4_AbyssalJuggernaut]], [[Titan_MK5_SolarBehemoth]].
- Dekor-Tiere (wildlife, 10): KiteDrone, CloudWhale, BalloonFish, SkyGull, AirshipCruiser, Sprite, Butterfly, PaperPlane, Kite, Cloudling.

## Verbindungen
- nach [[Zone_IceFactory]] per airship
- nach [[Zone_AbyssWreck]] per catapult
- nach [[Zone_NeonRuins]] per zipline

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `SkyArchipelago` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
