# Modellliste (Stand 22.12.2026)

Quellen: BossConfig, EnemyConfig, PetConfig, TitanConfig, Referenzbilder in `docs/ui-neubau/04_ergebnisse/roh/musterspiel` und Blender-Exporte `assets/blender/exports/BB_*.fbx`. Die Dreiecke heute sind NICHT einzeln gemessen (offen), nur die Szene als Ganzes (311 Meshes, 253.680 Dreiecke; ein Teil allein 193.764). Zielzahlen: Titan-Haupt bis 8.000, Boss bis 5.000, Gegner bis 2.500, Begleiter bis 3.000.

Status: `BB` = es gibt schon ein Blender-Modell (BB_*.fbx) aus der Bilderbuch-Runde; `neu` = noch kein eigenes Modell; Erzeugung = KI-3D-Erzeugung (Credits) oder Blender-Eigenbau.

## A. Titan-Typen aus den Referenzen (REF_BOSS_072 bis 091)
| Nr | Name | Referenz | BB | Ziel | Rigg | Erzeugung | Prio |
|---|---|---|---|---|---|---|---|
| T01 | Schrottling | REF_BOSS_072_Titan01_Schrottling | neu | 8000 | Biped/Quadruped | KI (Credits) | 1 |
| T02 | Blechlaeufer | REF_BOSS_073_Titan02_Blechlaeufer | neu | 8000 | Biped/Quadruped | KI (Credits) | 1 |
| T03 | RostBrocken | REF_BOSS_074_Titan03_RostBrocken | neu | 8000 | Biped/Quadruped | KI (Credits) | 1 |
| T04 | ZahnradMuehle | REF_BOSS_075_Titan04_ZahnradMuehle | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T05 | KesselBot | REF_BOSS_076_Titan05_KesselBot | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T06 | KranKoloss | REF_BOSS_077_Titan06_KranKoloss | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T07 | BohrWuehler | REF_BOSS_078_Titan07_BohrWuehler | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T08 | PanzerWalze | REF_BOSS_079_Titan08_PanzerWalze | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T09 | MagnetMauler | REF_BOSS_080_Titan09_MagnetMauler | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T10 | Springhuepfer | REF_BOSS_081_Titan10_Springhuepfer | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T11 | RaketenRoller | REF_BOSS_082_Titan11_RaketenRoller | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T12 | EisZermalmer | REF_BOSS_083_Titan12_EisZermalmer | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T13 | LavaSchmelzer | REF_BOSS_084_Titan13_LavaSchmelzer | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T14 | MoosGolem | REF_BOSS_085_Titan14_MoosGolem | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T15 | NeonNarr | REF_BOSS_086_Titan15_NeonNarr | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T16 | SandSkorpion | REF_BOSS_087_Titan16_SandSkorpion | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T17 | WolkenKite | REF_BOSS_088_Titan17_WolkenKite | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T18 | AnkerRiese | REF_BOSS_089_Titan18_AnkerRiese | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T19 | Uhrturm | REF_BOSS_090_Titan19_Uhrturm | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T20 | MegaKoloss | REF_BOSS_091_Titan20_MegaKoloss | neu | 8000 | Biped/Quadruped | KI (Credits) | 3 |
| T21 | Schwachstellen-Kerne | REF_BOSS_092 | - | Teile | - | Blender-Eigenbau | 1 |
| T22 | Teile-Zerlegung | REF_BOSS_093 | - | Teile | - | Blender-Eigenbau | 2 |
| T23 | Schadensstufen 100/75/50/25/0 | REF_BOSS_094 | - | Materialien/Teile | - | Blender-Eigenbau | 1 |

## B. Titan-Klassen im Spiel (TitanConfig)
| Nr | Klasse | BB | Ziel | Prio |
|---|---|---|---|---|
| K1 | MK1_RostKrake | neu | 8000 | 1 |
| K2 | MK2_UhrwerkEngel | neu | 8000 | 3 |
| K3 | MK3_AbyssalColossus | neu | 8000 | 3 |
| K4 | MK4_AbyssalJuggernaut | neu | 8000 | 3 |
| K5 | MK5_SolarBehemoth | neu | 8000 | 3 |

