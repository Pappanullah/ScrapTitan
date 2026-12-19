# SCRAP TITAN � Blender Asset Import Map

Alle exportierten `.fbx`-Dateien liegen unter `assets/blender/exports/`.  
Sobald ein Modell in Roblox Studio unter **`ReplicatedStorage.Assets`** mit dem exakten Namen aus dieser Tabelle liegt, ersetzt [`AssetRegistry.luau`](../src/shared/config/AssetRegistry.luau) automatisch die prozedurale Geometrie. Fehlt ein Asset, greift das Spiel nahtlos auf das prozedurale Modell zur�ck.

**Studio-Import-Fortschritt:** `? Importiert (25/122)` � `? Batch-Import ausstehend (97/122)`  
**Verifiziertes Live-Inventar (`ReplicatedStorage/Assets`, 25/119):** `AcidPipeSegment`, `BlackMarketBooth`, `CoreAbyssal`, `CoreStandard`, `Cutter_T1_RustTorch`, `Cutter_T3_LaserLance`, `Cutter_T5_AbyssalReaper`, `DockControlConsole`, `DockCraneBoom`, `IndustrialFan`, `MarketNpcBot`, `PlasmaCutterTool`, `PlayerDockPlatform`, `ScrapCoil`, `ScrapCrawler`, `ScrapFuelPod`, `ScrapPlate`, `SmokestackTower`, `TitanHeadChest`, `TitanHead_MK1_Krake`, `TitanHead_MK2_Engel`, `TitanHead_MK3_Abyssal`, `Turret_StunLaser`, `Turret_TripLaserPylon`, `ZiplinePylon`.

## 1:1 Mapping-Tabelle (131 `.fbx`-Dateien)

