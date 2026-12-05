# SCRAP TITAN — Blender Asset Import Map

Alle exportierten `.fbx`-Dateien liegen unter `assets/blender/exports/`.  
Sobald ein Modell in Roblox Studio unter **`ReplicatedStorage.Assets`** mit dem exakten Namen aus dieser Tabelle liegt, ersetzt [`AssetRegistry.luau`](../src/shared/config/AssetRegistry.luau) automatisch die prozedurale Geometrie. Fehlt ein Asset, greift das Spiel nahtlos auf das prozedurale Modell zurück.

**Studio-Import-Fortschritt:** `✅ Importiert (25/110)` · `⏳ Batch-Import ausstehend (85/110)`  
**Verifiziertes Live-Inventar (`ReplicatedStorage/Assets`, 25/107):** `AcidPipeSegment`, `BlackMarketBooth`, `CoreAbyssal`, `CoreStandard`, `Cutter_T1_RustTorch`, `Cutter_T3_LaserLance`, `Cutter_T5_AbyssalReaper`, `DockControlConsole`, `DockCraneBoom`, `IndustrialFan`, `MarketNpcBot`, `PlasmaCutterTool`, `PlayerDockPlatform`, `ScrapCoil`, `ScrapCrawler`, `ScrapFuelPod`, `ScrapPlate`, `SmokestackTower`, `TitanHeadChest`, `TitanHead_MK1_Krake`, `TitanHead_MK2_Engel`, `TitanHead_MK3_Abyssal`, `Turret_StunLaser`, `Turret_TripLaserPylon`, `ZiplinePylon`.

## 1:1 Mapping-Tabelle (110 `.fbx`-Dateien)