## C. Bosse (BossConfig, je 3 Phasen)
| Nr | Boss | BB | Ziel | Animationen | Prio |
|---|---|---|---|---|---|
| B01 | Boss_RustKraken | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 1 |
| B02 | Boss_ClockworkSphinx | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B03 | Boss_BogMother | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B04 | Boss_FrostForeman | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B05 | Boss_MagmaSmith | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B06 | Boss_StormAdmiral | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B07 | Boss_LeviathanBell | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B08 | Boss_GridWarden | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B09 | Boss_CoreSovereign | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B10 | Boss_SkyWhale | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B11 | Boss_GoldColossus | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |
| B12 | Boss_SlagHeart | BB | 5000 | Idle, 3 Angriffe, Phasenwechsel, Tod, Bruellen | 3 |

## D. Gegner (EnemyConfig)
Entscheidungen je Gegner (Referenz, Aenderung, Zielaussehen, Ansatzpose): `ENTSCHEIDUNGEN_GEGNER.md`. Modellboegen 271 bis 278 liegen vor (Etappe B, 23.12.2026).

| Nr | Gegner | BB | Ziel | Angriffe | Prio |
|---|---|---|---|---|---|
| G01 | SandSkitter | BB | 2500 | 3 mit Auftakt | 3 |
| G02 | CogBeetle | BB | 2500 | 3 mit Auftakt | 3 |
| G03 | SpringJumper | BB | 2500 | 3 mit Auftakt | 1 |
| G04 | DustDevilBot | BB | 2500 | 3 mit Auftakt | 3 |
| G05 | ClockMender | BB | 2500 | 3 mit Auftakt | 3 |
| G06 | SludgeCrawler | neu | 2500 | 3 mit Auftakt | 3 |
| G07 | AcidSpitter | neu | 2500 | 3 mit Auftakt | 3 |
| G08 | BogLurker | neu | 2500 | 3 mit Auftakt | 3 |
| G09 | ToxicBloom | neu | 2500 | 3 mit Auftakt | 3 |
| G10 | MudThief | neu | 2500 | 3 mit Auftakt | 3 |
| G11 | FrostDrone | neu | 2500 | 3 mit Auftakt | 3 |
| G12 | IcicleTurret | neu | 2500 | 3 mit Auftakt | 3 |
| G13 | SkidBot | neu | 2500 | 3 mit Auftakt | 3 |
| G14 | SnowGolem | neu | 2500 | 3 mit Auftakt | 3 |
| G15 | EmberImp | neu | 2500 | 3 mit Auftakt | 3 |
| G16 | LavaSlug | neu | 2500 | 3 mit Auftakt | 3 |
| G17 | AnvilBrute | neu | 2500 | 3 mit Auftakt | 3 |
| G18 | SparkSwarm | neu | 2500 | 3 mit Auftakt | 3 |
| G19 | KiteDrone | neu | 2500 | 3 mit Auftakt | 3 |
| G20 | CloudSniper | neu | 2500 | 3 mit Auftakt | 3 |
| G21 | BalloonBomber | neu | 2500 | 3 mit Auftakt | 3 |
| G22 | WindWisp | neu | 2500 | 3 mit Auftakt | 3 |
| G23 | AnglerBot | neu | 2500 | 3 mit Auftakt | 3 |
| G24 | JellyDrifter | neu | 2500 | 3 mit Auftakt | 3 |
| G25 | CrabTank | neu | 2500 | 3 mit Auftakt | 3 |
| G26 | EelSnapper | neu | 2500 | 3 mit Auftakt | 3 |
| G27 | InkSpitter | neu | 2500 | 3 mit Auftakt | 3 |
| G28 | PearlThief | neu | 2500 | 3 mit Auftakt | 3 |
| G29 | GlitchBot | neu | 2500 | 3 mit Auftakt | 3 |
| G30 | LaserSentry | neu | 2500 | 3 mit Auftakt | 3 |
| G31 | MirrorDouble | neu | 2500 | 3 mit Auftakt | 3 |
| G32 | CamoStalker | neu | 2500 | 3 mit Auftakt | 3 |
| G33 | DroneMedic | neu | 2500 | 3 mit Auftakt | 3 |
| G34 | ScrapBandit | neu | 2500 | 3 mit Auftakt | 3 |
| G35 | CoreGuard | neu | 2500 | 3 mit Auftakt | 3 |
| G36 | PlasmaWisp | neu | 2500 | 3 mit Auftakt | 3 |
| G37 | MeltdownBrute | neu | 2500 | 3 mit Auftakt | 3 |
| G38 | ShardSwarm | neu | 2500 | 3 mit Auftakt | 3 |
| G39 | RodCharger | neu | 2500 | 3 mit Auftakt | 3 |
| G40 | FusionHopper | neu | 2500 | 3 mit Auftakt | 3 |
| G41 | Blechflitzer (Hilfs-/Fang-Gegner) | neu | 2500 | Fliehen | 1 |