| `.fbx`-Datei (`assets/blender/exports/`) | Name unter `ReplicatedStorage.Assets` | Verwendet von | Prozeduraler Fallback | Studio-Import-Status |
| :--- | :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | `TitanSpawnerService` | Grauer Block-Kopf (`Head`) | ? Importiert (25/122) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | `TitanSpawnerService` | Block-Kopf + Fl�gelstreben | ? Importiert (25/122) |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | `TitanSpawnerService` | Block-Kopf + Abyssal-Spire | ? Importiert (25/122) |
| `TitanHeadChest.fbx` | `TitanHeadChest` | `TitanSpawnerService` | Fallback-Kopf falls Klassenspezifischer fehlt | ? Importiert (25/122) |
| `CoreStandard.fbx` | `CoreStandard` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK1` / `MK2`) | ? Importiert (25/122) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | `TitanSpawnerService` | Neon-Kugel-Kern (`MK3`) | ? Importiert (25/122) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | `ToolVisualService` | Prozeduraler Tier-1 Rost-Brenner | ? Importiert (25/122) |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | `ToolVisualService` | Prozeduraler Tier-2/Tier-4 Cutter | ? Importiert (25/122) |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | `ToolVisualService` | Prozedurale Tier-3 Laser-Lanze | ? Importiert (25/122) |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | `ToolVisualService` | Prozeduraler Tier-5 Abyssal-Reaper | ? Importiert (25/122) |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | `DockDefenseService` | Prozedurale Turret-Basis + Laserlauf | ? Importiert (25/122) |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | `DockDefenseService` | Laser-Strahl ohne Pylon-Geh�use | ? Importiert (25/122) |
| `DockCraneBoom.fbx` | `DockCraneBoom` | `DockService` | Prozeduraler gelb-oranger Kran-Ausleger | ? Importiert (25/122) |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | `DockService` (optional) | `24�1.4�24` DiamondPlate-Plattform | ? Importiert (25/122) |
| `DockControlConsole.fbx` | `DockControlConsole` | `DockService` (optional) | Prozedurale Status-Tafel | ? Importiert (25/122) |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | `WorldBuilderService` | Prozedurale Hub-St�nde (`ToolSmith`, `Gadgets`) | ? Importiert (25/122) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | `NpcHubService` (optional) | Prozeduraler artikulierter H�ndler-Bot | ? Importiert (25/122) |
| `SmokestackTower.fbx` | `SmokestackTower` | `WorldBuilderService` | Prozeduraler �u�erer F�rderturm | ? Importiert (25/122) |
| `IndustrialFan.fbx` | `IndustrialFan` | `WorldBuilderService` (optional) | Prozedurales L�fterrad | ? Importiert (25/122) |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | `WorldBuilderService` (optional) | Prozedurale Rohrsegmente | ? Importiert (25/122) |
| `ZiplinePylon.fbx` | `ZiplinePylon` | `WorldBuilderService` (optional) | Prozeduraler Zipline-Mast | ? Importiert (25/122) |
| `ScrapPlate.fbx` | `ScrapPlate` | `TitanSpawnerService` (optional) | Metall-Platten-Drop | ? Importiert (25/122) |
| `ScrapCoil.fbx` | `ScrapCoil` | `TitanSpawnerService` (optional) | Spulen-Drop | ? Importiert (25/122) |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | `TitanSpawnerService` (optional) | Treibstofftank-Drop | ? Importiert (25/122) |
| `ScrapCrawler.fbx` | `ScrapCrawler` | `CrawlerAiService` (optional) | Prozeduraler Wrack-Crawler | ? Importiert (25/122) |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | `TitanSpawnerService` | Prozeduraler Torso-R�ckenrahmen (`BackSpine`) | ? Batch-Import ausstehend (97/122) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | `TitanSpawnerService` | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) | ? Batch-Import ausstehend (97/122) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | `TitanSpawnerService` | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) | ? Batch-Import ausstehend (97/122) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | `TitanSpawnerService` | Prozedurale zerst�rbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) | ? Batch-Import ausstehend (97/122) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | `WorldBuilderService` | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-R�hre & Plasmakern (`Booth_FusionReactor`) | ? Batch-Import ausstehend (97/122) |
| `HubForgeStation.fbx` | `HubForgeStation` | `WorldBuilderService` | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) | ? Batch-Import ausstehend (97/122) |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` | `OverloadPhaseService` | Gl�hendes 3� Overload-Hitzeventil an der Titan-Oberbrust (`OverloadHeatVent`) | ? Batch-Import ausstehend (97/122) |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` | `WorldBuilderService` | Prozeduraler Schwerlast-Dampfgeysir-D�senkragen + Neon-Druckring (`GeyserNozzleRing_1..4`) | ? Batch-Import ausstehend (97/122) |
| `HubHoloProjector.fbx` | `HubHoloProjector` | `WorldBuilderService` | Prozedurales Metall-Hologramm-Emitter-Pad (`HubHoloProjector_Forge` / `Gadgets` / `Fusion`) | ? Batch-Import ausstehend (97/122) |
| `HubContractTerminal.fbx` | `HubContractTerminal` | `WorldBuilderService` | Prozedurales Weekly-Contract-Terminal mit Dunkelstahl-Sockel & Dual-Face-Screen (`HubContractTerminal`) | ? Batch-Import ausstehend (97/122) |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` | `WorldBuilderService` | Prozeduraler Stativ-Mutator-Beacon mit leuchtendem Kristall-/Linsen-Emitter (`TitanMutatorBeacon_1..2`) | ? Batch-Import ausstehend (97/122) |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` | `WorldBuilderService` | Prozeduraler industrieller PA-Lautsprecherturm am Hub-Torbogen (`DockAudioSpeaker_1..2`) | ? Batch-Import ausstehend (97/122) |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` | `DockTrophyService` | Prozedurales Gold-Amber Zwillingskanonen-Monument (`Kanonen-Schl�chter`) | ? Batch-Import ausstehend (97/122) |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` | `DockTrophyService` | Prozedurales Orange-Cyan Hitzevent-Reaktor-Monument (`Overload-B�ndiger`) | ? Batch-Import ausstehend (97/122) |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` | `DockTrophyService` | Prozedurales Smaragd-Gold Bergungs-Emblem-Monument (`Bazaar-Kontraktor`) | ? Batch-Import ausstehend (97/122) |
| `IndustrialJumpPad.fbx` | `IndustrialJumpPad` | `WorldBuilderService` | Prozedurales Multi-Part Industrial Launch Pad mit Hydraulik-Zylindern & Cyan-Chevrons (`IndustrialJumpPad_1..4`) | ? Batch-Import ausstehend (97/122) |
| `AerialBoosterRing.fbx` | `AerialBoosterRing` | `WorldBuilderService` | Prozeduraler schwebender Achteck-Booster-Ring mit Cyan/Amber-Leitfinnen (`AerialBoosterRing_1..4`) | ? Batch-Import ausstehend (97/122) |
| `TrophyAerialAce.fbx` | `TrophyAerialAce` | `DockTrophyService` | Prozedurales gefl�geltes Gold-Cyan Luft-Chirurg-Monument (`Luft-Chirurg`) | ? Batch-Import ausstehend (97/122) |
| `ScaffoldCatwalkTower.fbx` | `ScaffoldCatwalkTower` | `WorldBuilderService` | Prozeduraler Industrie-Catwalk-Turm mit Kreuzstreben, Gel�ndern & Arbeitslicht (`Scaffold_1..4`) | ? Batch-Import ausstehend (97/122) |
| `ZiplineAnchorRig.fbx` | `ZiplineAnchorRig` | `WorldBuilderService` | Prozeduraler Zipline-Ankermast mit Spannstreben & Cyan-Leitpfeilen (`ZiplineStart_1..4` / `ZiplineEnd_1..4`) | ? Batch-Import ausstehend (97/122) |
| `AerialComboBeacon.fbx` | `AerialComboBeacon` | `WorldBuilderService` | Prozeduraler Aerial-Combo-Beacon �ber den Booster-Ringen (`AerialBoosterRing_1..4`) | ? Batch-Import ausstehend (97/122) |
| `DockCraneGantry.fbx` | `DockCraneGantry` | `DockService` | Prozeduraler Industrial Gantry Crane mit A-Frame-Beinen, Fachwerk-Br�cke, Laufkatze & Warnleuchte (`DockCraneGantry`) | ? Batch-Import ausstehend (97/122) |
| `ScrapSmelterHopper.fbx` | `ScrapSmelterHopper` | `DockService` | Prozeduraler Scrap Smelter Hopper mit 4 Trichterw�nden, gl�hendem Schmelzbett & Hazard-Rand (`ScrapSmelterHopper`) | ? Batch-Import ausstehend (97/122) |
| `OverchargeBreachCore.fbx` | `OverchargeBreachCore` | `WorldBuilderService` | Optionaler zentraler Overcharge-Breach-Kern �ber dem Pit-Kern (`Vector3.new(0, 4, 0)`) | ? Batch-Import ausstehend (97/122) |
| `PitRailgunTurret.fbx` | `PitRailgunTurret` | `PitRailgunService` | Prozeduraler Heavy Pit Railgun Turret mit Drehkranz, Doppel-K�hlrippen-Lauf & Cyan-Kondensator-Ringen (`PitRailgun_West` / `PitRailgun_East`) | ? Batch-Import ausstehend (97/122) |
| `PitHazardBarrier.fbx` | `PitHazardBarrier` | `WorldBuilderService` | Prozedurale mehrteilige Industrial Hazard Barrier mit Stahl-Rammpollern, Warnstreifen-Tr�gern & Warn-Beacons (`PitHazardBarrier_1..16`) | ? Batch-Import ausstehend (97/122) |
| `StaggerResonanceNode.fbx` | `StaggerResonanceNode` | `WorldBuilderService` | Prozeduraler Pit-Kardinal-Resonanzpunkt-Pylon mit Neon-Resonanzkern & SurfaceGui (`StaggerResonanceNode_1..4`) | ? Batch-Import ausstehend (97/122) |
| `TitanPitPedestal.fbx` | `TitanPitPedestal` | `WorldBuilderService` | Prozedurales achteckiges Stahl-Reaktor-Podest mit erh�htem Kragen & gl�hendem Energie-Ring (`TitanPitPedestal`) | ? Batch-Import ausstehend (97/122) |
| `PitCoolingGrate.fbx` | `PitCoolingGrate` | `WorldBuilderService` | Prozeduraler eingelassener Plasma-/K�hlkanal mit Stahl-Laufgitter (`PitCoolingGrate_1..4`) | ? Batch-Import ausstehend (97/122) |
| `RailgunOverchargeCoil.fbx` | `RailgunOverchargeCoil` | `PitRailgunService` | Prozedurale Railgun-Overcharge-Kondensatorspule (`RailgunOverchargeCoil`) | ? Batch-Import ausstehend (97/122) |
| `PitPowerConduit.fbx` | `PitPowerConduit` | `WorldBuilderService` | Prozedurales vertikales Stahl-Rohrb�ndel mit Halteklammern & Neon-Energie-Segmenten (`PitPowerConduit_1..8`) | ? Batch-Import ausstehend (97/122) |
| `ArenaFloodlightTower.fbx` | `ArenaFloodlightTower` | `WorldBuilderService` | Prozeduraler Stahl-Gittermast mit schr�gem Scheinwerfergeh�use & warm-wei�em SpotLight (`ArenaFloodlightTower_1..4`) | ? Batch-Import ausstehend (97/122) |
| `ReactorOverheatCore.fbx` | `ReactorOverheatCore` |
| `ScrapTitanCenturyCore.fbx` | `ScrapTitanCenturyCore` |
| `PitChainResonancePylon.fbx` | `PitChainResonancePylon` |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` | `WorldBuilderService` | Optionaler zentraler Overheat-Reaktorkern unter dem Podest (`TitanPitPedestal`) | ? Batch-Import ausstehend (97/122) |
| `BazaarGateArch.fbx` | `BazaarGateArch` | `WorldBuilderService` | Prozeduraler Industrial-Bazaar-Torbogen mit X-Streben, Kabeltrassen, Amber-Portalleuchten & `SurfaceGui` (`BazaarGateArch`) | ? Batch-Import ausstehend (97/122) |
| `PitEntryRamp.fbx` | `PitEntryRamp` | `WorldBuilderService` | Prozedurale Pit-Zugangsrampe mit geriffeltem Stahl-Laufsteg, Warn-Leitplanken & Cyan-Leitstreifen (`PitEntryRamp_1..4`) | ? Batch-Import ausstehend (97/122) |
| `ArenaStatusPylon.fbx` | `ArenaStatusPylon` | `WorldBuilderService` | Prozeduraler Arena-Status-Pylon mit schr�gem `SurfaceGui`-Display & Cyan-Gold-Signalspitze (`ArenaStatusPylon_1..2`) | ? Batch-Import ausstehend (97/122) |
| `DockBridgeSpan.fbx` | `DockBridgeSpan` | `WorldBuilderService` | Prozedurale Schwerlast-Verbindungsbr�cke mit Stahl-Deckplatten, Fachwerk-Gel�nder & St�tztr�gern (`DockBridgeSpan_1..4`) | ? Batch-Import ausstehend (97/122) |
| `OverheadCableGantry.fbx` | `OverheadCableGantry` | `WorldBuilderService` | Prozedurale �berkopf-Kabelbr�cke mit Stahl-Tr�gerbogen, Energiekabeln & Amber-Positionsleuchten (`OverheadCableGantry_1..4`) | ? Batch-Import ausstehend (97/122) |
| `ArenaTelemetryConsole.fbx` | `ArenaTelemetryConsole` | `WorldBuilderService` | Prozedurales schr�ges Industrie-Diagnosepult am Bazaar-Eingang mit `SurfaceGui` (`ArenaTelemetryConsole`) | ? Batch-Import ausstehend (97/122) |
| `TelemetryHoloProjector.fbx` | `TelemetryHoloProjector` | `WorldBuilderService` | Prozeduraler Telemetrie-Holo-Projektor mit Oktagon-Sockel, Messing-Finnen & Cyan-Holo-Linse | ? Batch-Import ausstehend (97/122) |
| `PitRailgunCapacitorBank.fbx` | `PitRailgunCapacitorBank` | `PitRailgunService` / `WorldBuilderService` | Prozedurale 6-Zellen-Railgun-Kondensatorbank mit Messing-Busbar & Cyan-Lichtbogenkern | ? Batch-Import ausstehend (97/122) |
| `DockRepairGantry.fbx` | `DockRepairGantry` | `DockService` / `WorldBuilderService` | Prozeduraler Schwerlast-Reparatur-Portalkran mit Laufkatze, Doppel-Schwei�armen & Cyan-Arbeitslicht | ? Batch-Import ausstehend (97/122) |
| `TitanCoreExtractionPod.fbx` | `TitanCoreExtractionPod` | `WorldBuilderService` / `TitanSpawnerService` | Prozedurales oktagonales Titan-Kern-Extraktionspod mit Hydraulikf��en, Messing-Klammern & Cyan-Plasmakern | ? Batch-Import ausstehend (97/122) |
| `PitAerialRingPylon.fbx` | `PitAerialRingPylon` | `WorldBuilderService` | Prozeduraler Pit-Booster-Ring-Pylon mit Auslegerarm, Achteck-Stahlring & Cyan-Emissive-Leitring | ? Batch-Import ausstehend (97/122) |
| `BazaarContractTerminal.fbx` | `BazaarContractTerminal` | `WorldBuilderService` | Prozedurales Bazaar-Vertragsterminal mit Doppelpfosten-Chassis, Scanner-Pad & Cyan-Holo-Display | ? Batch-Import ausstehend (97/122) |
| `TitanOverloadShieldGen.fbx` | `TitanOverloadShieldGen` | `WorldBuilderService` / `OverloadPhaseService` | Gepanzerter 3-Bein-Schildgenerator-Pylon mit Energie-Spule & Cyan-Emissive-Kern | ? Batch-Import ausstehend (97/122) |
| `DockUpgradeWorkbench.fbx` | `DockUpgradeWorkbench` | `WorldBuilderService` / `DockService` | Industrie-Werkbank mit Schraubstock, Werkzeug-Rack & Amber-Arbeitsleuchte | ? Batch-Import ausstehend (97/122) |
| `PitHazardSirenBeacon.fbx` | `PitHazardSirenBeacon` | `WorldBuilderService` | Drehbare Gefahren-Rundumsirene auf Stahlsockel mit Schutzgitter & Warn-Linse | ? Batch-Import ausstehend (97/122) |
| `BazaarHoloLeaderboard.fbx` | `BazaarHoloLeaderboard` | `WorldBuilderService` | Monumentaler Industrie-Hologramm-Rahmen mit seitlichen K�hlrippen & Gold-Cyan-Akzenten | ? Batch-Import ausstehend (97/122) |
| `PitSteamPipeManifold.fbx` | `PitSteamPipeManifold` | `WorldBuilderService` | Hochdruck-Dampfrohr-Verteiler mit 3 Druckventilen, Manometer & Messing-Flanschen | ? Batch-Import ausstehend (97/122) |
| `TitanDebrisCrusher.fbx` | `TitanDebrisCrusher` | `WorldBuilderService` | Hydraulische Schrott-Presse mit Pressstempel, Schutzb�gel & Warnstreifen | ? Batch-Import ausstehend (97/122) |
| `TitanCoolingTower.fbx` | `TitanCoolingTower` | `WorldBuilderService` | Segmentierter Industrie-K�hlturm mit St�tzstreben, Abluft-Ring & Warn-Beacons | ? Batch-Import ausstehend (97/122) |
| `DockDroneLandingPad.fbx` | `DockDroneLandingPad` | `WorldBuilderService` / `DockService` | Oktogonale Drohnen-Landeplattform mit LED-Leitmarkierungen & Ladekontakten | ? Batch-Import ausstehend (97/122) |
| `PitEmergencyCatwalkGate.fbx` | `PitEmergencyCatwalkGate` | `WorldBuilderService` | Sicherheits-Schleusentor f�r Pit-Catwalks mit Hydraulik-Rahmen & Warnleiste | ? Batch-Import ausstehend (97/122) |
| `ScrapTitanMonumentStatue.fbx` | `ScrapTitanMonumentStatue` | `WorldBuilderService` / `DockTrophyService` | Monumentale Titan-Troph�en-Statue auf achteckigem Sockel mit gekreuztem Plasma-Cutter, gepanzertem Torso, Schulterkanonen-Silhouette & Gold-Cyan-Meilenstein-Plakette | ? Batch-Import ausstehend (97/122) |
| `TitanSolarCoreReactor.fbx` | `TitanSolarCoreReactor` | `WorldBuilderService` / `TitanSpawnerService` | Prozeduraler Solar-Kern-Reaktor mit Oktogon-Sockel, Plasma-Kern, Doppel-Gyro-Ringen & Messing-K�hlrippen | ? Batch-Import ausstehend (97/122) |
| `TitanAbyssalPauldron.fbx` | `TitanAbyssalPauldron` | `TitanSpawnerService` | Prozedurale Abyssal-Schulterpanzerung mit mehrschichtigen Panzerplatten, 3 Dorsal-Spitzen & Energiekan�len | ? Batch-Import ausstehend (97/122) |
| `BazaarPrestigePedestal.fbx` | `BazaarPrestigePedestal` | `WorldBuilderService` / `DockTrophyService` | Prozedurales Bazaar-Prestige-Podest mit Stufensockel, 4 Gold-Eckpfeilern, Emitter-Schale & Cyan-Holo-Ring | ? Batch-Import ausstehend (97/122) |
| `PitMagneticArcCoil.fbx` | `PitMagneticArcCoil` | `WorldBuilderService` / `PitRailgunService` | Magnetische Pit-Lichtbogenspule mit Oktogon-Sockel, 3 Kupfer-Induktionsspulen, Messing-Busbars & Cyan-Plasmakern | ? Batch-Import ausstehend (97/122) |
| `DockScrapConveyorChute.fbx` | `DockScrapConveyorChute` | `WorldBuilderService` / `DockService` | Industrielle Schrott-F�rder-Rutsche mit 4 St�tzbeinen, 4 Rollen, Einlauftrichter & Amber-Warnleuchte | ? Batch-Import ausstehend (97/122) |
| `BazaarNeonSignBanner.fbx` | `BazaarNeonSignBanner` | `WorldBuilderService` | Zweipfosten-Bazaar-Leuchtschild mit Messing-Rahmen, Cyan/Gold-Neon-Elementen & Doppel-Spotlights | ? Batch-Import ausstehend (97/122) |
| `ArenaSkyCraneBoom.fbx` | `ArenaSkyCraneBoom` | `WorldBuilderService` | Schwerer Arena-Himmelskran-Ausleger mit Oktogon-Sockel, Drehkranz, Gegengewicht, Hydraulikzylindern & Warnleuchte | ? Batch-Import ausstehend (97/122) |
| `PitEmergencyJumpPad.fbx` | `PitEmergencyJumpPad` | `WorldBuilderService` | Industrielles Pit-Notfall-Sprungpad mit Oktogon-Sockel, Eckankern, Hydraulik-Kolben, Cyan-Kondensatorring & Status-Beacon | ? Batch-Import ausstehend (97/122) |
| `HubMasterControlArch.fbx` | `HubMasterControlArch` | `WorldBuilderService` | Monumentaler Hub-Kontroll-Torbogen mit Doppel-Pfeilern, Kupfer-Kabeltrassen, Holo-Banner-Kern & Spotlights | ? Batch-Import ausstehend (97/122) |
| `ScrapTitanApexTrophyCore.fbx` | `ScrapTitanApexTrophyCore` | `WorldBuilderService` / `DockTrophyService` | Schwebender Apex-Energiekern in vergoldetem Industrie-K�fig mit 4 Stabilisator-Finnen, Prisma-Kern & Cyan-Gold-Emissives | ? Batch-Import ausstehend (97/122) |
| `PitEndgameCounterNode.fbx` | `PitEndgameCounterNode` | `WorldBuilderService` / `PitEndgameService` | Gepanzerter Pit-Endgame-Counter-Knoten mit Oktagon-Sockel, 4 K�hlrippen, Kupfer-Spule, Amber-Statusring & Cyan-Kern | ? Batch-Import ausstehend (97/122) |
| `AbyssalVoidEmitter.fbx` | `AbyssalVoidEmitter` | `WorldBuilderService` / `TitanSpawnerService` | Industrieller Abyssal-Void-Emitter mit 3 St�tzstreben, Fokus-Finnen, Doppel-Emitter-Ringen & Magenta-Void-Kern | ? Batch-Import ausstehend (97/122) |
| `SolarFlarePylon.fbx` | `SolarFlarePylon` | `WorldBuilderService` / `TitanSpawnerService` | Schwerer Solar-Flare-Pylon mit Messing-K�hlrippen, Doppel-Solar-Spulen, Parabol-Krone & Solar-Gold-Plasmakern | ? Batch-Import ausstehend (97/122) |
| `BossRushBeacon.fbx` | `BossRushBeacon` | `WorldBuilderService` / `BossRushService` | Industrieller Boss-Rush-Beacon mit gepanzertem Oktagon-Sockel, 3 leuchtenden Stage-Ringen, St�tzrippen & Antennen-Spires | ? Batch-Import ausstehend (97/122) |
| `PrestigeSeasonObelisk.fbx` | `PrestigeSeasonObelisk` | `WorldBuilderService` / `PrestigeSeasonService` | Monumentaler Prestige-Season-Obelisk mit Stufensockel, Gold-Messing-Rippen, Holo-Rahmen, Stage-Ringen & Apex-Spire | ? Batch-Import ausstehend (97/122) |
| `ApexBossRushGate.fbx` | `ApexBossRushGate` | `WorldBuilderService` / `BossRushService` | Monumentales Apex-Boss-Rush-Portal mit Doppel-Pfeilern, St�tzstreben, leuchtenden Holo-Rahmen & Top-Antennen-Spires | ? Batch-Import ausstehend (97/122) |
| `PbrMaterialFoundry.fbx` | `PbrMaterialFoundry` | `WorldBuilderService` | Industrielle Cyber-Salvage-Schmelzstation mit Oktogon-Sockel, Schmelztiegel, Hydraulik-Presse, Kupfer-K�hlrippen & Holo-Konsole | ? Batch-Import ausstehend (97/122) |
| `ArenaFloodlightGantry.fbx` | `ArenaFloodlightGantry` | `WorldBuilderService` | �berkopf-Arena-Flutlichtbr�cke mit Doppel-St�tzpfeilern, Knie-Streben, Kupfer-Kabeltrasse & 3 Scheinwerfer-Pods | ? Batch-Import ausstehend (97/122) |
| `TitanSalvageCraneHook.fbx` | `TitanSalvageCraneHook` |
| `BazaarFlashDealKiosk.fbx` | `BazaarFlashDealKiosk` |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` | `DockService` / `WorldBuilderService` | Schwerer Titan-Bergungskranhaken auf Oktogon-Wiege mit Doppel-Seilscheiben, Sicherheitsfalle & Magnet-Klemmen | ? Batch-Import ausstehend (97/122) |
| `ScrapTitanCenturyCore.fbx` | `ScrapTitanCenturyCore` | `WorldBuilderService` / `DockTrophyService` | Monumentaler Gold-Cyan Industrie-Reaktor-Obelisk (Milestone 100) mit Stufensockel, vertikalen K�hlrippen, Schutzringen & Leuchtkristall | ? Batch-Import ausstehend (97/122) |
| `PitChainResonancePylon.fbx` | `PitChainResonancePylon` | `WorldBuilderService` / `PitChainService` | Industrieller Pit-Chain-Resonanz-Pylon mit Oktagon-Sockel, 4 Hazard-Ankern, 3 Messing-Induktionsspulen & Cyan-Resonanzkristall | ? Batch-Import ausstehend (97/122) |
| `MilestoneFiftyArch.fbx` | `MilestoneFiftyArch` | `WorldBuilderService` | Monumentaler Overhaul-50-Meilenstein-Torbogen mit Stufensockel, Hazard-Streben, Messing-Leitungen, Gold-Emblem & Beacon-Spires | ? Batch-Import ausstehend (97/122) |
| `BazaarFlashDealKiosk.fbx` | `BazaarFlashDealKiosk` | `WorldBuilderService` / `BazaarService` | Industrieller Bazaar-Flash-Deal-Kiosk mit Oktagon-Sockel, Front-Deal-Screen, Messing-Finnen, Marquee-Leuchtschild & Holo-Core | ? Batch-Import ausstehend (97/122) |
| `DockPrestigeTrophyPedestal.fbx` | `DockPrestigeTrophyPedestal` | `WorldBuilderService` / `DockTrophyService` | Monumentales Dock-Prestige-Troph�en-Podest mit Stufen-Oktagon, 4 St�tzstreben, Gold-Plakette, Holo-Ring & Apex-Kristall | ? Batch-Import ausstehend (97/122) |
| `PitWeatherSensorArray.fbx` | `PitWeatherSensorArray` | `WorldBuilderService` | Prozeduraler Pit-Wetter- und Atmosph�ren-Sensormast mit Anemometer, Barometer-Kuppel, Regen-Trichter & Telemetrie-Beacon | ? Batch-Import ausstehend (97/122) |
| `CarbonAlloyChassisRack.fbx` | `CarbonAlloyChassisRack` | `WorldBuilderService` / `DockService` | Prozedurales Carbon-Alloy-Chassis-Lagerregal mit 4 Eckpfosten, Doppel-Gitterb�den, Carbon-Panzerplatten & Status-LED-Leiste | ? Batch-Import ausstehend (97/122) |
| `SolarEclipseDish.fbx` | `SolarEclipseDish` | `WorldBuilderService` | Prozeduraler Solar-Eclipse-Parabolspiegel auf Oktagon-Sockel mit Drehkranz, 3 Feed-Horn-Streben & Solar-Plasmakern | ? Batch-Import ausstehend (97/122) |
| `BazaarMutationCodexWall.fbx` | `BazaarMutationCodexWall` | `WorldBuilderService` / `BazaarService` | Industrielle Bazaar-Mutations-Kodex-Wand mit Pfeilern, Messing-Leitungen, Holo-Display & Scanner-Konsole | ? Batch-Import ausstehend (97/122) |
| `AbyssalMutationVat.fbx` | `AbyssalMutationVat` | `WorldBuilderService` / `TitanSpawnerService` | Gepanzertes Abyssal-Mutations-Zuchtgef�� mit Oktagon-Sockel, Glas-Zylinder, K�fig-Streben & Magenta-Mutagen-Kern | ? Batch-Import ausstehend (97/122) |
| `ScrapTitanOverlordBanner.fbx` | `ScrapTitanOverlordBanner` |
| `RustCanyonMechHand.fbx` | `RustCanyonMechHand` |
| `MoltenFoundryCrucible.fbx` | `MoltenFoundryCrucible` |
| `AbyssalTitanRibArch.fbx` | `AbyssalTitanRibArch` | `WorldBuilderService` / `DockTrophyService` | Monumentales ScrapTitan-Overlord-Banner auf Oktagon-Podest mit Querstange, Wappen-Kern & Boden-Flutlichtern | ? Batch-Import ausstehend (97/122) |

