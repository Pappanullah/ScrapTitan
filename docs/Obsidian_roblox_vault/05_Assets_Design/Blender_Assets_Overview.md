---
tags: [asset, blender, design]
layer: assets
status: active
fbx_count: 119
imported_count: 25
pending_count: 97
---

# Blender Assets Overview

> **Exports Directory:** `assets/blender/exports/` | **Runtime Swapper:** [[AssetRegistry]] | **Dashboard:** [[00_Dashboard]]

## Pipeline Status

| Metric | Count |
| :--- | ---: |
| Total `.fbx` Files on Disk | **119** |
| Mapped in `docs/ASSET_IMPORT_MAP.md` | **122** |
| Imported into Roblox Studio | **25** |
| Pending Batch Import | **97** |

## Asset Import Table

| FBX File | ReplicatedStorage Name | Used By | Procedural Fallback | Studio Status |
| :--- | :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | [[TitanSpawnerService]] | Grauer Block-Kopf (`Head`) | ? Importiert (25/119) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | [[TitanSpawnerService]] | Block-Kopf + Fl�gelstreben | ? Importiert (25/119) |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | [[TitanSpawnerService]] | Block-Kopf + Abyssal-Spire | ? Importiert (25/119) |
| `TitanHeadChest.fbx` | `TitanHeadChest` | [[TitanSpawnerService]] | Fallback-Kopf falls Klassenspezifischer fehlt | ? Importiert (25/119) |
| `CoreStandard.fbx` | `CoreStandard` | [[TitanSpawnerService]] | Neon-Kugel-Kern (`MK1` / `MK2`) | ? Importiert (25/119) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | [[TitanSpawnerService]] | Neon-Kugel-Kern (`MK3`) | ? Importiert (25/119) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | [[ToolVisualService]] | Prozeduraler Tier-1 Rost-Brenner | ? Importiert (25/119) |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | [[ToolVisualService]] | Prozeduraler Tier-2/Tier-4 Cutter | ? Importiert (25/119) |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | [[ToolVisualService]] | Prozedurale Tier-3 Laser-Lanze | ? Importiert (25/119) |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | [[ToolVisualService]] | Prozeduraler Tier-5 Abyssal-Reaper | ? Importiert (25/119) |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | [[DockDefenseService]] | Prozedurale Turret-Basis + Laserlauf | ? Importiert (25/119) |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | [[DockDefenseService]] | Laser-Strahl ohne Pylon-Geh�use | ? Importiert (25/119) |
| `DockCraneBoom.fbx` | `DockCraneBoom` | [[DockService]] | Prozeduraler gelb-oranger Kran-Ausleger | ? Importiert (25/119) |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | [[DockService]] (optional) | `24�1.4�24` DiamondPlate-Plattform | ? Importiert (25/119) |
| `DockControlConsole.fbx` | `DockControlConsole` | [[DockService]] (optional) | Prozedurale Status-Tafel | ? Importiert (25/119) |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | [[WorldBuilderService]] | Prozedurale Hub-St�nde (`ToolSmith`, `Gadgets`) | ? Importiert (25/119) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | [[NpcHubService]] (optional) | Prozeduraler artikulierter H�ndler-Bot | ? Importiert (25/119) |
| `SmokestackTower.fbx` | `SmokestackTower` | [[WorldBuilderService]] | Prozeduraler �u�erer F�rderturm | ? Importiert (25/119) |
| `IndustrialFan.fbx` | `IndustrialFan` | [[WorldBuilderService]] (optional) | Prozedurales L�fterrad | ? Importiert (25/119) |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | [[WorldBuilderService]] (optional) | Prozedurale Rohrsegmente | ? Importiert (25/119) |
| `ZiplinePylon.fbx` | `ZiplinePylon` | [[WorldBuilderService]] (optional) | Prozeduraler Zipline-Mast | ? Importiert (25/119) |
| `ScrapPlate.fbx` | `ScrapPlate` | [[TitanSpawnerService]] (optional) | Metall-Platten-Drop | ? Importiert (25/119) |
| `ScrapCoil.fbx` | `ScrapCoil` | [[TitanSpawnerService]] (optional) | Spulen-Drop | ? Importiert (25/119) |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | [[TitanSpawnerService]] (optional) | Treibstofftank-Drop | ? Importiert (25/119) |
| `ScrapCrawler.fbx` | `ScrapCrawler` | [[CrawlerAiService]] (optional) | Prozeduraler Wrack-Crawler | ? Importiert (25/119) |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | [[TitanSpawnerService]] | Prozeduraler Torso-R�ckenrahmen (`BackSpine`) | ? Batch-Import ausstehend (94/119) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | [[TitanSpawnerService]] | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) | ? Batch-Import ausstehend (94/119) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | [[TitanSpawnerService]] | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) | ? Batch-Import ausstehend (94/119) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | [[TitanSpawnerService]] | Prozedurale zerst�rbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) | ? Batch-Import ausstehend (94/119) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | [[WorldBuilderService]] | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-R�hre & Plasmakern (`Booth_FusionReactor`) | ? Batch-Import ausstehend (94/119) |
| `HubForgeStation.fbx` | `HubForgeStation` | [[WorldBuilderService]] | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) | ? Batch-Import ausstehend (94/119) |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` | [[OverloadPhaseService]] | Gl�hendes 3� Overload-Hitzeventil an der Titan-Oberbrust (`OverloadHeatVent`) | ? Batch-Import ausstehend (94/119) |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` | [[WorldBuilderService]] | Prozeduraler Schwerlast-Dampfgeysir-D�senkragen + Neon-Druckring (`GeyserNozzleRing_1..4`) | ? Batch-Import ausstehend (94/119) |
| `HubHoloProjector.fbx` | `HubHoloProjector` | [[WorldBuilderService]] | Prozedurales Metall-Hologramm-Emitter-Pad (`HubHoloProjector_Forge` / `Gadgets` / `Fusion`) | ? Batch-Import ausstehend (94/119) |
| `HubContractTerminal.fbx` | `HubContractTerminal` | [[WorldBuilderService]] | Prozedurales Weekly-Contract-Terminal mit Dunkelstahl-Sockel & Dual-Face-Screen (`HubContractTerminal`) | ? Batch-Import ausstehend (94/119) |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` | [[WorldBuilderService]] | Prozeduraler Stativ-Mutator-Beacon mit leuchtendem Kristall-/Linsen-Emitter (`TitanMutatorBeacon_1..2`) | ? Batch-Import ausstehend (94/119) |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` | [[WorldBuilderService]] | Prozeduraler industrieller PA-Lautsprecherturm am Hub-Torbogen (`DockAudioSpeaker_1..2`) | ? Batch-Import ausstehend (94/119) |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` | [[DockTrophyService]] | Prozedurales Gold-Amber Zwillingskanonen-Monument (`Kanonen-Schl�chter`) | ? Batch-Import ausstehend (94/119) |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` | [[DockTrophyService]] | Prozedurales Orange-Cyan Hitzevent-Reaktor-Monument (`Overload-B�ndiger`) | ? Batch-Import ausstehend (94/119) |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` | [[DockTrophyService]] | Prozedurales Smaragd-Gold Bergungs-Emblem-Monument (`Bazaar-Kontraktor`) | ? Batch-Import ausstehend (94/119) |
| `IndustrialJumpPad.fbx` | `IndustrialJumpPad` | [[WorldBuilderService]] | Prozedurales Multi-Part Industrial Launch Pad mit Hydraulik-Zylindern & Cyan-Chevrons (`IndustrialJumpPad_1..4`) | ? Batch-Import ausstehend (94/119) |
| `AerialBoosterRing.fbx` | `AerialBoosterRing` | [[WorldBuilderService]] | Prozeduraler schwebender Achteck-Booster-Ring mit Cyan/Amber-Leitfinnen (`AerialBoosterRing_1..4`) | ? Batch-Import ausstehend (94/119) |
| `TrophyAerialAce.fbx` | `TrophyAerialAce` | [[DockTrophyService]] | Prozedurales gefl�geltes Gold-Cyan Luft-Chirurg-Monument (`Luft-Chirurg`) | ? Batch-Import ausstehend (94/119) |
| `ScaffoldCatwalkTower.fbx` | `ScaffoldCatwalkTower` | [[WorldBuilderService]] | Prozeduraler Industrie-Catwalk-Turm mit Kreuzstreben, Gel�ndern & Arbeitslicht (`Scaffold_1..4`) | ? Batch-Import ausstehend (94/119) |
| `ZiplineAnchorRig.fbx` | `ZiplineAnchorRig` | [[WorldBuilderService]] | Prozeduraler Zipline-Ankermast mit Spannstreben & Cyan-Leitpfeilen (`ZiplineStart_1..4` / `ZiplineEnd_1..4`) | ? Batch-Import ausstehend (94/119) |
| `AerialComboBeacon.fbx` | `AerialComboBeacon` | [[WorldBuilderService]] | Prozeduraler Aerial-Combo-Beacon �ber den Booster-Ringen (`AerialBoosterRing_1..4`) | ? Batch-Import ausstehend (94/119) |
| `DockCraneGantry.fbx` | `DockCraneGantry` | [[DockService]] | Prozeduraler Industrial Gantry Crane mit A-Frame-Beinen, Fachwerk-Br�cke, Laufkatze & Warnleuchte (`DockCraneGantry`) | ? Batch-Import ausstehend (94/119) |
| `ScrapSmelterHopper.fbx` | `ScrapSmelterHopper` | [[DockService]] | Prozeduraler Scrap Smelter Hopper mit 4 Trichterw�nden, gl�hendem Schmelzbett & Hazard-Rand (`ScrapSmelterHopper`) | ? Batch-Import ausstehend (94/119) |
| `OverchargeBreachCore.fbx` | `OverchargeBreachCore` | [[WorldBuilderService]] | Optionaler zentraler Overcharge-Breach-Kern �ber dem Pit-Kern (`Vector3.new(0, 4, 0)`) | ? Batch-Import ausstehend (94/119) |
| `PitRailgunTurret.fbx` | `PitRailgunTurret` | [[PitRailgunService]] | Prozeduraler Heavy Pit Railgun Turret mit Drehkranz, Doppel-K�hlrippen-Lauf & Cyan-Kondensator-Ringen (`PitRailgun_West` / `PitRailgun_East`) | ? Batch-Import ausstehend (94/119) |
| `PitHazardBarrier.fbx` | `PitHazardBarrier` | [[WorldBuilderService]] | Prozedurale mehrteilige Industrial Hazard Barrier mit Stahl-Rammpollern, Warnstreifen-Tr�gern & Warn-Beacons (`PitHazardBarrier_1..16`) | ? Batch-Import ausstehend (94/119) |
| `StaggerResonanceNode.fbx` | `StaggerResonanceNode` | [[WorldBuilderService]] | Prozeduraler Pit-Kardinal-Resonanzpunkt-Pylon mit Neon-Resonanzkern & SurfaceGui (`StaggerResonanceNode_1..4`) | ? Batch-Import ausstehend (94/119) |
| `TitanPitPedestal.fbx` | `TitanPitPedestal` | [[WorldBuilderService]] | Prozedurales achteckiges Stahl-Reaktor-Podest mit erh�htem Kragen & gl�hendem Energie-Ring (`TitanPitPedestal`) | ? Batch-Import ausstehend (94/119) |
| `PitCoolingGrate.fbx` | `PitCoolingGrate` | [[WorldBuilderService]] | Prozeduraler eingelassener Plasma-/K�hlkanal mit Stahl-Laufgitter (`PitCoolingGrate_1..4`) | ? Batch-Import ausstehend (94/119) |
| `RailgunOverchargeCoil.fbx` | `RailgunOverchargeCoil` | [[PitRailgunService]] | Prozedurale Railgun-Overcharge-Kondensatorspule (`RailgunOverchargeCoil`) | ? Batch-Import ausstehend (94/119) |
| `PitPowerConduit.fbx` | `PitPowerConduit` | [[WorldBuilderService]] | Prozedurales vertikales Stahl-Rohrb�ndel mit Halteklammern & Neon-Energie-Segmenten (`PitPowerConduit_1..8`) | ? Batch-Import ausstehend (94/119) |
| `ArenaFloodlightTower.fbx` | `ArenaFloodlightTower` | [[WorldBuilderService]] | Prozeduraler Stahl-Gittermast mit schr�gem Scheinwerfergeh�use & warm-wei�em SpotLight (`ArenaFloodlightTower_1..4`) | ? Batch-Import ausstehend (94/119) |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` | [[WorldBuilderService]] | Optionaler zentraler Overheat-Reaktorkern unter dem Podest (`TitanPitPedestal`) | ? Batch-Import ausstehend (94/119) |
| `BazaarGateArch.fbx` | `BazaarGateArch` | [[WorldBuilderService]] | Prozeduraler Industrial-Bazaar-Torbogen mit X-Streben, Kabeltrassen, Amber-Portalleuchten & `SurfaceGui` (`BazaarGateArch`) | ? Batch-Import ausstehend (94/119) |
| `PitEntryRamp.fbx` | `PitEntryRamp` | [[WorldBuilderService]] | Prozedurale Pit-Zugangsrampe mit geriffeltem Stahl-Laufsteg, Warn-Leitplanken & Cyan-Leitstreifen (`PitEntryRamp_1..4`) | ? Batch-Import ausstehend (94/119) |
| `ArenaStatusPylon.fbx` | `ArenaStatusPylon` | [[WorldBuilderService]] | Prozeduraler Arena-Status-Pylon mit schr�gem `SurfaceGui`-Display & Cyan-Gold-Signalspitze (`ArenaStatusPylon_1..2`) | ? Batch-Import ausstehend (94/119) |
| `DockBridgeSpan.fbx` | `DockBridgeSpan` | [[WorldBuilderService]] | Prozedurale Schwerlast-Verbindungsbr�cke mit Stahl-Deckplatten, Fachwerk-Gel�nder & St�tztr�gern (`DockBridgeSpan_1..4`) | ? Batch-Import ausstehend (94/119) |
| `OverheadCableGantry.fbx` | `OverheadCableGantry` | [[WorldBuilderService]] | Prozedurale �berkopf-Kabelbr�cke mit Stahl-Tr�gerbogen, Energiekabeln & Amber-Positionsleuchten (`OverheadCableGantry_1..4`) | ? Batch-Import ausstehend (94/119) |
| `ArenaTelemetryConsole.fbx` | `ArenaTelemetryConsole` | [[WorldBuilderService]] | Prozedurales schr�ges Industrie-Diagnosepult am Bazaar-Eingang mit `SurfaceGui` (`ArenaTelemetryConsole`) | ? Batch-Import ausstehend (94/119) |
| `TelemetryHoloProjector.fbx` | `TelemetryHoloProjector` | [[WorldBuilderService]] | Prozeduraler Telemetrie-Holo-Projektor mit Oktagon-Sockel, Messing-Finnen & Cyan-Holo-Linse | ? Batch-Import ausstehend (94/119) |
| `PitRailgunCapacitorBank.fbx` | `PitRailgunCapacitorBank` | [[PitRailgunService]] / [[WorldBuilderService]] | Prozedurale 6-Zellen-Railgun-Kondensatorbank mit Messing-Busbar & Cyan-Lichtbogenkern | ? Batch-Import ausstehend (94/119) |
| `DockRepairGantry.fbx` | `DockRepairGantry` | [[DockService]] / [[WorldBuilderService]] | Prozeduraler Schwerlast-Reparatur-Portalkran mit Laufkatze, Doppel-Schwei�armen & Cyan-Arbeitslicht | ? Batch-Import ausstehend (94/119) |
| `TitanCoreExtractionPod.fbx` | `TitanCoreExtractionPod` | [[WorldBuilderService]] / [[TitanSpawnerService]] | Prozedurales oktagonales Titan-Kern-Extraktionspod mit Hydraulikf��en, Messing-Klammern & Cyan-Plasmakern | ? Batch-Import ausstehend (94/119) |
| `PitAerialRingPylon.fbx` | `PitAerialRingPylon` | [[WorldBuilderService]] | Prozeduraler Pit-Booster-Ring-Pylon mit Auslegerarm, Achteck-Stahlring & Cyan-Emissive-Leitring | ? Batch-Import ausstehend (94/119) |
| `BazaarContractTerminal.fbx` | `BazaarContractTerminal` | [[WorldBuilderService]] | Prozedurales Bazaar-Vertragsterminal mit Doppelpfosten-Chassis, Scanner-Pad & Cyan-Holo-Display | ? Batch-Import ausstehend (94/119) |
| `TitanOverloadShieldGen.fbx` | `TitanOverloadShieldGen` | [[WorldBuilderService]] / [[OverloadPhaseService]] | Gepanzerter 3-Bein-Schildgenerator-Pylon mit Energie-Spule & Cyan-Emissive-Kern | ? Batch-Import ausstehend (94/119) |
| `DockUpgradeWorkbench.fbx` | `DockUpgradeWorkbench` | [[WorldBuilderService]] / [[DockService]] | Industrie-Werkbank mit Schraubstock, Werkzeug-Rack & Amber-Arbeitsleuchte | ? Batch-Import ausstehend (94/119) |
| `PitHazardSirenBeacon.fbx` | `PitHazardSirenBeacon` | [[WorldBuilderService]] | Drehbare Gefahren-Rundumsirene auf Stahlsockel mit Schutzgitter & Warn-Linse | ? Batch-Import ausstehend (94/119) |
| `BazaarHoloLeaderboard.fbx` | `BazaarHoloLeaderboard` | [[WorldBuilderService]] | Monumentaler Industrie-Hologramm-Rahmen mit seitlichen K�hlrippen & Gold-Cyan-Akzenten | ? Batch-Import ausstehend (94/119) |
| `PitSteamPipeManifold.fbx` | `PitSteamPipeManifold` | [[WorldBuilderService]] | Hochdruck-Dampfrohr-Verteiler mit 3 Druckventilen, Manometer & Messing-Flanschen | ? Batch-Import ausstehend (94/119) |
| `TitanDebrisCrusher.fbx` | `TitanDebrisCrusher` | [[WorldBuilderService]] | Hydraulische Schrott-Presse mit Pressstempel, Schutzb�gel & Warnstreifen | ? Batch-Import ausstehend (94/119) |
| `TitanCoolingTower.fbx` | `TitanCoolingTower` | [[WorldBuilderService]] | Segmentierter Industrie-K�hlturm mit St�tzstreben, Abluft-Ring & Warn-Beacons | ? Batch-Import ausstehend (94/119) |
| `DockDroneLandingPad.fbx` | `DockDroneLandingPad` | [[WorldBuilderService]] / [[DockService]] | Oktogonale Drohnen-Landeplattform mit LED-Leitmarkierungen & Ladekontakten | ? Batch-Import ausstehend (94/119) |
| `PitEmergencyCatwalkGate.fbx` | `PitEmergencyCatwalkGate` | [[WorldBuilderService]] | Sicherheits-Schleusentor f�r Pit-Catwalks mit Hydraulik-Rahmen & Warnleiste | ? Batch-Import ausstehend (94/119) |
| `ScrapTitanMonumentStatue.fbx` | `ScrapTitanMonumentStatue` | [[WorldBuilderService]] / [[DockTrophyService]] | Monumentale Titan-Troph�en-Statue auf achteckigem Sockel mit gekreuztem Plasma-Cutter, gepanzertem Torso, Schulterkanonen-Silhouette & Gold-Cyan-Meilenstein-Plakette | ? Batch-Import ausstehend (94/119) |
| `TitanSolarCoreReactor.fbx` | `TitanSolarCoreReactor` | [[WorldBuilderService]] / [[TitanSpawnerService]] | Prozeduraler Solar-Kern-Reaktor mit Oktogon-Sockel, Plasma-Kern, Doppel-Gyro-Ringen & Messing-K�hlrippen | ? Batch-Import ausstehend (94/119) |
| `TitanAbyssalPauldron.fbx` | `TitanAbyssalPauldron` | [[TitanSpawnerService]] | Prozedurale Abyssal-Schulterpanzerung mit mehrschichtigen Panzerplatten, 3 Dorsal-Spitzen & Energiekan�len | ? Batch-Import ausstehend (94/119) |
| `BazaarPrestigePedestal.fbx` | `BazaarPrestigePedestal` | [[WorldBuilderService]] / [[DockTrophyService]] | Prozedurales Bazaar-Prestige-Podest mit Stufensockel, 4 Gold-Eckpfeilern, Emitter-Schale & Cyan-Holo-Ring | ? Batch-Import ausstehend (94/119) |
| `PitMagneticArcCoil.fbx` | `PitMagneticArcCoil` | [[WorldBuilderService]] / [[PitRailgunService]] | Magnetische Pit-Lichtbogenspule mit Oktogon-Sockel, 3 Kupfer-Induktionsspulen, Messing-Busbars & Cyan-Plasmakern | ? Batch-Import ausstehend (94/119) |
| `DockScrapConveyorChute.fbx` | `DockScrapConveyorChute` | [[WorldBuilderService]] / [[DockService]] | Industrielle Schrott-F�rder-Rutsche mit 4 St�tzbeinen, 4 Rollen, Einlauftrichter & Amber-Warnleuchte | ? Batch-Import ausstehend (94/119) |
| `BazaarNeonSignBanner.fbx` | `BazaarNeonSignBanner` | [[WorldBuilderService]] | Zweipfosten-Bazaar-Leuchtschild mit Messing-Rahmen, Cyan/Gold-Neon-Elementen & Doppel-Spotlights | ? Batch-Import ausstehend (94/119) |
| `ArenaSkyCraneBoom.fbx` | `ArenaSkyCraneBoom` | [[WorldBuilderService]] | Schwerer Arena-Himmelskran-Ausleger mit Oktogon-Sockel, Drehkranz, Gegengewicht, Hydraulikzylindern & Warnleuchte | ? Batch-Import ausstehend (94/119) |
| `PitEmergencyJumpPad.fbx` | `PitEmergencyJumpPad` | [[WorldBuilderService]] | Industrielles Pit-Notfall-Sprungpad mit Oktogon-Sockel, Eckankern, Hydraulik-Kolben, Cyan-Kondensatorring & Status-Beacon | ? Batch-Import ausstehend (94/119) |
| `HubMasterControlArch.fbx` | `HubMasterControlArch` | [[WorldBuilderService]] | Monumentaler Hub-Kontroll-Torbogen mit Doppel-Pfeilern, Kupfer-Kabeltrassen, Holo-Banner-Kern & Spotlights | ? Batch-Import ausstehend (94/119) |
| `ScrapTitanApexTrophyCore.fbx` | `ScrapTitanApexTrophyCore` | [[WorldBuilderService]] / [[DockTrophyService]] | Schwebender Apex-Energiekern in vergoldetem Industrie-K�fig mit 4 Stabilisator-Finnen, Prisma-Kern & Cyan-Gold-Emissives | ? Batch-Import ausstehend (94/119) |
| `PitEndgameCounterNode.fbx` | `PitEndgameCounterNode` | [[WorldBuilderService]] / `PitEndgameService` | Gepanzerter Pit-Endgame-Counter-Knoten mit Oktagon-Sockel, 4 K�hlrippen, Kupfer-Spule, Amber-Statusring & Cyan-Kern | ? Batch-Import ausstehend (94/119) |
| `AbyssalVoidEmitter.fbx` | `AbyssalVoidEmitter` | [[WorldBuilderService]] / [[TitanSpawnerService]] | Industrieller Abyssal-Void-Emitter mit 3 St�tzstreben, Fokus-Finnen, Doppel-Emitter-Ringen & Magenta-Void-Kern | ? Batch-Import ausstehend (94/119) |
| `SolarFlarePylon.fbx` | `SolarFlarePylon` | [[WorldBuilderService]] / [[TitanSpawnerService]] | Schwerer Solar-Flare-Pylon mit Messing-K�hlrippen, Doppel-Solar-Spulen, Parabol-Krone & Solar-Gold-Plasmakern | ? Batch-Import ausstehend (94/119) |
| `BossRushBeacon.fbx` | `BossRushBeacon` | [[WorldBuilderService]] / [[BossRushService]] | Industrieller Boss-Rush-Beacon mit gepanzertem Oktagon-Sockel, 3 leuchtenden Stage-Ringen, St�tzrippen & Antennen-Spires | ? Batch-Import ausstehend (94/119) |
| `PrestigeSeasonObelisk.fbx` | `PrestigeSeasonObelisk` | [[WorldBuilderService]] / `PrestigeSeasonService` | Monumentaler Prestige-Season-Obelisk mit Stufensockel, Gold-Messing-Rippen, Holo-Rahmen, Stage-Ringen & Apex-Spire | ? Batch-Import ausstehend (94/119) |
| `ApexBossRushGate.fbx` | `ApexBossRushGate` | [[WorldBuilderService]] / [[BossRushService]] | Monumentales Apex-Boss-Rush-Portal mit Doppel-Pfeilern, St�tzstreben, leuchtenden Holo-Rahmen & Top-Antennen-Spires | ? Batch-Import ausstehend (94/119) |
| `PbrMaterialFoundry.fbx` | `PbrMaterialFoundry` | [[WorldBuilderService]] | Industrielle Cyber-Salvage-Schmelzstation mit Oktogon-Sockel, Schmelztiegel, Hydraulik-Presse, Kupfer-K�hlrippen & Holo-Konsole | ? Batch-Import ausstehend (94/119) |
| `ArenaFloodlightGantry.fbx` | `ArenaFloodlightGantry` | [[WorldBuilderService]] | �berkopf-Arena-Flutlichtbr�cke mit Doppel-St�tzpfeilern, Knie-Streben, Kupfer-Kabeltrasse & 3 Scheinwerfer-Pods | ? Batch-Import ausstehend (94/119) |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` | [[DockService]] / [[WorldBuilderService]] | Schwerer Titan-Bergungskranhaken auf Oktogon-Wiege mit Doppel-Seilscheiben, Sicherheitsfalle & Magnet-Klemmen | ? Batch-Import ausstehend (94/119) |
| `ScrapTitanCenturyCore.fbx` | `ScrapTitanCenturyCore` | [[WorldBuilderService]] / [[DockTrophyService]] | Monumentaler Gold-Cyan Industrie-Reaktor-Obelisk (Milestone 100) mit Stufensockel, vertikalen K�hlrippen, Schutzringen & Leuchtkristall | ? Batch-Import ausstehend (94/119) |
| `PitChainResonancePylon.fbx` | `PitChainResonancePylon` | [[WorldBuilderService]] / `PitChainService` | Industrieller Pit-Chain-Resonanz-Pylon mit Oktagon-Sockel, 4 Hazard-Ankern, 3 Messing-Induktionsspulen & Cyan-Resonanzkristall | ? Batch-Import ausstehend (94/119) |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` | [[WorldBuilderService]] | Monumentaler Overhaul-50-Meilenstein-Torbogen mit Stufensockel, Hazard-Streben, Messing-Leitungen, Gold-Emblem & Beacon-Spires | ? Batch-Import ausstehend (94/119) |
| `BazaarFlashDealKiosk.fbx` | `BazaarFlashDealKiosk` | [[WorldBuilderService]] / `BazaarService` | Industrieller Bazaar-Flash-Deal-Kiosk mit Oktagon-Sockel, Front-Deal-Screen, Messing-Finnen, Marquee-Leuchtschild & Holo-Core | ? Batch-Import ausstehend (94/119) |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` | [[WorldBuilderService]] / [[DockTrophyService]] | Monumentales Dock-Prestige-Troph�en-Podest mit Stufen-Oktagon, 4 St�tzstreben, Gold-Plakette, Holo-Ring & Apex-Kristall | ? Batch-Import ausstehend (94/119) |
| `PitWeatherSensorArray.fbx` | `PitWeatherSensorArray` | [[WorldBuilderService]] | Prozeduraler Pit-Wetter- und Atmosph�ren-Sensormast mit Anemometer, Barometer-Kuppel, Regen-Trichter & Telemetrie-Beacon | ? Batch-Import ausstehend (94/119) |
| `CarbonAlloyChassisRack.fbx` | `CarbonAlloyChassisRack` | [[WorldBuilderService]] / [[DockService]] | Prozedurales Carbon-Alloy-Chassis-Lagerregal mit 4 Eckpfosten, Doppel-Gitterb�den, Carbon-Panzerplatten & Status-LED-Leiste | ? Batch-Import ausstehend (94/119) |
| `SolarEclipseDish.fbx` | `SolarEclipseDish` | [[WorldBuilderService]] | Prozeduraler Solar-Eclipse-Parabolspiegel auf Oktagon-Sockel mit Drehkranz, 3 Feed-Horn-Streben & Solar-Plasmakern | ? Batch-Import ausstehend (94/119) |
| `BazaarMutationCodexWall.fbx` | `BazaarMutationCodexWall` | [[WorldBuilderService]] / `BazaarService` | Industrielle Bazaar-Mutations-Kodex-Wand mit Pfeilern, Messing-Leitungen, Holo-Display & Scanner-Konsole | ? Batch-Import ausstehend (94/119) |
| `AbyssalMutationVat.fbx` | `AbyssalMutationVat` | [[WorldBuilderService]] / [[TitanSpawnerService]] | Gepanzertes Abyssal-Mutations-Zuchtgef�� mit Oktagon-Sockel, Glas-Zylinder, K�fig-Streben & Magenta-Mutagen-Kern | ? Batch-Import ausstehend (94/119) |
| `AbyssalTitanRibArch.fbx` | `AbyssalTitanRibArch` | [[WorldBuilderService]] / [[DockTrophyService]] | Monumentales ScrapTitan-Overlord-Banner auf Oktagon-Podest mit Querstange, Wappen-Kern & Boden-Flutlichtern | ? Batch-Import ausstehend (94/119) |
| `RustCanyonMechHand.fbx` | `RustCanyonMechHand` | [[WorldBuilderService]] | Industrielle verrostete Mech-Titan-Hand auf Oktogon-Sockel mit Hydraulikkolben, artikulierten Fingern & Kabeln | ? Batch-Import ausstehend (94/119) |
| `MoltenFoundryCrucible.fbx` | `MoltenFoundryCrucible` | [[WorldBuilderService]] | Schwerer Schmelztiegel auf A-Frame-Ger�st mit Schlacke-Ausgussrinnen, Hebeketten & gl�hendem Schmelzbad | ? Batch-Import ausstehend (94/119) |
| `AbyssalTitanRibArch.fbx` | `AbyssalTitanRibArch` | [[WorldBuilderService]] | Monumentaler Abyssal-Titan-Rippenbogen mit 3 geschwungenen Rippenpaaren, Wirbels�ulengrat & Void-Kristallen | ? Batch-Import ausstehend (94/119) |
| `TitanRebuildBayGantry.fbx` | `TitanRebuildBayGantry` | [[WorldBuilderService]] / [[DockService]] | Schwerer Titan-Rebuild-Bay-Portalkran mit Oktogon-Deck, Zwillingspfeilern, Hydraulik-Greifer & Holo-Scan-Ring | ? Batch-Import ausstehend (94/119) |
| `ReactorPlasmaTurbine.fbx` | `ReactorPlasmaTurbine` | [[WorldBuilderService]] | Industrielle Plasma-Turbine mit Stator-Druckgeh�use, Ansaugtrichter, Magnetspulen & Cyan-Plasmakern | ? Batch-Import ausstehend (94/119) |
| `ZonePortalArchway.fbx` | `ZonePortalArchway` | [[WorldBuilderService]] | Monumentaler Zonen-Portal-Torbogen mit Oktogon-Sockeln, gepanzerten Pylonen, Cyan-Leitschienen & Keystone-Emblem | ? Batch-Import ausstehend (94/119) |
| `ApexExoPackUnit.fbx` | `ApexExoPackUnit` | `PlayerVisualService` / [[WorldBuilderService]] | Gepanzertes Cyber-Salvage Exo-Pack mit zentralem Cyan-Plasmakern, Doppel-Schubd�sen & Messing-Stabilisatoren | ? Batch-Import ausstehend (94/119) |
| `ColossusBossWeakpointCore.fbx` | `ColossusBossWeakpointCore` | [[TitanSpawnerService]] | Exponierter Colossus-Boss-Weakpoint-Kern mit Doppel-Gyro-Ringen, 4 Panzerklauen & Crimson-Plasmakern | ? Batch-Import ausstehend (94/119) |
| `HangarShowcaseTerminal.fbx` | `HangarShowcaseTerminal` | [[DockVisualProgressionService]] / [[WorldBuilderService]] | Industrielles Hangar-Showcase-Terminal auf Oktogon-Podest mit Holo-Display, Bedienpult & Spotlights | ? Batch-Import ausstehend (94/119) |
| `ReactorOverheatCore.fbx` | `ReactorOverheatCore` | Unmapped | Procedural | Pending Import |
| `ScrapTitanOverlordBanner.fbx` | `ScrapTitanOverlordBanner` | Unmapped | Procedural | Pending Import |
| `TitanSalvageCraneHook.fbx` | `TitanSalvageCraneHook` | Unmapped | Procedural | Pending Import |

## Related Systems

- [[AssetRegistry]] — Runtime model swapper with seamless procedural fallback
- [[TitanSpawnerService]] — Titan heads, armor, cannons, cores, and scrap drops
- [[WorldBuilderService]] — Industrial Bazaar hub stations, holo projectors, and canyon props
- [[ToolVisualService]] — Tier 1–5 plasma cutter meshes
- [[DockService]] & [[DockDefenseService]] — Player dock structures and laser turrets
- [[Figma_Design_System]] — UI/UX counterpart

