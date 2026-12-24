---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: 
system: 
tags: [moc, content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_Uebersicht

TL;DR: 40 Gegner in 8 Zonen, 10 Verhaltenstypen. Nur 5 haben ein Blender-Modell, 35 werden aus Code-Teilen gebaut.

## Tabelle (sortiert nach Zone, dann HP)
| Gegner | Zone | Verhalten | HP | Schaden | Tempo | Warnzeit s | Cash | Beute-Wert | Modell |
|---|---|---|---|---|---|---|---|---|---|
| [[Gegner_SandSkitter]] (Sandflitzer) | [[Zone_GearDesert]] | chaser | 90 | 8 | 15 | 0.55 | 14 | 22 | ja |
| [[Gegner_ClockMender]] (Uhrwerk-Heiler) | [[Zone_GearDesert]] | mender | 110 | 0 | 8 | 1 | 40 | 52 | ja |
| [[Gegner_SpringJumper]] (Sprungfeder) | [[Zone_GearDesert]] | jumper | 140 | 12 | 9 | 0.8 | 26 | 38 | ja |
| [[Gegner_DustDevilBot]] (Staubwirbel) | [[Zone_GearDesert]] | charger | 180 | 14 | 10 | 0.95 | 34 | 48 | ja |
| [[Gegner_CogBeetle]] (Zahnrad-Kaefer) | [[Zone_GearDesert]] | tank | 420 | 15 | 7 | 0.9 | 55 | 60 | ja |
| [[Gegner_SludgeCrawler]] (Schlammkriecher) | [[Zone_AcidSwamp]] | swarm | 60 | 6 | 11 | 0.5 | 10 | 34 | nein |
| [[Gegner_MudThief]] (Schlamm-Dieb) | [[Zone_AcidSwamp]] | thief | 100 | 5 | 17 | 0.5 | 30 | 66 | nein |
| [[Gegner_AcidSpitter]] (Saeurespucker) | [[Zone_AcidSwamp]] | spitter | 130 | 14 | 8 | 1.1 | 36 | 62 | nein |
| [[Gegner_ToxicBloom]] (Giftbluete) | [[Zone_AcidSwamp]] | bloom | 200 | 12 | 0 | 1.3 | 44 | 70 | nein |
| [[Gegner_BogLurker]] (Moor-Lauerer) | [[Zone_AcidSwamp]] | lurker | 240 | 16 | 12 | 0.7 | 48 | 80 | nein |
| [[Gegner_FrostDrone]] (Frost-Drohne) | [[Zone_IceFactory]] | chaser | 220 | 10 | 16 | 0.55 | 32 | 60 | nein |
| [[Gegner_SkidBot]] (Rutsch-Bot) | [[Zone_IceFactory]] | charger | 300 | 14 | 13 | 0.85 | 50 | 90 | nein |
| [[Gegner_IcicleTurret]] (Eiszapfen-Turm) | [[Zone_IceFactory]] | spitter | 380 | 14 | 3 | 0.9 | 60 | 110 | nein |
| [[Gegner_SnowGolem]] (Schnee-Golem) | [[Zone_IceFactory]] | tank | 950 | 18 | 6 | 1 | 120 | 160 | nein |
| [[Gegner_SparkSwarm]] (Funken-Schwarm) | [[Zone_LavaForge]] | swarm | 170 | 7 | 17 | 0.5 | 30 | 60 | nein |
| [[Gegner_EmberImp]] (Glut-Kobold) | [[Zone_LavaForge]] | thief | 340 | 10 | 15 | 0.7 | 70 | 150 | nein |
| [[Gegner_LavaSlug]] (Lava-Schnecke) | [[Zone_LavaForge]] | bloom | 600 | 16 | 4 | 1.1 | 110 | 190 | nein |
| [[Gegner_AnvilBrute]] (Amboss-Brocken) | [[Zone_LavaForge]] | tank | 1600 | 20 | 6 | 1.1 | 220 | 260 | nein |
| [[Gegner_WindWisp]] (Wind-Geist) | [[Zone_SkyArchipelago]] | mender | 480 | 0 | 11 | 0.6 | 160 | 260 | nein |
| [[Gegner_KiteDrone]] (Drachen-Drohne) | [[Zone_SkyArchipelago]] | jumper | 520 | 15 | 12 | 0.8 | 130 | 220 | nein |
| [[Gegner_CloudSniper]] (Wolken-Schuetze) | [[Zone_SkyArchipelago]] | spitter | 640 | 18 | 6 | 1 | 170 | 300 | nein |
| [[Gegner_BalloonBomber]] (Ballon-Bomber) | [[Zone_SkyArchipelago]] | bloom | 780 | 18 | 8 | 1.2 | 190 | 320 | nein |
| [[Gegner_PearlThief]] (Perlen-Dieb) | [[Zone_AbyssWreck]] | thief | 650 | 10 | 16 | 0.7 | 300 | 480 | nein |
| [[Gegner_JellyDrifter]] (Qualle) | [[Zone_AbyssWreck]] | chaser | 700 | 16 | 11 | 0.7 | 210 | 340 | nein |
| [[Gegner_InkSpitter]] (Tinten-Spucker) | [[Zone_AbyssWreck]] | spitter | 800 | 17 | 5 | 0.95 | 260 | 430 | nein |
| [[Gegner_EelSnapper]] (Blitz-Aal) | [[Zone_AbyssWreck]] | charger | 850 | 18 | 15 | 0.8 | 250 | 400 | nein |
| [[Gegner_AnglerBot]] (Angler-Bot) | [[Zone_AbyssWreck]] | lurker | 900 | 18 | 12 | 0.8 | 260 | 420 | nein |
| [[Gegner_CrabTank]] (Panzer-Krabbe) | [[Zone_AbyssWreck]] | tank | 2600 | 20 | 6 | 1.1 | 380 | 520 | nein |
| [[Gegner_DroneMedic]] (Sani-Drohne) | [[Zone_NeonRuins]] | mender | 1000 | 0 | 11 | 0.6 | 420 | 700 | nein |
| [[Gegner_MirrorDouble]] (Spiegel-Roboter) | [[Zone_NeonRuins]] | chaser | 1100 | 18 | 14 | 0.6 | 390 | 640 | nein |
| [[Gegner_ScrapBandit]] (Neon-Bandit) | [[Zone_NeonRuins]] | thief | 1100 | 12 | 16 | 0.7 | 480 | 800 | nein |
| [[Gegner_GlitchBot]] (Glitch-Bot) | [[Zone_NeonRuins]] | jumper | 1200 | 18 | 13 | 0.8 | 360 | 600 | nein |
| [[Gegner_CamoStalker]] (Tarn-Schleicher) | [[Zone_NeonRuins]] | lurker | 1300 | 20 | 13 | 0.75 | 450 | 760 | nein |
| [[Gegner_LaserSentry]] (Laser-Posten) | [[Zone_NeonRuins]] | spitter | 1500 | 20 | 3 | 1 | 420 | 720 | nein |
| [[Gegner_ShardSwarm]] (Splitter-Schwarm) | [[Zone_ReactorCore]] | swarm | 600 | 9 | 18 | 0.5 | 200 | 350 | nein |
| [[Gegner_PlasmaWisp]] (Plasma-Geist) | [[Zone_ReactorCore]] | mender | 1800 | 0 | 12 | 0.6 | 600 | 950 | nein |
| [[Gegner_FusionHopper]] (Fusions-Huepfer) | [[Zone_ReactorCore]] | jumper | 1900 | 20 | 13 | 0.8 | 650 | 1000 | nein |
| [[Gegner_RodCharger]] (Brennstab-Ramme) | [[Zone_ReactorCore]] | charger | 2200 | 20 | 15 | 0.85 | 700 | 1100 | nein |
| [[Gegner_MeltdownBrute]] (Schmelz-Brocken) | [[Zone_ReactorCore]] | bloom | 2800 | 20 | 6 | 1.1 | 750 | 1200 | nein |
| [[Gegner_CoreGuard]] (Kern-Waechter) | [[Zone_ReactorCore]] | tank | 5200 | 20 | 7 | 1 | 900 | 1400 | nein |

## Nach Verhalten
- `bloom` (4): [[Gegner_ToxicBloom]] (Giftbluete), [[Gegner_LavaSlug]] (Lava-Schnecke), [[Gegner_BalloonBomber]] (Ballon-Bomber), [[Gegner_MeltdownBrute]] (Schmelz-Brocken)
- `charger` (4): [[Gegner_DustDevilBot]] (Staubwirbel), [[Gegner_SkidBot]] (Rutsch-Bot), [[Gegner_EelSnapper]] (Blitz-Aal), [[Gegner_RodCharger]] (Brennstab-Ramme)
- `chaser` (4): [[Gegner_SandSkitter]] (Sandflitzer), [[Gegner_FrostDrone]] (Frost-Drohne), [[Gegner_JellyDrifter]] (Qualle), [[Gegner_MirrorDouble]] (Spiegel-Roboter)
- `jumper` (4): [[Gegner_SpringJumper]] (Sprungfeder), [[Gegner_KiteDrone]] (Drachen-Drohne), [[Gegner_GlitchBot]] (Glitch-Bot), [[Gegner_FusionHopper]] (Fusions-Huepfer)
- `lurker` (3): [[Gegner_BogLurker]] (Moor-Lauerer), [[Gegner_AnglerBot]] (Angler-Bot), [[Gegner_CamoStalker]] (Tarn-Schleicher)
- `mender` (4): [[Gegner_ClockMender]] (Uhrwerk-Heiler), [[Gegner_WindWisp]] (Wind-Geist), [[Gegner_DroneMedic]] (Sani-Drohne), [[Gegner_PlasmaWisp]] (Plasma-Geist)
- `spitter` (5): [[Gegner_AcidSpitter]] (Saeurespucker), [[Gegner_IcicleTurret]] (Eiszapfen-Turm), [[Gegner_CloudSniper]] (Wolken-Schuetze), [[Gegner_InkSpitter]] (Tinten-Spucker), [[Gegner_LaserSentry]] (Laser-Posten)
- `swarm` (3): [[Gegner_SludgeCrawler]] (Schlammkriecher), [[Gegner_SparkSwarm]] (Funken-Schwarm), [[Gegner_ShardSwarm]] (Splitter-Schwarm)
- `tank` (5): [[Gegner_CogBeetle]] (Zahnrad-Kaefer), [[Gegner_SnowGolem]] (Schnee-Golem), [[Gegner_AnvilBrute]] (Amboss-Brocken), [[Gegner_CrabTank]] (Panzer-Krabbe), [[Gegner_CoreGuard]] (Kern-Waechter)
- `thief` (4): [[Gegner_MudThief]] (Schlamm-Dieb), [[Gegner_EmberImp]] (Glut-Kobold), [[Gegner_PearlThief]] (Perlen-Dieb), [[Gegner_ScrapBandit]] (Neon-Bandit)

## Grenzen
- HP, Schaden, Tempo, Warnzeit stammen aus dem geladenen Modul (Stufe C). Wie sich der Kampf anfuehlt (Stufe B), ist nicht gemessen.
- Test 31 prueft: Schaden nicht ueber 20, Warnzeit, Beute, Schwaeche und Verhalten je Gegner.

## Siehe auch
[[Content_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[EnemyService]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