| `RustCanyonMechHand.fbx` | `RustCanyonMechHand` | `WorldBuilderService` | Industrielle verrostete Mech-Titan-Hand auf Oktogon-Sockel mit Hydraulikkolben, artikulierten Fingern & Kabeln | ? Batch-Import ausstehend (97/122) |
| `MoltenFoundryCrucible.fbx` | `MoltenFoundryCrucible` | `WorldBuilderService` | Schwerer Schmelztiegel auf A-Frame-Ger�st mit Schlacke-Ausgussrinnen, Hebeketten & gl�hendem Schmelzbad | ? Batch-Import ausstehend (97/122) |
| `AbyssalTitanRibArch.fbx` | `AbyssalTitanRibArch` | `WorldBuilderService` | Monumentaler Abyssal-Titan-Rippenbogen mit 3 geschwungenen Rippenpaaren, Wirbels�ulengrat & Void-Kristallen | ? Batch-Import ausstehend (97/122) |
| `TitanRebuildBayGantry.fbx` | `TitanRebuildBayGantry` | `WorldBuilderService` / `DockService` | Schwerer Titan-Rebuild-Bay-Portalkran mit Oktogon-Deck, Zwillingspfeilern, Hydraulik-Greifer & Holo-Scan-Ring | ? Batch-Import ausstehend (97/122) |
| `ReactorPlasmaTurbine.fbx` | `ReactorPlasmaTurbine` | `WorldBuilderService` | Industrielle Plasma-Turbine mit Stator-Druckgeh�use, Ansaugtrichter, Magnetspulen & Cyan-Plasmakern | ? Batch-Import ausstehend (97/122) |
| `ZonePortalArchway.fbx` | `ZonePortalArchway` | `WorldBuilderService` | Monumentaler Zonen-Portal-Torbogen mit Oktogon-Sockeln, gepanzerten Pylonen, Cyan-Leitschienen & Keystone-Emblem | ? Batch-Import ausstehend (97/122) |
| `ApexExoPackUnit.fbx` | `ApexExoPackUnit` | `PlayerVisualService` / `WorldBuilderService` | Gepanzertes Cyber-Salvage Exo-Pack mit zentralem Cyan-Plasmakern, Doppel-Schubd�sen & Messing-Stabilisatoren | ? Batch-Import ausstehend (97/122) |
| `ColossusBossWeakpointCore.fbx` | `ColossusBossWeakpointCore` | `TitanSpawnerService` | Exponierter Colossus-Boss-Weakpoint-Kern mit Doppel-Gyro-Ringen, 4 Panzerklauen & Crimson-Plasmakern | ? Batch-Import ausstehend (97/122) |
| `HangarShowcaseTerminal.fbx` | `HangarShowcaseTerminal` | `DockVisualProgressionService` / `WorldBuilderService` | Industrielles Hangar-Showcase-Terminal auf Oktogon-Podest mit Holo-Display, Bedienpult & Spotlights | ? Batch-Import ausstehend (97/122) |
| `FastTravelTeleporterPad.fbx` | `FastTravelTeleporterPad` | `WorldBuilderService` / `ZoneGameplayService` | Hexagonaler Schnellreise-Teleporter-Pad mit Energie-Ringen & 3 Pylonen | ? Batch-Import ausstehend (97/122) |
| `RaidMvpTrophyHolo.fbx` | `RaidMvpTrophyHolo` | `DockTrophyService` / `WorldBuilderService` | Monumentales Raid-MVP-Trophäen-Podest mit schwebendem Holo-Kronen-Kern & Orbit-Ringen | ? Batch-Import ausstehend (97/122) |
| `PhaseTwoEnrageCore.fbx` | `PhaseTwoEnrageCore` | `TitanSpawnerService` / `OverloadPhaseService` | Frakturierter Phase-2-Enrage-Plasmakern mit 4 Kupfer-Kühlrippen & 4 Arc-Streben | ? Batch-Import ausstehend (100/125) |
| `PlasmaExoCutterRig.fbx` | `PlasmaExoCutterRig` | `ToolVisualService` / `PlayerVisualService` | Kompakter industrieller Plasma-Cutter-Rig mit Zwillings-Energiezellen, Kühlrippen & Plasmadüse | ? Batch-Import ausstehend (100/125) |
| `FusionDroneCorePod.fbx` | `FusionDroneCorePod` | `WorldBuilderService` / `DroneService` | Futuristische Drohnen-Fusionskammer mit Oktagon-Sockel, 3 geschwungenen Armen, Fusionsring & Emitter-Kuppel | ? Batch-Import ausstehend (100/125) |
| `ServerOverdriveBeacon.fbx` | `ServerOverdriveBeacon` | `WorldBuilderService` / `OverdriveService` | Monumentaler 3-Stufen-Energieturm mit Pylon-Streben, 3 gekippten Feldringen & Skybeam-Projektor | ? Batch-Import ausstehend (100/125) |
| `ZoneExtractionPodRig.fbx` | `ZoneExtractionPodRig` | `ZoneGameplayService` / `WorldBuilderService` | Gepanzerte Extraktionskapsel auf Oktagon-Plattform mit 4 Hydraulikbeinen, offener Ladebucht, Plasmakern, 2 Warn-Beacons & Uplift-Emitter-Ring | ? Batch-Import ausstehend (103/128) |
| `TitanArmorPlateDebris.fbx` | `TitanArmorPlateDebris` | `TitanSpawnerService` / `WorldBuilderService` | Abgescherte abgeschrägte Titan-Panzerplatte mit Mehrschicht-Stahlhülle, Verstärkungsrippen, Nieten, Bruchkanten & glühender Schnittkante | ? Batch-Import ausstehend (103/128) |
| `ServerBountyHoloBoard.fbx` | `ServerBountyHoloBoard` | `WorldBuilderService` / `BazaarService` | Monumentales Bounty-Hologramm-Terminal mit schwerem Sockel, gebogenem Stahlrahmen, 2 Antennen-Pylonen & Holo-Emitter-Projektor | ? Batch-Import ausstehend (103/128) |
| `BossShieldGeneratorNode.fbx` | `BossShieldGeneratorNode` | `TitanShieldService` | Gepanzerter Dreibein-Schildgenerator mit zentralem Energiekristall, 2 Feldringen & Kühlrippen | ✓ Open Cloud Sync (131/131) |
| `TitanPhaseCoreEmitter.fbx` | `TitanPhaseCoreEmitter` | `TitanSpawnerService` / `TitanBossAttackService` | Mehrstufiger Boss-Phase-Overdrive-Kern mit 3 gekippten Gyro-Ringen & Plasma-Leitungen | ✓ Open Cloud Sync (131/131) |
| `WeakpointResonanceRelay.fbx` | `WeakpointResonanceRelay` | `WorldBuilderService` / `TitanBossAttackService` | Industrieller Ziel-Relay-Pylon mit Parabol-Sensor, Warnleuchten & Streben | ✓ Open Cloud Sync (131/131) |