## E. Begleiter (PetConfig) und Figuren
| Nr | Name | BB | Ziel | Prio |
|---|---|---|---|---|
| P01 | Zahni | BB | 3000 | 1 |
| P02 | Packo | neu | 3000 | 3 |
| P03 | Flitz | neu | 3000 | 3 |
| P04 | Schnippi | neu | 3000 | 3 |
| P05 | Herzi | neu | 3000 | 3 |
| P06 | Jaeger | neu | 3000 | 3 |
| P07 | Schildi | neu | 3000 | 3 |
| P08 | Goldi | neu | 3000 | 3 |
| F01 | Spielerfigur (REF_CHAR_014 bis 016) | neu | 5000 | 1 |

## F. Ausruestung, Wahrzeichen, Gebaeude
- Ausruestung: 7 Gegenstaende x 10 Stufen (Etappe 5): Rucksack, Cutter und weitere. BB vorhanden: AUSR_rucksack, WERK_cutter1.
- Wahrzeichen je Insel (10 Inseln), Gebaeude (BB: GEB_verkaufsstand), Landschaft (BB: LAND_wueste), Beute (BB: BEUTE_start): Kenney-Pakete zuerst, Eigenbau nur wo sie nicht reichen.

## Credit-Plan (100 Credits, Annahme: ein 3D-Modell kostet je nach Erzeuger 10 bis 30 Credits, ein Rigg zusaetzlich)
Wird erst nach dem Probelauf mit echten Preisen festgelegt. Vorschlag: Probelauf Titan-Krake, dann Start-Boss und Blechflitzer; Rest in Blender aus vorhandenen BB-Teilen nach dem Verkleinern.

Zaehlung: 20 Titan-Referenzen, 5 Klassen, 12 Bosse, 41 Gegner, 8 Begleiter, 1 Figur.

## Credit-Konto (Meshy, Gratis-Tarif)
| Schritt | Credits | Rest |
|---|---|---|
| Anfang | 0 | 100 |
| Bild Titan-Krake (nano-banana-3) | 4 | 96 |
| 3D Titan-Krake (smart topology, meshy-n1, 8000 Dreiecke) | 20 | 76 |
| Download FBX und GLB | abgelehnt: "Please upgrade plan to download models" | 76 |

**Befund:** Der Gratis-Tarif zeigt Modelle nur als Vorschaubild. Dateien (FBX/GLB) gibt es nur mit bezahltem Tarif oder Extra-Downloads (Konto: 10 Downloads im Zeitraum, 0 extra, trotzdem abgelehnt). Ich habe das nicht umgangen. Bis das geklaert ist, gebe ich keine weiteren Credits aus.
