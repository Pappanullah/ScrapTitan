# SCRAP TITAN — Blender Asset Import Map

Alle exportierten `.fbx`-Dateien liegen unter `assets/blender/exports/`.  
Sobald ein Modell in Roblox Studio unter **`ReplicatedStorage.Assets`** mit dem exakten Namen aus dieser Tabelle liegt, ersetzt [`AssetRegistry.luau`](../src/shared/config/AssetRegistry.luau) automatisch die prozedurale Geometrie. Fehlt ein Asset, greift das Spiel nahtlos auf das prozedurale Modell zurück.

**Studio-Import-Fortschritt:** `✅ Importiert (25/73)` · `⏳ Batch-Import ausstehend (48/73)`

## 1:1 Mapping-Tabelle (73 `.fbx`-Dateien)

| `.fbx`-Datei (`assets/blender/exports/`) | Name unter `ReplicatedStorage.Assets` | Verwendet von | Prozeduraler Fallback | Studio-Import-Status |
| :--- | :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | `TitanSpawnerService` | Grauer Block-Kopf (`Head`) | ✅ Importiert (25/73) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | `TitanSpawnerService` | Block-Kopf + Flügelstreben | ✅ Importiert (25/73) |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | `TitanSpawnerService` | Block-Kopf + Abyssal-Spire | ✅ Importiert (25/73) |
| `TitanHeadChest.fbx` | `TitanHeadChest` | `TitanSpawnerService` | Fallback-Kopf falls Klassenspezifischer fehlt | ✅ Importiert (25/73) |
| `CoreStandard.fbx` | `CoreStandard` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK1` / `MK2`) | ✅ Importiert (25/73) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK3`) | ✅ Importiert (25/73) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | `ToolVisualService` | Prozeduraler Tier-1 Rost-Brenner | ✅ Importiert (25/73) |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | `ToolVisualService` | Prozeduraler Tier-2/Tier-4 Cutter | ✅ Importiert (25/73) |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | `ToolVisualService` | Prozedurale Tier-3 Laser-Lanze | ✅ Importiert (25/73) |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | `ToolVisualService` | Prozeduraler Tier-5 Abyssal-Reaper | ✅ Importiert (25/73) |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | `DockDefenseService` | Prozedurale Turret-Basis + Laserlauf | ✅ Importiert (25/73) |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | `DockDefenseService` | Laser-Strahl ohne Pylon-Gehäuse | ✅ Importiert (25/73) |
| `DockCraneBoom.fbx` | `DockCraneBoom` | `DockService` | Prozeduraler gelb-oranger Kran-Ausleger | ✅ Importiert (25/73) |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | `DockService` (optional) | `24×1.4×24` DiamondPlate-Plattform | ✅ Importiert (25/73) |
| `DockControlConsole.fbx` | `DockControlConsole` | `DockService` (optional) | Prozedurale Status-Tafel | ✅ Importiert (25/73) |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | `WorldBuilderService` | Prozedurale Hub-Stände (`ToolSmith`, `Gadgets`) | ✅ Importiert (25/73) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | `NpcHubService` (optional) | Prozeduraler artikulierter Händler-Bot | ✅ Importiert (25/73) |
| `SmokestackTower.fbx` | `SmokestackTower` | `WorldBuilderService` | Prozeduraler äußerer Förderturm | ✅ Importiert (25/73) |
| `IndustrialFan.fbx` | `IndustrialFan` | `WorldBuilderService` (optional) | Prozedurales Lüfterrad | ✅ Importiert (25/73) |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | `WorldBuilderService` (optional) | Prozedurale Rohrsegmente | ✅ Importiert (25/73) |
| `ZiplinePylon.fbx` | `ZiplinePylon` | `WorldBuilderService` (optional) | Prozeduraler Zipline-Mast | ✅ Importiert (25/73) |
| `ScrapPlate.fbx` | `ScrapPlate` | `TitanSpawnerService` (optional) | Metall-Platten-Drop | ✅ Importiert (25/73) |
| `ScrapCoil.fbx` | `ScrapCoil` | `TitanSpawnerService` (optional) | Spulen-Drop | ✅ Importiert (25/73) |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | `TitanSpawnerService` (optional) | Treibstofftank-Drop | ✅ Importiert (25/73) |
| `ScrapCrawler.fbx` | `ScrapCrawler` | `CrawlerAiService` (optional) | Prozeduraler Wrack-Crawler | ✅ Importiert (25/73) |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | `TitanSpawnerService` | Prozeduraler Torso-Rückenrahmen (`BackSpine`) | ⏳ Batch-Import ausstehend (48/73) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | `TitanSpawnerService` | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) | ⏳ Batch-Import ausstehend (48/73) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | `TitanSpawnerService` | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) | ⏳ Batch-Import ausstehend (48/73) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | `TitanSpawnerService` | Prozedurale zerstörbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) | ⏳ Batch-Import ausstehend (48/73) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | `WorldBuilderService` | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-Röhre & Plasmakern (`Booth_FusionReactor`) | ⏳ Batch-Import ausstehend (48/73) |
| `HubForgeStation.fbx` | `HubForgeStation` | `WorldBuilderService` | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) | ⏳ Batch-Import ausstehend (48/73) |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` | `OverloadPhaseService` | Glühendes 3× Overload-Hitzeventil an der Titan-Oberbrust (`OverloadHeatVent`) | ⏳ Batch-Import ausstehend (48/73) |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` | `WorldBuilderService` | Prozeduraler Schwerlast-Dampfgeysir-Düsenkragen + Neon-Druckring (`GeyserNozzleRing_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `HubHoloProjector.fbx` | `HubHoloProjector` | `WorldBuilderService` | Prozedurales Metall-Hologramm-Emitter-Pad (`HubHoloProjector_Forge` / `Gadgets` / `Fusion`) | ⏳ Batch-Import ausstehend (48/73) |
| `HubContractTerminal.fbx` | `HubContractTerminal` | `WorldBuilderService` | Prozedurales Weekly-Contract-Terminal mit Dunkelstahl-Sockel & Dual-Face-Screen (`HubContractTerminal`) | ⏳ Batch-Import ausstehend (48/73) |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` | `WorldBuilderService` | Prozeduraler Stativ-Mutator-Beacon mit leuchtendem Kristall-/Linsen-Emitter (`TitanMutatorBeacon_1..2`) | ⏳ Batch-Import ausstehend (48/73) |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` | `WorldBuilderService` | Prozeduraler industrieller PA-Lautsprecherturm am Hub-Torbogen (`DockAudioSpeaker_1..2`) | ⏳ Batch-Import ausstehend (48/73) |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` | `DockTrophyService` | Prozedurales Gold-Amber Zwillingskanonen-Monument (`Kanonen-Schlächter`) | ⏳ Batch-Import ausstehend (48/73) |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` | `DockTrophyService` | Prozedurales Orange-Cyan Hitzevent-Reaktor-Monument (`Overload-Bändiger`) | ⏳ Batch-Import ausstehend (48/73) |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` | `DockTrophyService` | Prozedurales Smaragd-Gold Bergungs-Emblem-Monument (`Bazaar-Kontraktor`) | ⏳ Batch-Import ausstehend (48/73) |
| `IndustrialJumpPad.fbx` | `IndustrialJumpPad` | `WorldBuilderService` | Prozedurales Multi-Part Industrial Launch Pad mit Hydraulik-Zylindern & Cyan-Chevrons (`IndustrialJumpPad_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `AerialBoosterRing.fbx` | `AerialBoosterRing` | `WorldBuilderService` | Prozeduraler schwebender Achteck-Booster-Ring mit Cyan/Amber-Leitfinnen (`AerialBoosterRing_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `TrophyAerialAce.fbx` | `TrophyAerialAce` | `DockTrophyService` | Prozedurales geflügeltes Gold-Cyan Luft-Chirurg-Monument (`Luft-Chirurg`) | ⏳ Batch-Import ausstehend (48/73) |
| `ScaffoldCatwalkTower.fbx` | `ScaffoldCatwalkTower` | `WorldBuilderService` | Prozeduraler Industrie-Catwalk-Turm mit Kreuzstreben, Geländern & Arbeitslicht (`Scaffold_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `ZiplineAnchorRig.fbx` | `ZiplineAnchorRig` | `WorldBuilderService` | Prozeduraler Zipline-Ankermast mit Spannstreben & Cyan-Leitpfeilen (`ZiplineStart_1..4` / `ZiplineEnd_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `AerialComboBeacon.fbx` | `AerialComboBeacon` | `WorldBuilderService` | Prozeduraler Aerial-Combo-Beacon über den Booster-Ringen (`AerialBoosterRing_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `DockCraneGantry.fbx` | `DockCraneGantry` | `DockService` | Prozeduraler Industrial Gantry Crane mit A-Frame-Beinen, Fachwerk-Brücke, Laufkatze & Warnleuchte (`DockCraneGantry`) | ⏳ Batch-Import ausstehend (48/73) |
| `ScrapSmelterHopper.fbx` | `ScrapSmelterHopper` | `DockService` | Prozeduraler Scrap Smelter Hopper mit 4 Trichterwänden, glühendem Schmelzbett & Hazard-Rand (`ScrapSmelterHopper`) | ⏳ Batch-Import ausstehend (48/73) |
| `OverchargeBreachCore.fbx` | `OverchargeBreachCore` | `WorldBuilderService` | Optionaler zentraler Overcharge-Breach-Kern über dem Pit-Kern (`Vector3.new(0, 4, 0)`) | ⏳ Batch-Import ausstehend (48/73) |
| `PitRailgunTurret.fbx` | `PitRailgunTurret` | `PitRailgunService` | Prozeduraler Heavy Pit Railgun Turret mit Drehkranz, Doppel-Kühlrippen-Lauf & Cyan-Kondensator-Ringen (`PitRailgun_West` / `PitRailgun_East`) | ⏳ Batch-Import ausstehend (48/73) |
| `PitHazardBarrier.fbx` | `PitHazardBarrier` | `WorldBuilderService` | Prozedurale mehrteilige Industrial Hazard Barrier mit Stahl-Rammpollern, Warnstreifen-Trägern & Warn-Beacons (`PitHazardBarrier_1..16`) | ⏳ Batch-Import ausstehend (48/73) |
| `StaggerResonanceNode.fbx` | `StaggerResonanceNode` | `WorldBuilderService` | Prozeduraler Pit-Kardinal-Resonanzpunkt-Pylon mit Neon-Resonanzkern & SurfaceGui (`StaggerResonanceNode_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `TitanPitPedestal.fbx` | `TitanPitPedestal` | `WorldBuilderService` | Prozedurales achteckiges Stahl-Reaktor-Podest mit erhöhtem Kragen & glühendem Energie-Ring (`TitanPitPedestal`) | ⏳ Batch-Import ausstehend (48/73) |
| `PitCoolingGrate.fbx` | `PitCoolingGrate` | `WorldBuilderService` | Prozeduraler eingelassener Plasma-/Kühlkanal mit Stahl-Laufgitter (`PitCoolingGrate_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `RailgunOverchargeCoil.fbx` | `RailgunOverchargeCoil` | `PitRailgunService` | Prozedurale Railgun-Overcharge-Kondensatorspule (`RailgunOverchargeCoil`) | ⏳ Batch-Import ausstehend (48/73) |
| `PitPowerConduit.fbx` | `PitPowerConduit` | `WorldBuilderService` | Prozedurales vertikales Stahl-Rohrbündel mit Halteklammern & Neon-Energie-Segmenten (`PitPowerConduit_1..8`) | ⏳ Batch-Import ausstehend (48/73) |
| `ArenaFloodlightTower.fbx` | `ArenaFloodlightTower` | `WorldBuilderService` | Prozeduraler Stahl-Gittermast mit schrägem Scheinwerfergehäuse & warm-weißem SpotLight (`ArenaFloodlightTower_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `ReactorOverheatCore.fbx` | `ReactorOverheatCore` | `WorldBuilderService` | Optionaler zentraler Overheat-Reaktorkern unter dem Podest (`TitanPitPedestal`) | ⏳ Batch-Import ausstehend (48/73) |
| `BazaarGateArch.fbx` | `BazaarGateArch` | `WorldBuilderService` | Prozeduraler Industrial-Bazaar-Torbogen mit X-Streben, Kabeltrassen, Amber-Portalleuchten & `SurfaceGui` (`BazaarGateArch`) | ⏳ Batch-Import ausstehend (48/73) |
| `PitEntryRamp.fbx` | `PitEntryRamp` | `WorldBuilderService` | Prozedurale Pit-Zugangsrampe mit geriffeltem Stahl-Laufsteg, Warn-Leitplanken & Cyan-Leitstreifen (`PitEntryRamp_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `ArenaStatusPylon.fbx` | `ArenaStatusPylon` | `WorldBuilderService` | Prozeduraler Arena-Status-Pylon mit schrägem `SurfaceGui`-Display & Cyan-Gold-Signalspitze (`ArenaStatusPylon_1..2`) | ⏳ Batch-Import ausstehend (48/73) |
| `DockBridgeSpan.fbx` | `DockBridgeSpan` | `WorldBuilderService` | Prozedurale Schwerlast-Verbindungsbrücke mit Stahl-Deckplatten, Fachwerk-Geländer & Stützträgern (`DockBridgeSpan_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `OverheadCableGantry.fbx` | `OverheadCableGantry` | `WorldBuilderService` | Prozedurale Überkopf-Kabelbrücke mit Stahl-Trägerbogen, Energiekabeln & Amber-Positionsleuchten (`OverheadCableGantry_1..4`) | ⏳ Batch-Import ausstehend (48/73) |
| `ArenaTelemetryConsole.fbx` | `ArenaTelemetryConsole` | `WorldBuilderService` | Prozedurales schräges Industrie-Diagnosepult am Bazaar-Eingang mit `SurfaceGui` (`ArenaTelemetryConsole`) | ⏳ Batch-Import ausstehend (48/73) |
| `TelemetryHoloProjector.fbx` | `TelemetryHoloProjector` | `WorldBuilderService` | Prozeduraler Telemetrie-Holo-Projektor mit Oktagon-Sockel, Messing-Finnen & Cyan-Holo-Linse | ⏳ Batch-Import ausstehend (48/73) |
| `PitRailgunCapacitorBank.fbx` | `PitRailgunCapacitorBank` | `PitRailgunService` / `WorldBuilderService` | Prozedurale 6-Zellen-Railgun-Kondensatorbank mit Messing-Busbar & Cyan-Lichtbogenkern | ⏳ Batch-Import ausstehend (48/73) |
| `DockRepairGantry.fbx` | `DockRepairGantry` | `DockService` / `WorldBuilderService` | Prozeduraler Schwerlast-Reparatur-Portalkran mit Laufkatze, Doppel-Schweißarmen & Cyan-Arbeitslicht | ⏳ Batch-Import ausstehend (48/73) |
| `TitanCoreExtractionPod.fbx` | `TitanCoreExtractionPod` | `WorldBuilderService` / `TitanSpawnerService` | Prozedurales oktagonales Titan-Kern-Extraktionspod mit Hydraulikfüßen, Messing-Klammern & Cyan-Plasmakern | ⏳ Batch-Import ausstehend (48/73) |
| `PitAerialRingPylon.fbx` | `PitAerialRingPylon` | `WorldBuilderService` | Prozeduraler Pit-Booster-Ring-Pylon mit Auslegerarm, Achteck-Stahlring & Cyan-Emissive-Leitring | ⏳ Batch-Import ausstehend (48/73) |
| `BazaarContractTerminal.fbx` | `BazaarContractTerminal` | `WorldBuilderService` | Prozedurales Bazaar-Vertragsterminal mit Doppelpfosten-Chassis, Scanner-Pad & Cyan-Holo-Display | ⏳ Batch-Import ausstehend (48/73) |
| `TitanOverloadShieldGen.fbx` | `TitanOverloadShieldGen` | `WorldBuilderService` / `OverloadPhaseService` | Gepanzerter 3-Bein-Schildgenerator-Pylon mit Energie-Spule & Cyan-Emissive-Kern | ⏳ Batch-Import ausstehend (48/73) |
| `DockUpgradeWorkbench.fbx` | `DockUpgradeWorkbench` | `WorldBuilderService` / `DockService` | Industrie-Werkbank mit Schraubstock, Werkzeug-Rack & Amber-Arbeitsleuchte | ⏳ Batch-Import ausstehend (48/73) |
| `PitHazardSirenBeacon.fbx` | `PitHazardSirenBeacon` | `WorldBuilderService` | Drehbare Gefahren-Rundumsirene auf Stahlsockel mit Schutzgitter & Warn-Linse | ⏳ Batch-Import ausstehend (48/73) |

## Studio-Import-Checkliste (Roblox 3D Importer)
1. **Ordner anlegen:** In `ReplicatedStorage` einen `Folder` namens **`Assets`** erstellen.
2. **Importieren:** `Avatar` / `3D Importer` nutzen, `Scale Unit = Studs` (oder `Meters` mit passender Größe, z. B. Cutter ca. `1.8` Studs lang, Titan-Kopf ca. `5.5` Studs breit).
3. **Ausrichtung:** Werkzeuge (`Cutter_*`, `PlasmaCutterTool`) entlang `-Z` nach vorne ausrichten; `Turret_StunLaser` & `BlackMarketBooth` entlang `-Z` nach vorne.
4. **Kollision & Anker:** Standardmäßig auf `Anchored = true`, `CanCollide = false` lassen (`AssetRegistry` setzt beim Spawnen `Anchored`/`CanCollide`/`Massless` automatisch passend zum Einsatzzweck).
5. **Exakt umbenennen:** Das importierte `Model` oder `MeshPart` exakt nach Spalte 2 benennen (keine `.fbx`-Endung).