## Prioritized Studio Bulk-Import Checklist (103/128 ausstehend)

Alle `.fbx`-Dateien aus `assets/blender/exports/` per Drag-and-Drop in den Roblox Studio **Asset Manager / 3D Importer** ziehen und als `Model` unter **`ReplicatedStorage/Assets`** mit dem exakten Zielnamen (ohne `.fbx`) ablegen:

### Priority 1 � Hero Gameplay & Landmarks (O45/O46 + Endgame Titans) [26 Assets]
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

### Priority 2 � Cutters, Drones, Mobility & Interactive Stations [20 Assets]
> **Hinweis:** Alle 4 Cutter (`Cutter_T1_RustTorch`, `PlasmaCutterTool`, `Cutter_T3_LaserLance`, `Cutter_T5_AbyssalReaper`) sind bereits im Live-Inventar (`25/107`) importiert; f�r Hoverboards existiert kein separates `.fbx` in `assets/blender/exports/`.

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

### Priority 3 � Arena, Dock & Bazaar Props [45 Assets]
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
| `RustCanyonMechHand.fbx` | `RustCanyonMechHand` |
| `MoltenFoundryCrucible.fbx` | `MoltenFoundryCrucible` |
| `AbyssalTitanRibArch.fbx` | `AbyssalTitanRibArch` |
| `TitanRebuildBayGantry.fbx` | `TitanRebuildBayGantry` |
| `ReactorPlasmaTurbine.fbx` | `ReactorPlasmaTurbine` |
| `ZonePortalArchway.fbx` | `ZonePortalArchway` |
| `ApexExoPackUnit.fbx` | `ApexExoPackUnit` |
| `ColossusBossWeakpointCore.fbx` | `ColossusBossWeakpointCore` |
| `HangarShowcaseTerminal.fbx` | `HangarShowcaseTerminal` |
| `FastTravelTeleporterPad.fbx` | `FastTravelTeleporterPad` |
| `RaidMvpTrophyHolo.fbx` | `RaidMvpTrophyHolo` |
| `PhaseTwoEnrageCore.fbx` | `PhaseTwoEnrageCore` |
| `PlasmaExoCutterRig.fbx` | `PlasmaExoCutterRig` |
| `FusionDroneCorePod.fbx` | `FusionDroneCorePod` |
| `ServerOverdriveBeacon.fbx` | `ServerOverdriveBeacon` |
| `ZoneExtractionPodRig.fbx` | `ZoneExtractionPodRig` |
| `TitanArmorPlateDebris.fbx` | `TitanArmorPlateDebris` |
| `ServerBountyHoloBoard.fbx` | `ServerBountyHoloBoard` |

