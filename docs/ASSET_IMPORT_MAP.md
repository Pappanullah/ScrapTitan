# SCRAP TITAN — Blender Asset Import Map

Alle exportierten `.fbx`-Dateien liegen unter `assets/blender/exports/`.  
Sobald ein Modell in Roblox Studio unter **`ReplicatedStorage.Assets`** mit dem exakten Namen aus dieser Tabelle liegt, ersetzt [`AssetRegistry.luau`](../src/shared/config/AssetRegistry.luau) automatisch die prozedurale Geometrie. Fehlt ein Asset, greift das Spiel nahtlos auf das prozedurale Modell zurück.

**Studio-Import-Fortschritt:** `✅ Importiert (25/40)` · `⏳ Batch-Import ausstehend (15/40)`

## 1:1 Mapping-Tabelle (40 `.fbx`-Dateien)

| `.fbx`-Datei (`assets/blender/exports/`) | Name unter `ReplicatedStorage.Assets` | Verwendet von | Prozeduraler Fallback | Studio-Import-Status |
| :--- | :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | `TitanSpawnerService` | Grauer Block-Kopf (`Head`) | ✅ Importiert (25/40) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | `TitanSpawnerService` | Block-Kopf + Flügelstreben | ✅ Importiert (25/40) |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | `TitanSpawnerService` | Block-Kopf + Abyssal-Spire | ✅ Importiert (25/40) |
| `TitanHeadChest.fbx` | `TitanHeadChest` | `TitanSpawnerService` | Fallback-Kopf falls Klassenspezifischer fehlt | ✅ Importiert (25/40) |
| `CoreStandard.fbx` | `CoreStandard` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK1` / `MK2`) | ✅ Importiert (25/40) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK3`) | ✅ Importiert (25/40) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | `ToolVisualService` | Prozeduraler Tier-1 Rost-Brenner | ✅ Importiert (25/40) |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | `ToolVisualService` | Prozeduraler Tier-2/Tier-4 Cutter | ✅ Importiert (25/40) |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | `ToolVisualService` | Prozedurale Tier-3 Laser-Lanze | ✅ Importiert (25/40) |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | `ToolVisualService` | Prozeduraler Tier-5 Abyssal-Reaper | ✅ Importiert (25/40) |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | `DockDefenseService` | Prozedurale Turret-Basis + Laserlauf | ✅ Importiert (25/40) |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | `DockDefenseService` | Laser-Strahl ohne Pylon-Gehäuse | ✅ Importiert (25/40) |
| `DockCraneBoom.fbx` | `DockCraneBoom` | `DockService` | Prozeduraler gelb-oranger Kran-Ausleger | ✅ Importiert (25/40) |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | `DockService` (optional) | `24×1.4×24` DiamondPlate-Plattform | ✅ Importiert (25/40) |
| `DockControlConsole.fbx` | `DockControlConsole` | `DockService` (optional) | Prozedurale Status-Tafel | ✅ Importiert (25/40) |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | `WorldBuilderService` | Prozedurale Hub-Stände (`ToolSmith`, `Gadgets`) | ✅ Importiert (25/40) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | `NpcHubService` (optional) | Prozeduraler artikulierter Händler-Bot | ✅ Importiert (25/40) |
| `SmokestackTower.fbx` | `SmokestackTower` | `WorldBuilderService` | Prozeduraler äußerer Förderturm | ✅ Importiert (25/40) |
| `IndustrialFan.fbx` | `IndustrialFan` | `WorldBuilderService` (optional) | Prozedurales Lüfterrad | ✅ Importiert (25/40) |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | `WorldBuilderService` (optional) | Prozedurale Rohrsegmente | ✅ Importiert (25/40) |
| `ZiplinePylon.fbx` | `ZiplinePylon` | `WorldBuilderService` (optional) | Prozeduraler Zipline-Mast | ✅ Importiert (25/40) |
| `ScrapPlate.fbx` | `ScrapPlate` | `TitanSpawnerService` (optional) | Metall-Platten-Drop | ✅ Importiert (25/40) |
| `ScrapCoil.fbx` | `ScrapCoil` | `TitanSpawnerService` (optional) | Spulen-Drop | ✅ Importiert (25/40) |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | `TitanSpawnerService` (optional) | Treibstofftank-Drop | ✅ Importiert (25/40) |
| `ScrapCrawler.fbx` | `ScrapCrawler` | `CrawlerAiService` (optional) | Prozeduraler Wrack-Crawler | ✅ Importiert (25/40) |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | `TitanSpawnerService` | Prozeduraler Torso-Rückenrahmen (`BackSpine`) | ⏳ Batch-Import ausstehend (15/40) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | `TitanSpawnerService` | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) | ⏳ Batch-Import ausstehend (15/40) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | `TitanSpawnerService` | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) | ⏳ Batch-Import ausstehend (15/40) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | `TitanSpawnerService` | Prozedurale zerstörbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) | ⏳ Batch-Import ausstehend (15/40) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | `WorldBuilderService` | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-Röhre & Plasmakern (`Booth_FusionReactor`) | ⏳ Batch-Import ausstehend (15/40) |
| `HubForgeStation.fbx` | `HubForgeStation` | `WorldBuilderService` | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) | ⏳ Batch-Import ausstehend (15/40) |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` | `OverloadPhaseService` | Glühendes 3× Overload-Hitzeventil an der Titan-Oberbrust (`OverloadHeatVent`) | ⏳ Batch-Import ausstehend (15/40) |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` | `WorldBuilderService` | Prozeduraler Schwerlast-Dampfgeysir-Düsenkragen + Neon-Druckring (`GeyserNozzleRing_1..4`) | ⏳ Batch-Import ausstehend (15/40) |
| `HubHoloProjector.fbx` | `HubHoloProjector` | `WorldBuilderService` | Prozedurales Metall-Hologramm-Emitter-Pad (`HubHoloProjector_Forge` / `Gadgets` / `Fusion`) | ⏳ Batch-Import ausstehend (15/40) |
| `HubContractTerminal.fbx` | `HubContractTerminal` | `WorldBuilderService` | Prozedurales Weekly-Contract-Terminal mit Dunkelstahl-Sockel & Dual-Face-Screen (`HubContractTerminal`) | ⏳ Batch-Import ausstehend (15/40) |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` | `WorldBuilderService` | Prozeduraler Stativ-Mutator-Beacon mit leuchtendem Kristall-/Linsen-Emitter (`TitanMutatorBeacon_1..2`) | ⏳ Batch-Import ausstehend (15/40) |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` | `WorldBuilderService` | Prozeduraler industrieller PA-Lautsprecherturm am Hub-Torbogen (`DockAudioSpeaker_1..2`) | ⏳ Batch-Import ausstehend (15/40) |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` | `DockTrophyService` | Prozedurales Gold-Amber Zwillingskanonen-Monument (`Kanonen-Schlächter`) | ⏳ Batch-Import ausstehend (15/40) |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` | `DockTrophyService` | Prozedurales Orange-Cyan Hitzevent-Reaktor-Monument (`Overload-Bändiger`) | ⏳ Batch-Import ausstehend (15/40) |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` | `DockTrophyService` | Prozedurales Smaragd-Gold Bergungs-Emblem-Monument (`Bazaar-Kontraktor`) | ⏳ Batch-Import ausstehend (15/40) |

## Studio-Import-Checkliste (Roblox 3D Importer)
1. **Ordner anlegen:** In `ReplicatedStorage` einen `Folder` namens **`Assets`** erstellen.
2. **Importieren:** `Avatar` / `3D Importer` nutzen, `Scale Unit = Studs` (oder `Meters` mit passender Größe, z. B. Cutter ca. `1.8` Studs lang, Titan-Kopf ca. `5.5` Studs breit).
3. **Ausrichtung:** Werkzeuge (`Cutter_*`, `PlasmaCutterTool`) entlang `-Z` nach vorne ausrichten; `Turret_StunLaser` & `BlackMarketBooth` entlang `-Z` nach vorne.
4. **Kollision & Anker:** Standardmäßig auf `Anchored = true`, `CanCollide = false` lassen (`AssetRegistry` setzt beim Spawnen `Anchored`/`CanCollide`/`Massless` automatisch passend zum Einsatzzweck).
5. **Exakt umbenennen:** Das importierte `Model` oder `MeshPart` exakt nach Spalte 2 benennen (keine `.fbx`-Endung).
