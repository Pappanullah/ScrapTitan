# Pakete fuer Claude Design (Stand 23.12.2026)

Jedes Paket ist ein Ordner mit `PROMPT.md` (ein Block, ganz kopieren), den Referenzbildern und `ANLEITUNG.md` (5 Schritte). Gebaut von `tools/referenzen/pakete_bauen.py` aus `ENTSCHEIDUNGEN_GEGNER.md`, `EnemyConfig.luau` und den Modellbogen unter `docs/ui-neubau/04_ergebnisse/roh/musterspiel`. Die Groessen (TARGET SIZE) bei Gegnern sind aus den heutigen Spielteilen gerechnet, bei Boss, Titan und Begleiter Richtwerte.

## Empfohlene Reihenfolge
1. **Pilot Lava-Schnecke noch einmal** (`04_LavaSchmiede/LavaSlug`): erster Lauf mit Master v2, prueft Vertexfarben und Namen.
2. Je ein Gegner pro Zone (`SandSkitter`, `SludgeCrawler`, `FrostDrone`, `EmberImp`, `KiteDrone`, `AnglerBot`, `GlitchBot`, `CoreGuard`) fuer die Messung der Zonenfarben.
3. Pilot Boss `09_Bosse/Boss_RustKraken`, Pilot Titan `10_Titanen/Titan01_Schrottling`, Pilot Begleiter `11_Begleiter/Zahni`.
4. Der Rest zonenweise.

| Ordner | Paket | Bilder |
|---|---|---|
| 01_Wueste | ClockMender | 4 |
| 01_Wueste | CogBeetle | 4 |
| 01_Wueste | DustDevilBot | 4 |
| 01_Wueste | SandSkitter | 4 |
| 01_Wueste | SpringJumper | 4 |
| 02_SaeureMoor | AcidSpitter | 4 |
| 02_SaeureMoor | BogLurker | 4 |
| 02_SaeureMoor | MudThief | 4 |
| 02_SaeureMoor | SludgeCrawler | 4 |
| 02_SaeureMoor | ToxicBloom | 4 |
| 03_Eisfabrik | FrostDrone | 4 |
| 03_Eisfabrik | IcicleTurret | 4 |
| 03_Eisfabrik | SkidBot | 4 |
| 03_Eisfabrik | SnowGolem | 4 |
| 04_LavaSchmiede | AnvilBrute | 4 |
| 04_LavaSchmiede | EmberImp | 4 |
| 04_LavaSchmiede | LavaSlug | 4 |
| 04_LavaSchmiede | SparkSwarm | 4 |
| 05_WolkenInseln | BalloonBomber | 4 |
| 05_WolkenInseln | CloudSniper | 4 |
| 05_WolkenInseln | KiteDrone | 4 |
| 05_WolkenInseln | WindWisp | 4 |
| 06_AbgrundWrack | AnglerBot | 4 |
| 06_AbgrundWrack | CrabTank | 4 |
| 06_AbgrundWrack | EelSnapper | 4 |
| 06_AbgrundWrack | InkSpitter | 4 |
| 06_AbgrundWrack | JellyDrifter | 4 |
| 06_AbgrundWrack | PearlThief | 4 |
| 07_NeonSpielplatz | CamoStalker | 4 |
| 07_NeonSpielplatz | DroneMedic | 4 |
| 07_NeonSpielplatz | GlitchBot | 4 |
| 07_NeonSpielplatz | LaserSentry | 4 |
| 07_NeonSpielplatz | MirrorDouble | 4 |
| 07_NeonSpielplatz | ScrapBandit | 4 |
| 08_Reaktorkern | CoreGuard | 4 |
| 08_Reaktorkern | FusionHopper | 4 |
| 08_Reaktorkern | MeltdownBrute | 4 |
| 08_Reaktorkern | PlasmaWisp | 4 |
| 08_Reaktorkern | RodCharger | 4 |
| 08_Reaktorkern | ShardSwarm | 4 |
| 09_Bosse | Boss_BogMother | 2 |
| 09_Bosse | Boss_ClockworkSphinx | 2 |
| 09_Bosse | Boss_CoreSovereign | 2 |
| 09_Bosse | Boss_FrostForeman | 2 |
| 09_Bosse | Boss_GoldColossus | 2 |
| 09_Bosse | Boss_GridWarden | 2 |
| 09_Bosse | Boss_LeviathanBell | 2 |
| 09_Bosse | Boss_MagmaSmith | 2 |
| 09_Bosse | Boss_RustKraken | 2 |
| 09_Bosse | Boss_SkyWhale | 2 |
| 09_Bosse | Boss_SlagHeart | 2 |
| 09_Bosse | Boss_StormAdmiral | 2 |
| 10_Titanen | Titan01_Schrottling | 3 |
| 10_Titanen | Titan02_Blechlaeufer | 3 |
| 10_Titanen | Titan03_RostBrocken | 3 |
| 10_Titanen | Titan04_ZahnradMuehle | 3 |
| 10_Titanen | Titan05_KesselBot | 3 |
| 10_Titanen | Titan06_KranKoloss | 3 |
| 10_Titanen | Titan07_BohrWuehler | 3 |
| 10_Titanen | Titan08_PanzerWalze | 3 |
| 10_Titanen | Titan09_MagnetMauler | 3 |
| 10_Titanen | Titan10_Springhuepfer | 3 |
| 10_Titanen | Titan11_RaketenRoller | 3 |
| 10_Titanen | Titan12_EisZermalmer | 3 |
| 10_Titanen | Titan13_LavaSchmelzer | 3 |
| 10_Titanen | Titan14_MoosGolem | 3 |
| 10_Titanen | Titan15_NeonNarr | 3 |
| 10_Titanen | Titan16_SandSkorpion | 3 |
| 10_Titanen | Titan17_WolkenKite | 3 |
| 10_Titanen | Titan18_AnkerRiese | 3 |
| 10_Titanen | Titan19_Uhrturm | 3 |
| 10_Titanen | Titan20_MegaKoloss | 3 |
| 11_Begleiter | Flitz | 2 |
| 11_Begleiter | Goldi | 2 |
| 11_Begleiter | Herzi | 2 |
| 11_Begleiter | Jaeger | 2 |
| 11_Begleiter | Packo | 2 |
| 11_Begleiter | Schildi | 2 |
| 11_Begleiter | Schnippi | 2 |
| 11_Begleiter | Zahni | 2 |