### Overhaul 83 — 100 % 3D-Boss-Revolution (9 neue Zonen- & Welt-Bosse → 243/243)
| `.fbx`-Datei (`assets/blender/exports/`) | Target `Model` in `ReplicatedStorage/Assets` |
| :--- | :--- |
| `Boss_RustKraken.fbx` | `Boss_RustKraken` |
| `Boss_ClockworkSphinx.fbx` | `Boss_ClockworkSphinx` |
| `Boss_StormAdmiral.fbx` | `Boss_StormAdmiral` |
| `Boss_LeviathanBell.fbx` | `Boss_LeviathanBell` |
| `Boss_GridWarden.fbx` | `Boss_GridWarden` |
| `Boss_CoreSovereign.fbx` | `Boss_CoreSovereign` |
| `Boss_SkyWhale.fbx` | `Boss_SkyWhale` |
| `Boss_GoldColossus.fbx` | `Boss_GoldColossus` |
| `Boss_SlagHeart.fbx` | `Boss_SlagHeart` |

## Studio-Import-Checkliste (Roblox 3D Importer)
1. **Ordner anlegen:** In `ReplicatedStorage` einen `Folder` namens **`Assets`** erstellen.
2. **Importieren:** `Avatar` / `3D Importer` nutzen, `Scale Unit = Studs` (oder `Meters` mit passender Gr��e, z. B. Cutter ca. `1.8` Studs lang, Titan-Kopf ca. `5.5` Studs breit).
3. **Ausrichtung:** Werkzeuge (`Cutter_*`, `PlasmaCutterTool`) entlang `-Z` nach vorne ausrichten; `Turret_StunLaser` & `BlackMarketBooth` entlang `-Z` nach vorne.
4. **Kollision & Anker:** Standardm��ig auf `Anchored = true`, `CanCollide = false` lassen (`AssetRegistry` setzt beim Spawnen `Anchored`/`CanCollide`/`Massless` automatisch passend zum Einsatzzweck).
5. **Exakt umbenennen:** Das importierte `Model` oder `MeshPart` exakt nach Spalte 2 benennen (keine `.fbx`-Endung).
