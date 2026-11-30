# SCRAP TITAN — Blender Asset Import Map

Alle exportierten `.fbx`-Dateien liegen unter `assets/blender/exports/`.  
Sobald ein Modell in Roblox Studio unter **`ReplicatedStorage.Assets`** mit dem exakten Namen aus dieser Tabelle liegt, ersetzt [`AssetRegistry.luau`](../src/shared/config/AssetRegistry.luau) automatisch die prozedurale Geometrie. Fehlt ein Asset, greift das Spiel nahtlos auf das prozedurale Modell zurück.

## 1:1 Mapping-Tabelle (31 `.fbx`-Dateien)

| `.fbx`-Datei (`assets/blender/exports/`) | Name unter `ReplicatedStorage.Assets` | Verwendet von | Prozeduraler Fallback |
| :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | `TitanSpawnerService` | Grauer Block-Kopf (`Head`) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | `TitanSpawnerService` | Block-Kopf + Flügelstreben |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | `TitanSpawnerService` | Block-Kopf + Abyssal-Spire |
| `TitanHeadChest.fbx` | `TitanHeadChest` | `TitanSpawnerService` | Fallback-Kopf falls Klassenspezifischer fehlt |
| `CoreStandard.fbx` | `CoreStandard` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK1` / `MK2`) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK3`) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | `ToolVisualService` | Prozeduraler Tier-1 Rost-Brenner |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | `ToolVisualService` | Prozeduraler Tier-2/Tier-4 Cutter |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | `ToolVisualService` | Prozedurale Tier-3 Laser-Lanze |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | `ToolVisualService` | Prozeduraler Tier-5 Abyssal-Reaper |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | `DockDefenseService` | Prozedurale Turret-Basis + Laserlauf |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | `DockDefenseService` | Laser-Strahl ohne Pylon-Gehäuse |
| `DockCraneBoom.fbx` | `DockCraneBoom` | `DockService` | Prozeduraler gelb-oranger Kran-Ausleger |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | `DockService` (optional) | `24×1.4×24` DiamondPlate-Plattform |
| `DockControlConsole.fbx` | `DockControlConsole` | `DockService` (optional) | Prozedurale Status-Tafel |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | `WorldBuilderService` | Prozedurale Hub-Stände (`ToolSmith`, `Gadgets`) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | `NpcHubService` (optional) | Prozeduraler R6/Block-Händler-Bot |
| `SmokestackTower.fbx` | `SmokestackTower` | `WorldBuilderService` | Prozeduraler äußerer Förderturm |
| `IndustrialFan.fbx` | `IndustrialFan` | `WorldBuilderService` (optional) | Prozedurales Lüfterrad |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | `WorldBuilderService` (optional) | Prozedurale Rohrsegmente |
| `ZiplinePylon.fbx` | `ZiplinePylon` | `WorldBuilderService` (optional) | Prozeduraler Zipline-Mast |
| `ScrapPlate.fbx` | `ScrapPlate` | `TitanSpawnerService` (optional) | Metall-Platten-Drop |
| `ScrapCoil.fbx` | `ScrapCoil` | `TitanSpawnerService` (optional) | Spulen-Drop |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | `TitanSpawnerService` (optional) | Treibstofftank-Drop |
| `ScrapCrawler.fbx` | `ScrapCrawler` | `CrawlerAiService` (optional) | Prozeduraler Wrack-Crawler |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | `TitanSpawnerService` | Prozeduraler Torso-Rückenrahmen (`BackSpine`) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | `TitanSpawnerService` | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | `TitanSpawnerService` | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | `TitanSpawnerService` | Prozedurale zerstörbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | `WorldBuilderService` | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-Röhre & Plasmakern (`Booth_FusionReactor`) |
| `HubForgeStation.fbx` | `HubForgeStation` | `WorldBuilderService` | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) |

## Studio-Import-Checkliste (Roblox 3D Importer)
1. **Ordner anlegen:** In `ReplicatedStorage` einen `Folder` namens **`Assets`** erstellen.
2. **Importieren:** `Avatar` / `3D Importer` nutzen, `Scale Unit = Studs` (oder `Meters` mit passender Größe, z. B. Cutter ca. `1.8` Studs lang, Titan-Kopf ca. `5.5` Studs breit).
3. **Ausrichtung:** Werkzeuge (`Cutter_*`, `PlasmaCutterTool`) entlang `-Z` nach vorne ausrichten; `Turret_StunLaser` & `BlackMarketBooth` entlang `-Z` nach vorne.
4. **Kollision & Anker:** Standardmäßig auf `Anchored = true`, `CanCollide = false` lassen (`AssetRegistry` setzt beim Spawnen `Anchored`/`CanCollide`/`Massless` automatisch passend zum Einsatzzweck).
5. **Exakt umbenennen:** Das importierte `Model` oder `MeshPart` exakt nach Spalte 2 benennen (keine `.fbx`-Endung).