| `.fbx`-Datei (`assets/blender/exports/`) | Name unter `ReplicatedStorage.Assets` | Verwendet von | Prozeduraler Fallback | Studio-Import-Status |
| :--- | :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | `TitanSpawnerService` | Grauer Block-Kopf (`Head`) | ✅ Importiert (25/110) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | `TitanSpawnerService` | Block-Kopf + Flügelstreben | ✅ Importiert (25/110) |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | `TitanSpawnerService` | Block-Kopf + Abyssal-Spire | ✅ Importiert (25/110) |
| `TitanHeadChest.fbx` | `TitanHeadChest` | `TitanSpawnerService` | Fallback-Kopf falls Klassenspezifischer fehlt | ✅ Importiert (25/110) |
| `CoreStandard.fbx` | `CoreStandard` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK1` / `MK2`) | ✅ Importiert (25/110) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK3`) | ✅ Importiert (25/110) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | `ToolVisualService` | Prozeduraler Tier-1 Rost-Brenner | ✅ Importiert (25/110) |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | `ToolVisualService` | Prozeduraler Tier-2/Tier-4 Cutter | ✅ Importiert (25/110) |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | `ToolVisualService` | Prozedurale Tier-3 Laser-Lanze | ✅ Importiert (25/110) |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | `ToolVisualService` | Prozeduraler Tier-5 Abyssal-Reaper | ✅ Importiert (25/110) |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | `DockDefenseService` | Prozedurale Turret-Basis + Laserlauf | ✅ Importiert (25/110) |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | `DockDefenseService` | Laser-Strahl ohne Pylon-Gehäuse | ✅ Importiert (25/110) |
| `DockCraneBoom.fbx` | `DockCraneBoom` | `DockService` | Prozeduraler gelb-oranger Kran-Ausleger | ✅ Importiert (25/110) |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | `DockService` (optional) | `24×1.4×24` DiamondPlate-Plattform | ✅ Importiert (25/110) |
| `DockControlConsole.fbx` | `DockControlConsole` | `DockService` (optional) | Prozedurale Status-Tafel | ✅ Importiert (25/110) |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | `WorldBuilderService` | Prozedurale Hub-Stände (`ToolSmith`, `Gadgets`) | ✅ Importiert (25/110) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | `NpcHubService` (optional) | Prozeduraler artikulierter Händler-Bot | ✅ Importiert (25/110) |
| `SmokestackTower.fbx` | `SmokestackTower` | `WorldBuilderService` | Prozeduraler äußerer Förderturm | ✅ Importiert (25/110) |
| `IndustrialFan.fbx` | `IndustrialFan` | `WorldBuilderService` (optional) | Prozedurales Lüfterrad | ✅ Importiert (25/110) |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | `WorldBuilderService` (optional) | Prozedurale Rohrsegmente | ✅ Importiert (25/110) |
| `ZiplinePylon.fbx` | `ZiplinePylon` | `WorldBuilderService` (optional) | Prozeduraler Zipline-Mast | ✅ Importiert (25/110) |
| `ScrapPlate.fbx` | `ScrapPlate` | `TitanSpawnerService` (optional) | Metall-Platten-Drop | ✅ Importiert (25/110) |
| `ScrapCoil.fbx` | `ScrapCoil` | `TitanSpawnerService` (optional) | Spulen-Drop | ✅ Importiert (25/110) |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | `TitanSpawnerService` (optional) | Treibstofftank-Drop | ✅ Importiert (25/110) |
| `ScrapCrawler.fbx` | `ScrapCrawler` | `CrawlerAiService` (optional) | Prozeduraler Wrack-Crawler | ✅ Importiert (25/110) |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | `TitanSpawnerService` | Prozeduraler Torso-Rückenrahmen (`BackSpine`) | ⏳ Batch-Import ausstehend (85/110) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | `TitanSpawnerService` | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) | ⏳ Batch-Import ausstehend (85/110) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | `TitanSpawnerService` | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) | ⏳ Batch-Import ausstehend (85/110) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | `TitanSpawnerService` | Prozedurale zerstörbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) | ⏳ Batch-Import ausstehend (85/110) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | `WorldBuilderService` | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-Röhre & Plasmakern (`Booth_FusionReactor`) | ⏳ Batch-Import ausstehend (85/110) |
| `HubForgeStation.fbx` | `HubForgeStation` | `WorldBuilderService` | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) | ⏳ Batch-Import ausstehend (85/110) |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` | `OverloadPhaseService` | Glühendes 3× Overload-Hitzeventil an der Titan-Oberbrust (`OverloadHeatVent`) | ⏳ Batch-Import ausstehend (85/110) |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` | `WorldBuilderService` | Prozeduraler Schwerlast-Dampfgeysir-Düsenkragen + Neon-Druckring (`GeyserNozzleRing_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `HubHoloProjector.fbx` | `HubHoloProjector` | `WorldBuilderService` | Prozedurales Metall-Hologramm-Emitter-Pad (`HubHoloProjector_Forge` / `Gadgets` / `Fusion`) | ⏳ Batch-Import ausstehend (85/110) |
| `HubContractTerminal.fbx` | `HubContractTerminal` | `WorldBuilderService` | Prozedurales Weekly-Contract-Terminal mit Dunkelstahl-Sockel & Dual-Face-Screen (`HubContractTerminal`) | ⏳ Batch-Import ausstehend (85/110) |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` | `WorldBuilderService` | Prozeduraler Stativ-Mutator-Beacon mit leuchtendem Kristall-/Linsen-Emitter (`TitanMutatorBeacon_1..2`) | ⏳ Batch-Import ausstehend (85/110) |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` | `WorldBuilderService` | Prozeduraler industrieller PA-Lautsprecherturm am Hub-Torbogen (`DockAudioSpeaker_1..2`) | ⏳ Batch-Import ausstehend (85/110) |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` | `DockTrophyService` | Prozedurales Gold-Amber Zwillingskanonen-Monument (`Kanonen-Schlächter`) | ⏳ Batch-Import ausstehend (85/110) |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` | `DockTrophyService` | Prozedurales Orange-Cyan Hitzevent-Reaktor-Monument (`Overload-Bändiger`) | ⏳ Batch-Import ausstehend (85/110) |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` | `DockTrophyService` | Prozedurales Smaragd-Gold Bergungs-Emblem-Monument (`Bazaar-Kontraktor`) | ⏳ Batch-Import ausstehend (85/110) |
| `IndustrialJumpPad.fbx` | `IndustrialJumpPad` | `WorldBuilderService` | Prozedurales Multi-Part Industrial Launch Pad mit Hydraulik-Zylindern & Cyan-Chevrons (`IndustrialJumpPad_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `AerialBoosterRing.fbx` | `AerialBoosterRing` | `WorldBuilderService` | Prozeduraler schwebender Achteck-Booster-Ring mit Cyan/Amber-Leitfinnen (`AerialBoosterRing_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `TrophyAerialAce.fbx` | `TrophyAerialAce` | `DockTrophyService` | Prozedurales geflügeltes Gold-Cyan Luft-Chirurg-Monument (`Luft-Chirurg`) | ⏳ Batch-Import ausstehend (85/110) |
| `ScaffoldCatwalkTower.fbx` | `ScaffoldCatwalkTower` | `WorldBuilderService` | Prozeduraler Industrie-Catwalk-Turm mit Kreuzstreben, Geländern & Arbeitslicht (`Scaffold_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `ZiplineAnchorRig.fbx` | `ZiplineAnchorRig` | `WorldBuilderService` | Prozeduraler Zipline-Ankermast mit Spannstreben & Cyan-Leitpfeilen (`ZiplineStart_1..4` / `ZiplineEnd_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `AerialComboBeacon.fbx` | `AerialComboBeacon` | `WorldBuilderService` | Prozeduraler Aerial-Combo-Beacon über den Booster-Ringen (`AerialBoosterRing_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `DockCraneGantry.fbx` | `DockCraneGantry` | `DockService` | Prozeduraler Industrial Gantry Crane mit A-Frame-Beinen, Fachwerk-Brücke, Laufkatze & Warnleuchte (`DockCraneGantry`) | ⏳ Batch-Import ausstehend (85/110) |
| `ScrapSmelterHopper.fbx` | `ScrapSmelterHopper` | `DockService` | Prozeduraler Scrap Smelter Hopper mit 4 Trichterwänden, glühendem Schmelzbett & Hazard-Rand (`ScrapSmelterHopper`) | ⏳ Batch-Import ausstehend (85/110) |
| `OverchargeBreachCore.fbx` | `OverchargeBreachCore` | `WorldBuilderService` | Optionaler zentraler Overcharge-Breach-Kern über dem Pit-Kern (`Vector3.new(0, 4, 0)`) | ⏳ Batch-Import ausstehend (85/110) |
| `PitRailgunTurret.fbx` | `PitRailgunTurret` | `PitRailgunService` | Prozeduraler Heavy Pit Railgun Turret mit Drehkranz, Doppel-Kühlrippen-Lauf & Cyan-Kondensator-Ringen (`PitRailgun_West` / `PitRailgun_East`) | ⏳ Batch-Import ausstehend (85/110) |
| `PitHazardBarrier.fbx` | `PitHazardBarrier` | `WorldBuilderService` | Prozedurale mehrteilige Industrial Hazard Barrier mit Stahl-Rammpollern, Warnstreifen-Trägern & Warn-Beacons (`PitHazardBarrier_1..16`) | ⏳ Batch-Import ausstehend (85/110) |
| `StaggerResonanceNode.fbx` | `StaggerResonanceNode` | `WorldBuilderService` | Prozeduraler Pit-Kardinal-Resonanzpunkt-Pylon mit Neon-Resonanzkern & SurfaceGui (`StaggerResonanceNode_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `TitanPitPedestal.fbx` | `TitanPitPedestal` | `WorldBuilderService` | Prozedurales achteckiges Stahl-Reaktor-Podest mit erhöhtem Kragen & glühendem Energie-Ring (`TitanPitPedestal`) | ⏳ Batch-Import ausstehend (85/110) |
| `PitCoolingGrate.fbx` | `PitCoolingGrate` | `WorldBuilderService` | Prozeduraler eingelassener Plasma-/Kühlkanal mit Stahl-Laufgitter (`PitCoolingGrate_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `RailgunOverchargeCoil.fbx` | `RailgunOverchargeCoil` | `PitRailgunService` | Prozedurale Railgun-Overcharge-Kondensatorspule (`RailgunOverchargeCoil`) | ⏳ Batch-Import ausstehend (85/110) |
| `PitPowerConduit.fbx` | `PitPowerConduit` | `WorldBuilderService` | Prozedurales vertikales Stahl-Rohrbündel mit Halteklammern & Neon-Energie-Segmenten (`PitPowerConduit_1..8`) | ⏳ Batch-Import ausstehend (85/110) |
| `ArenaFloodlightTower.fbx` | `ArenaFloodlightTower` | `WorldBuilderService` | Prozeduraler Stahl-Gittermast mit schrägem Scheinwerfergehäuse & warm-weißem SpotLight (`ArenaFloodlightTower_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `ReactorOverheatCore.fbx` | `ReactorOverheatCore` |
| `ScrapTitanCenturyCore.fbx` | `ScrapTitanCenturyCore` |
| `PitChainResonancePylon.fbx` | `PitChainResonancePylon` |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` | `WorldBuilderService` | Optionaler zentraler Overheat-Reaktorkern unter dem Podest (`TitanPitPedestal`) | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarGateArch.fbx` | `BazaarGateArch` | `WorldBuilderService` | Prozeduraler Industrial-Bazaar-Torbogen mit X-Streben, Kabeltrassen, Amber-Portalleuchten & `SurfaceGui` (`BazaarGateArch`) | ⏳ Batch-Import ausstehend (85/110) |
| `PitEntryRamp.fbx` | `PitEntryRamp` | `WorldBuilderService` | Prozedurale Pit-Zugangsrampe mit geriffeltem Stahl-Laufsteg, Warn-Leitplanken & Cyan-Leitstreifen (`PitEntryRamp_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `ArenaStatusPylon.fbx` | `ArenaStatusPylon` | `WorldBuilderService` | Prozeduraler Arena-Status-Pylon mit schrägem `SurfaceGui`-Display & Cyan-Gold-Signalspitze (`ArenaStatusPylon_1..2`) | ⏳ Batch-Import ausstehend (85/110) |
| `DockBridgeSpan.fbx` | `DockBridgeSpan` | `WorldBuilderService` | Prozedurale Schwerlast-Verbindungsbrücke mit Stahl-Deckplatten, Fachwerk-Geländer & Stützträgern (`DockBridgeSpan_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `OverheadCableGantry.fbx` | `OverheadCableGantry` | `WorldBuilderService` | Prozedurale Überkopf-Kabelbrücke mit Stahl-Trägerbogen, Energiekabeln & Amber-Positionsleuchten (`OverheadCableGantry_1..4`) | ⏳ Batch-Import ausstehend (85/110) |
| `ArenaTelemetryConsole.fbx` | `ArenaTelemetryConsole` | `WorldBuilderService` | Prozedurales schräges Industrie-Diagnosepult am Bazaar-Eingang mit `SurfaceGui` (`ArenaTelemetryConsole`) | ⏳ Batch-Import ausstehend (85/110) |
| `TelemetryHoloProjector.fbx` | `TelemetryHoloProjector` | `WorldBuilderService` | Prozeduraler Telemetrie-Holo-Projektor mit Oktagon-Sockel, Messing-Finnen & Cyan-Holo-Linse | ⏳ Batch-Import ausstehend (85/110) |
| `PitRailgunCapacitorBank.fbx` | `PitRailgunCapacitorBank` | `PitRailgunService` / `WorldBuilderService` | Prozedurale 6-Zellen-Railgun-Kondensatorbank mit Messing-Busbar & Cyan-Lichtbogenkern | ⏳ Batch-Import ausstehend (85/110) |
| `DockRepairGantry.fbx` | `DockRepairGantry` | `DockService` / `WorldBuilderService` | Prozeduraler Schwerlast-Reparatur-Portalkran mit Laufkatze, Doppel-Schweißarmen & Cyan-Arbeitslicht | ⏳ Batch-Import ausstehend (85/110) |
| `TitanCoreExtractionPod.fbx` | `TitanCoreExtractionPod` | `WorldBuilderService` / `TitanSpawnerService` | Prozedurales oktagonales Titan-Kern-Extraktionspod mit Hydraulikfüßen, Messing-Klammern & Cyan-Plasmakern | ⏳ Batch-Import ausstehend (85/110) |
| `PitAerialRingPylon.fbx` | `PitAerialRingPylon` | `WorldBuilderService` | Prozeduraler Pit-Booster-Ring-Pylon mit Auslegerarm, Achteck-Stahlring & Cyan-Emissive-Leitring | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarContractTerminal.fbx` | `BazaarContractTerminal` | `WorldBuilderService` | Prozedurales Bazaar-Vertragsterminal mit Doppelpfosten-Chassis, Scanner-Pad & Cyan-Holo-Display | ⏳ Batch-Import ausstehend (85/110) |
| `TitanOverloadShieldGen.fbx` | `TitanOverloadShieldGen` | `WorldBuilderService` / `OverloadPhaseService` | Gepanzerter 3-Bein-Schildgenerator-Pylon mit Energie-Spule & Cyan-Emissive-Kern | ⏳ Batch-Import ausstehend (85/110) |
| `DockUpgradeWorkbench.fbx` | `DockUpgradeWorkbench` | `WorldBuilderService` / `DockService` | Industrie-Werkbank mit Schraubstock, Werkzeug-Rack & Amber-Arbeitsleuchte | ⏳ Batch-Import ausstehend (85/110) |
| `PitHazardSirenBeacon.fbx` | `PitHazardSirenBeacon` | `WorldBuilderService` | Drehbare Gefahren-Rundumsirene auf Stahlsockel mit Schutzgitter & Warn-Linse | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarHoloLeaderboard.fbx` | `BazaarHoloLeaderboard` | `WorldBuilderService` | Monumentaler Industrie-Hologramm-Rahmen mit seitlichen Kühlrippen & Gold-Cyan-Akzenten | ⏳ Batch-Import ausstehend (85/110) |
| `PitSteamPipeManifold.fbx` | `PitSteamPipeManifold` | `WorldBuilderService` | Hochdruck-Dampfrohr-Verteiler mit 3 Druckventilen, Manometer & Messing-Flanschen | ⏳ Batch-Import ausstehend (85/110) |
| `TitanDebrisCrusher.fbx` | `TitanDebrisCrusher` | `WorldBuilderService` | Hydraulische Schrott-Presse mit Pressstempel, Schutzbügel & Warnstreifen | ⏳ Batch-Import ausstehend (85/110) |
| `TitanCoolingTower.fbx` | `TitanCoolingTower` | `WorldBuilderService` | Segmentierter Industrie-Kühlturm mit Stützstreben, Abluft-Ring & Warn-Beacons | ⏳ Batch-Import ausstehend (85/110) |
| `DockDroneLandingPad.fbx` | `DockDroneLandingPad` | `WorldBuilderService` / `DockService` | Oktogonale Drohnen-Landeplattform mit LED-Leitmarkierungen & Ladekontakten | ⏳ Batch-Import ausstehend (85/110) |
| `PitEmergencyCatwalkGate.fbx` | `PitEmergencyCatwalkGate` | `WorldBuilderService` | Sicherheits-Schleusentor für Pit-Catwalks mit Hydraulik-Rahmen & Warnleiste | ⏳ Batch-Import ausstehend (85/110) |
| `ScrapTitanMonumentStatue.fbx` | `ScrapTitanMonumentStatue` | `WorldBuilderService` / `DockTrophyService` | Monumentale Titan-Trophäen-Statue auf achteckigem Sockel mit gekreuztem Plasma-Cutter, gepanzertem Torso, Schulterkanonen-Silhouette & Gold-Cyan-Meilenstein-Plakette | ⏳ Batch-Import ausstehend (85/110) |
| `TitanSolarCoreReactor.fbx` | `TitanSolarCoreReactor` | `WorldBuilderService` / `TitanSpawnerService` | Prozeduraler Solar-Kern-Reaktor mit Oktogon-Sockel, Plasma-Kern, Doppel-Gyro-Ringen & Messing-Kühlrippen | ⏳ Batch-Import ausstehend (85/110) |
| `TitanAbyssalPauldron.fbx` | `TitanAbyssalPauldron` | `TitanSpawnerService` | Prozedurale Abyssal-Schulterpanzerung mit mehrschichtigen Panzerplatten, 3 Dorsal-Spitzen & Energiekanälen | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarPrestigePedestal.fbx` | `BazaarPrestigePedestal` | `WorldBuilderService` / `DockTrophyService` | Prozedurales Bazaar-Prestige-Podest mit Stufensockel, 4 Gold-Eckpfeilern, Emitter-Schale & Cyan-Holo-Ring | ⏳ Batch-Import ausstehend (85/110) |
| `PitMagneticArcCoil.fbx` | `PitMagneticArcCoil` | `WorldBuilderService` / `PitRailgunService` | Magnetische Pit-Lichtbogenspule mit Oktogon-Sockel, 3 Kupfer-Induktionsspulen, Messing-Busbars & Cyan-Plasmakern | ⏳ Batch-Import ausstehend (85/110) |
| `DockScrapConveyorChute.fbx` | `DockScrapConveyorChute` | `WorldBuilderService` / `DockService` | Industrielle Schrott-Förder-Rutsche mit 4 Stützbeinen, 4 Rollen, Einlauftrichter & Amber-Warnleuchte | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarNeonSignBanner.fbx` | `BazaarNeonSignBanner` | `WorldBuilderService` | Zweipfosten-Bazaar-Leuchtschild mit Messing-Rahmen, Cyan/Gold-Neon-Elementen & Doppel-Spotlights | ⏳ Batch-Import ausstehend (85/110) |
| `ArenaSkyCraneBoom.fbx` | `ArenaSkyCraneBoom` | `WorldBuilderService` | Schwerer Arena-Himmelskran-Ausleger mit Oktogon-Sockel, Drehkranz, Gegengewicht, Hydraulikzylindern & Warnleuchte | ⏳ Batch-Import ausstehend (85/110) |
| `PitEmergencyJumpPad.fbx` | `PitEmergencyJumpPad` | `WorldBuilderService` | Industrielles Pit-Notfall-Sprungpad mit Oktogon-Sockel, Eckankern, Hydraulik-Kolben, Cyan-Kondensatorring & Status-Beacon | ⏳ Batch-Import ausstehend (85/110) |
| `HubMasterControlArch.fbx` | `HubMasterControlArch` | `WorldBuilderService` | Monumentaler Hub-Kontroll-Torbogen mit Doppel-Pfeilern, Kupfer-Kabeltrassen, Holo-Banner-Kern & Spotlights | ⏳ Batch-Import ausstehend (85/110) |
| `ScrapTitanApexTrophyCore.fbx` | `ScrapTitanApexTrophyCore` | `WorldBuilderService` / `DockTrophyService` | Schwebender Apex-Energiekern in vergoldetem Industrie-Käfig mit 4 Stabilisator-Finnen, Prisma-Kern & Cyan-Gold-Emissives | ⏳ Batch-Import ausstehend (85/110) |
| `PitEndgameCounterNode.fbx` | `PitEndgameCounterNode` | `WorldBuilderService` / `PitEndgameService` | Gepanzerter Pit-Endgame-Counter-Knoten mit Oktagon-Sockel, 4 Kühlrippen, Kupfer-Spule, Amber-Statusring & Cyan-Kern | ⏳ Batch-Import ausstehend (85/110) |
| `AbyssalVoidEmitter.fbx` | `AbyssalVoidEmitter` | `WorldBuilderService` / `TitanSpawnerService` | Industrieller Abyssal-Void-Emitter mit 3 Stützstreben, Fokus-Finnen, Doppel-Emitter-Ringen & Magenta-Void-Kern | ⏳ Batch-Import ausstehend (85/110) |
| `SolarFlarePylon.fbx` | `SolarFlarePylon` | `WorldBuilderService` / `TitanSpawnerService` | Schwerer Solar-Flare-Pylon mit Messing-Kühlrippen, Doppel-Solar-Spulen, Parabol-Krone & Solar-Gold-Plasmakern | ⏳ Batch-Import ausstehend (85/110) |
| `BossRushBeacon.fbx` | `BossRushBeacon` | `WorldBuilderService` / `BossRushService` | Industrieller Boss-Rush-Beacon mit gepanzertem Oktagon-Sockel, 3 leuchtenden Stage-Ringen, Stützrippen & Antennen-Spires | ⏳ Batch-Import ausstehend (85/110) |
| `PrestigeSeasonObelisk.fbx` | `PrestigeSeasonObelisk` | `WorldBuilderService` / `PrestigeSeasonService` | Monumentaler Prestige-Season-Obelisk mit Stufensockel, Gold-Messing-Rippen, Holo-Rahmen, Stage-Ringen & Apex-Spire | ⏳ Batch-Import ausstehend (85/110) |
| `ApexBossRushGate.fbx` | `ApexBossRushGate` | `WorldBuilderService` / `BossRushService` | Monumentales Apex-Boss-Rush-Portal mit Doppel-Pfeilern, Stützstreben, leuchtenden Holo-Rahmen & Top-Antennen-Spires | ⏳ Batch-Import ausstehend (85/110) |
| `PbrMaterialFoundry.fbx` | `PbrMaterialFoundry` | `WorldBuilderService` | Industrielle Cyber-Salvage-Schmelzstation mit Oktogon-Sockel, Schmelztiegel, Hydraulik-Presse, Kupfer-Kühlrippen & Holo-Konsole | ⏳ Batch-Import ausstehend (85/110) |
| `ArenaFloodlightGantry.fbx` | `ArenaFloodlightGantry` | `WorldBuilderService` | Überkopf-Arena-Flutlichtbrücke mit Doppel-Stützpfeilern, Knie-Streben, Kupfer-Kabeltrasse & 3 Scheinwerfer-Pods | ⏳ Batch-Import ausstehend (85/110) |
| `TitanSalvageCraneHook.fbx` | `TitanSalvageCraneHook` |
| `BazaarFlashDealKiosk.fbx` | `BazaarFlashDealKiosk` |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` | `DockService` / `WorldBuilderService` | Schwerer Titan-Bergungskranhaken auf Oktogon-Wiege mit Doppel-Seilscheiben, Sicherheitsfalle & Magnet-Klemmen | ⏳ Batch-Import ausstehend (85/110) |
| `ScrapTitanCenturyCore.fbx` | `ScrapTitanCenturyCore` | `WorldBuilderService` / `DockTrophyService` | Monumentaler Gold-Cyan Industrie-Reaktor-Obelisk (Milestone 100) mit Stufensockel, vertikalen Kühlrippen, Schutzringen & Leuchtkristall | ⏳ Batch-Import ausstehend (85/110) |
| `PitChainResonancePylon.fbx` | `PitChainResonancePylon` | `WorldBuilderService` / `PitChainService` | Industrieller Pit-Chain-Resonanz-Pylon mit Oktagon-Sockel, 4 Hazard-Ankern, 3 Messing-Induktionsspulen & Cyan-Resonanzkristall | ⏳ Batch-Import ausstehend (85/110) |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` | `WorldBuilderService` | Monumentaler Overhaul-50-Meilenstein-Torbogen mit Stufensockel, Hazard-Streben, Messing-Leitungen, Gold-Emblem & Beacon-Spires | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarFlashDealKiosk.fbx` | `BazaarFlashDealKiosk` | `WorldBuilderService` / `BazaarService` | Industrieller Bazaar-Flash-Deal-Kiosk mit Oktagon-Sockel, Front-Deal-Screen, Messing-Finnen, Marquee-Leuchtschild & Holo-Core | ⏳ Batch-Import ausstehend (85/110) |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` | `WorldBuilderService` / `DockTrophyService` | Monumentales Dock-Prestige-Trophäen-Podest mit Stufen-Oktagon, 4 Stützstreben, Gold-Plakette, Holo-Ring & Apex-Kristall | ⏳ Batch-Import ausstehend (85/110) |
| `PitWeatherSensorArray.fbx` | `PitWeatherSensorArray` | `WorldBuilderService` | Prozeduraler Pit-Wetter- und Atmosphären-Sensormast mit Anemometer, Barometer-Kuppel, Regen-Trichter & Telemetrie-Beacon | ⏳ Batch-Import ausstehend (85/110) |
| `CarbonAlloyChassisRack.fbx` | `CarbonAlloyChassisRack` | `WorldBuilderService` / `DockService` | Prozedurales Carbon-Alloy-Chassis-Lagerregal mit 4 Eckpfosten, Doppel-Gitterböden, Carbon-Panzerplatten & Status-LED-Leiste | ⏳ Batch-Import ausstehend (85/110) |
| `SolarEclipseDish.fbx` | `SolarEclipseDish` | `WorldBuilderService` | Prozeduraler Solar-Eclipse-Parabolspiegel auf Oktagon-Sockel mit Drehkranz, 3 Feed-Horn-Streben & Solar-Plasmakern | ⏳ Batch-Import ausstehend (85/110) |
| `BazaarMutationCodexWall.fbx` | `BazaarMutationCodexWall` | `WorldBuilderService` / `BazaarService` | Industrielle Bazaar-Mutations-Kodex-Wand mit Pfeilern, Messing-Leitungen, Holo-Display & Scanner-Konsole | ⏳ Batch-Import ausstehend (85/110) |
| `AbyssalMutationVat.fbx` | `AbyssalMutationVat` | `WorldBuilderService` / `TitanSpawnerService` | Gepanzertes Abyssal-Mutations-Zuchtgefäß mit Oktagon-Sockel, Glas-Zylinder, Käfig-Streben & Magenta-Mutagen-Kern | ⏳ Batch-Import ausstehend (85/110) |
| `ScrapTitanOverlordBanner.fbx` | `ScrapTitanOverlordBanner` | `WorldBuilderService` / `DockTrophyService` | Monumentales ScrapTitan-Overlord-Banner auf Oktagon-Podest mit Querstange, Wappen-Kern & Boden-Flutlichtern | ⏳ Batch-Import ausstehend (85/110) |

## Prioritized Studio Bulk-Import Checklist (82/107 ausstehend)

Alle `.fbx`-Dateien aus `assets/blender/exports/` per Drag-and-Drop in den Roblox Studio **Asset Manager / 3D Importer** ziehen und als `Model` unter **`ReplicatedStorage/Assets`** mit dem exakten Zielnamen (ohne `.fbx`) ablegen:

### Priority 1 — Hero Gameplay & Landmarks (O45/O46 + Endgame Titans) [26 Assets]
| `.fbx`-Datei (`assets/blender/exports/`) | Target `Model` in `ReplicatedStorage/Assets` |
| :--- | :--- |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` |
| `TitanLegArmor.fbx` | `TitanLegArmor` |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` |
| `TitanAbyssalPauldron.fbx` | `TitanAbyssalPauldron` |
| `TitanSolarCoreReactor.fbx` | `TitanSolarCoreReactor` |
| `TitanCoreExtractionPod.fbx` | `TitanCoreExtractionPod` |
| `BossRushBeacon.fbx` | `BossRushBeacon` |
| `ApexBossRushGate.fbx` | `ApexBossRushGate` |
| `PrestigeSeasonObelisk.fbx` | `PrestigeSeasonObelisk` |
| `PitEndgameCounterNode.fbx` | `PitEndgameCounterNode` |
| `AbyssalVoidEmitter.fbx` | `AbyssalVoidEmitter` |
| `SolarFlarePylon.fbx` | `SolarFlarePylon` |
| `ScrapTitanApexTrophyCore.fbx` | `ScrapTitanApexTrophyCore` |
| `ScrapTitanMonumentStatue.fbx` | `ScrapTitanMonumentStatue` |
| `HubMasterControlArch.fbx` | `HubMasterControlArch` |
| `HubFusionReactor.fbx` | `HubFusionReactor` |
| `HubForgeStation.fbx` | `HubForgeStation` |
| `TitanPitPedestal.fbx` | `TitanPitPedestal` |
| `PitRailgunTurret.fbx` | `PitRailgunTurret` |
| `OverchargeBreachCore.fbx` | `OverchargeBreachCore` |
| `ReactorOverheatCore.fbx` | `ReactorOverheatCore` |
| `ScrapTitanCenturyCore.fbx` | `ScrapTitanCenturyCore` |
| `PitChainResonancePylon.fbx` | `PitChainResonancePylon` |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` |

### Priority 2 — Cutters, Drones, Mobility & Interactive Stations [20 Assets]
> **Hinweis:** Alle 4 Cutter (`Cutter_T1_RustTorch`, `PlasmaCutterTool`, `Cutter_T3_LaserLance`, `Cutter_T5_AbyssalReaper`) sind bereits im Live-Inventar (`25/107`) importiert; für Hoverboards existiert kein separates `.fbx` in `assets/blender/exports/`.

| `.fbx`-Datei (`assets/blender/exports/`) | Target `Model` in `ReplicatedStorage/Assets` |
| :--- | :--- |
| `DockDroneLandingPad.fbx` | `DockDroneLandingPad` |
| `DockUpgradeWorkbench.fbx` | `DockUpgradeWorkbench` |
| `DockRepairGantry.fbx` | `DockRepairGantry` |
| `DockCraneGantry.fbx` | `DockCraneGantry` |
| `ScrapSmelterHopper.fbx` | `ScrapSmelterHopper` |
| `IndustrialJumpPad.fbx` | `IndustrialJumpPad` |
| `PitEmergencyJumpPad.fbx` | `PitEmergencyJumpPad` |
| `AerialBoosterRing.fbx` | `AerialBoosterRing` |
| `AerialComboBeacon.fbx` | `AerialComboBeacon` |
| `PitAerialRingPylon.fbx` | `PitAerialRingPylon` |
| `ZiplineAnchorRig.fbx` | `ZiplineAnchorRig` |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` |
| `StaggerResonanceNode.fbx` | `StaggerResonanceNode` |
| `RailgunOverchargeCoil.fbx` | `RailgunOverchargeCoil` |
| `PitRailgunCapacitorBank.fbx` | `PitRailgunCapacitorBank` |
| `PitMagneticArcCoil.fbx` | `PitMagneticArcCoil` |
| `TitanOverloadShieldGen.fbx` | `TitanOverloadShieldGen` |
| `HubContractTerminal.fbx` | `HubContractTerminal` |
| `BazaarContractTerminal.fbx` | `BazaarContractTerminal` |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` |

### Priority 3 — Arena, Dock & Bazaar Props [39 Assets]
| `.fbx`-Datei (`assets/blender/exports/`) | Target `Model` in `ReplicatedStorage/Assets` |
| :--- | :--- |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` |
| `TrophyAerialAce.fbx` | `TrophyAerialAce` |
| `BazaarGateArch.fbx` | `BazaarGateArch` |
| `BazaarHoloLeaderboard.fbx` | `BazaarHoloLeaderboard` |
| `BazaarPrestigePedestal.fbx` | `BazaarPrestigePedestal` |
| `BazaarNeonSignBanner.fbx` | `BazaarNeonSignBanner` |
| `HubHoloProjector.fbx` | `HubHoloProjector` |
| `TelemetryHoloProjector.fbx` | `TelemetryHoloProjector` |
| `ArenaTelemetryConsole.fbx` | `ArenaTelemetryConsole` |
| `ArenaStatusPylon.fbx` | `ArenaStatusPylon` |
| `ArenaFloodlightTower.fbx` | `ArenaFloodlightTower` |
| `ArenaSkyCraneBoom.fbx` | `ArenaSkyCraneBoom` |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` |
| `DockBridgeSpan.fbx` | `DockBridgeSpan` |
| `DockScrapConveyorChute.fbx` | `DockScrapConveyorChute` |
| `OverheadCableGantry.fbx` | `OverheadCableGantry` |
| `ScaffoldCatwalkTower.fbx` | `ScaffoldCatwalkTower` |
| `PitEntryRamp.fbx` | `PitEntryRamp` |
| `PitHazardBarrier.fbx` | `PitHazardBarrier` |
| `PitHazardSirenBeacon.fbx` | `PitHazardSirenBeacon` |
| `PitCoolingGrate.fbx` | `PitCoolingGrate` |
| `PitPowerConduit.fbx` | `PitPowerConduit` |
| `PitSteamPipeManifold.fbx` | `PitSteamPipeManifold` |
| `PitEmergencyCatwalkGate.fbx` | `PitEmergencyCatwalkGate` |
| `TitanDebrisCrusher.fbx` | `TitanDebrisCrusher` |
| `TitanCoolingTower.fbx` | `TitanCoolingTower` |
| `PbrMaterialFoundry.fbx` | `PbrMaterialFoundry` |
| `ArenaFloodlightGantry.fbx` | `ArenaFloodlightGantry` |
| `TitanSalvageCraneHook.fbx` | `TitanSalvageCraneHook` |
| `BazaarFlashDealKiosk.fbx` | `BazaarFlashDealKiosk` |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` |
| `PitWeatherSensorArray.fbx` | `PitWeatherSensorArray` |
| `CarbonAlloyChassisRack.fbx` | `CarbonAlloyChassisRack` |
| `SolarEclipseDish.fbx` | `SolarEclipseDish` |
| `BazaarMutationCodexWall.fbx` | `BazaarMutationCodexWall` |
| `AbyssalMutationVat.fbx` | `AbyssalMutationVat` |
| `ScrapTitanOverlordBanner.fbx` | `ScrapTitanOverlordBanner` |

## Studio-Import-Checkliste (Roblox 3D Importer)
1. **Ordner anlegen:** In `ReplicatedStorage` einen `Folder` namens **`Assets`** erstellen.
2. **Importieren:** `Avatar` / `3D Importer` nutzen, `Scale Unit = Studs` (oder `Meters` mit passender Größe, z. B. Cutter ca. `1.8` Studs lang, Titan-Kopf ca. `5.5` Studs breit).
3. **Ausrichtung:** Werkzeuge (`Cutter_*`, `PlasmaCutterTool`) entlang `-Z` nach vorne ausrichten; `Turret_StunLaser` & `BlackMarketBooth` entlang `-Z` nach vorne.
4. **Kollision & Anker:** Standardmäßig auf `Anchored = true`, `CanCollide = false` lassen (`AssetRegistry` setzt beim Spawnen `Anchored`/`CanCollide`/`Massless` automatisch passend zum Einsatzzweck).
5. **Exakt umbenennen:** Das importierte `Model` oder `MeshPart` exakt nach Spalte 2 benennen (keine `.fbx`-Endung).
