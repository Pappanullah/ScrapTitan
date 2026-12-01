---
tags: [asset, blender, design]
layer: assets
status: active
fbx_count: 43
imported_count: 25
pending_count: 18
---

# Blender Assets Overview

> **Exports Directory:** `assets/blender/exports/` | **Runtime Swapper:** [[AssetRegistry]] | **Dashboard:** [[00_Dashboard]]

## Pipeline Status

| Metric | Count |
| :--- | ---: |
| Total `.fbx` Files on Disk | **43** |
| Mapped in `docs/ASSET_IMPORT_MAP.md` | **43** |
| Imported into Roblox Studio | **25** |
| Pending Batch Import | **18** |

## Asset Import Table

| FBX File | ReplicatedStorage Name | Used By | Procedural Fallback | Studio Status |
| :--- | :--- | :--- | :--- | :--- |
| `TitanHead_MK1_Krake.fbx` | `TitanHead_MK1_Krake` | [[TitanSpawnerService]] | Grauer Block-Kopf (`Head`) | ✅ Importiert (25/43) |
| `TitanHead_MK2_Engel.fbx` | `TitanHead_MK2_Engel` | [[TitanSpawnerService]] | Block-Kopf + Flügelstreben | ✅ Importiert (25/43) |
| `TitanHead_MK3_Abyssal.fbx` | `TitanHead_MK3_Abyssal` | [[TitanSpawnerService]] | Block-Kopf + Abyssal-Spire | ✅ Importiert (25/43) |
| `TitanHeadChest.fbx` | `TitanHeadChest` | [[TitanSpawnerService]] | Fallback-Kopf falls Klassenspezifischer fehlt | ✅ Importiert (25/43) |
| `CoreStandard.fbx` | `CoreStandard` | [[TitanSpawnerService]] | Neon-Kugel-Kern (`MK1` / `MK2`) | ✅ Importiert (25/43) |
| `CoreAbyssal.fbx` | `CoreAbyssal` | [[TitanSpawnerService]] | Neon-Kugel-Kern (`MK3`) | ✅ Importiert (25/43) |
| `Cutter_T1_RustTorch.fbx` | `Cutter_T1_RustTorch` | [[ToolVisualService]] | Prozeduraler Tier-1 Rost-Brenner | ✅ Importiert (25/43) |
| `PlasmaCutterTool.fbx` | `PlasmaCutterTool` | [[ToolVisualService]] | Prozeduraler Tier-2/Tier-4 Cutter | ✅ Importiert (25/43) |
| `Cutter_T3_LaserLance.fbx` | `Cutter_T3_LaserLance` | [[ToolVisualService]] | Prozedurale Tier-3 Laser-Lanze | ✅ Importiert (25/43) |
| `Cutter_T5_AbyssalReaper.fbx` | `Cutter_T5_AbyssalReaper` | [[ToolVisualService]] | Prozeduraler Tier-5 Abyssal-Reaper | ✅ Importiert (25/43) |
| `Turret_StunLaser.fbx` | `Turret_StunLaser` | [[DockDefenseService]] | Prozedurale Turret-Basis + Laserlauf | ✅ Importiert (25/43) |
| `Turret_TripLaserPylon.fbx` | `Turret_TripLaserPylon` | [[DockDefenseService]] | Laser-Strahl ohne Pylon-Gehäuse | ✅ Importiert (25/43) |
| `DockCraneBoom.fbx` | `DockCraneBoom` | [[DockService]] | Prozeduraler gelb-oranger Kran-Ausleger | ✅ Importiert (25/43) |
| `PlayerDockPlatform.fbx` | `PlayerDockPlatform` | [[DockService]] (optional) | `24×1.4×24` DiamondPlate-Plattform | ✅ Importiert (25/43) |
| `DockControlConsole.fbx` | `DockControlConsole` | [[DockService]] (optional) | Prozedurale Status-Tafel | ✅ Importiert (25/43) |
| `BlackMarketBooth.fbx` | `BlackMarketBooth` | [[WorldBuilderService]] | Prozedurale Hub-Stände (`ToolSmith`, `Gadgets`) | ✅ Importiert (25/43) |
| `MarketNpcBot.fbx` | `MarketNpcBot` | [[NpcHubService]] (optional) | Prozeduraler artikulierter Händler-Bot | ✅ Importiert (25/43) |
| `SmokestackTower.fbx` | `SmokestackTower` | [[WorldBuilderService]] | Prozeduraler äußerer Förderturm | ✅ Importiert (25/43) |
| `IndustrialFan.fbx` | `IndustrialFan` | [[WorldBuilderService]] (optional) | Prozedurales Lüfterrad | ✅ Importiert (25/43) |
| `AcidPipeSegment.fbx` | `AcidPipeSegment` | [[WorldBuilderService]] (optional) | Prozedurale Rohrsegmente | ✅ Importiert (25/43) |
| `ZiplinePylon.fbx` | `ZiplinePylon` | [[WorldBuilderService]] (optional) | Prozeduraler Zipline-Mast | ✅ Importiert (25/43) |
| `ScrapPlate.fbx` | `ScrapPlate` | [[TitanSpawnerService]] (optional) | Metall-Platten-Drop | ✅ Importiert (25/43) |
| `ScrapCoil.fbx` | `ScrapCoil` | [[TitanSpawnerService]] (optional) | Spulen-Drop | ✅ Importiert (25/43) |
| `ScrapFuelPod.fbx` | `ScrapFuelPod` | [[TitanSpawnerService]] (optional) | Treibstofftank-Drop | ✅ Importiert (25/43) |
| `ScrapCrawler.fbx` | `ScrapCrawler` | [[CrawlerAiService]] (optional) | Prozeduraler Wrack-Crawler | ✅ Importiert (25/43) |
| `TitanTorsoArmor.fbx` | `TitanTorsoArmor` | [[TitanSpawnerService]] | Prozeduraler Torso-Rückenrahmen (`BackSpine`) | ⏳ Batch-Import ausstehend (18/43) |
| `TitanLegArmor.fbx` | `TitanLegArmor` | [[TitanSpawnerService]] | Prozedurale Bein-Kerne (`LeftLegCore` / `RightLegCore`) | ⏳ Batch-Import ausstehend (18/43) |
| `TitanShoulderCannon.fbx` | `TitanShoulderCannon` | [[TitanSpawnerService]] | Prozedurale Schulter-Reaktoren (`ShoulderPod_L` / `ShoulderPod_R`) | ⏳ Batch-Import ausstehend (18/43) |
| `CannonWeaponModule.fbx` | `CannonWeaponModule` | [[TitanSpawnerService]] | Prozedurale zerstörbare Schulterkanonen (`ShoulderCannon_L` / `ShoulderCannon_R`) | ⏳ Batch-Import ausstehend (18/43) |
| `HubFusionReactor.fbx` | `HubFusionReactor` | [[WorldBuilderService]] | Prozeduraler Multi-Ring-Fusionsreaktor mit ForceField-Röhre & Plasmakern (`Booth_FusionReactor`) | ⏳ Batch-Import ausstehend (18/43) |
| `HubForgeStation.fbx` | `HubForgeStation` | [[WorldBuilderService]] | Prozedurale Schmiede-Station mit Amboss, Glutofen & Werkzeug-Rack (`Booth_ToolSmith`) | ⏳ Batch-Import ausstehend (18/43) |
| `OverloadHeatVent.fbx` | `OverloadHeatVent` | [[OverloadPhaseService]] | Glühendes 3× Overload-Hitzeventil an der Titan-Oberbrust (`OverloadHeatVent`) | ⏳ Batch-Import ausstehend (18/43) |
| `SteamGeyserNozzle.fbx` | `SteamGeyserNozzle` | [[WorldBuilderService]] | Prozeduraler Schwerlast-Dampfgeysir-Düsenkragen + Neon-Druckring (`GeyserNozzleRing_1..4`) | ⏳ Batch-Import ausstehend (18/43) |
| `HubHoloProjector.fbx` | `HubHoloProjector` | [[WorldBuilderService]] | Prozedurales Metall-Hologramm-Emitter-Pad (`HubHoloProjector_Forge` / `Gadgets` / `Fusion`) | ⏳ Batch-Import ausstehend (18/43) |
| `HubContractTerminal.fbx` | `HubContractTerminal` | [[WorldBuilderService]] | Prozedurales Weekly-Contract-Terminal mit Dunkelstahl-Sockel & Dual-Face-Screen (`HubContractTerminal`) | ⏳ Batch-Import ausstehend (18/43) |
| `TitanMutatorBeacon.fbx` | `TitanMutatorBeacon` | [[WorldBuilderService]] | Prozeduraler Stativ-Mutator-Beacon mit leuchtendem Kristall-/Linsen-Emitter (`TitanMutatorBeacon_1..2`) | ⏳ Batch-Import ausstehend (18/43) |
| `DockAudioSpeakerTower.fbx` | `DockAudioSpeakerTower` | [[WorldBuilderService]] | Prozeduraler industrieller PA-Lautsprecherturm am Hub-Torbogen (`DockAudioSpeaker_1..2`) | ⏳ Batch-Import ausstehend (18/43) |
| `TrophyCannonSlayer.fbx` | `TrophyCannonSlayer` | [[DockTrophyService]] | Prozedurales Gold-Amber Zwillingskanonen-Monument (`Kanonen-Schlächter`) | ⏳ Batch-Import ausstehend (18/43) |
| `TrophyOverloadBreaker.fbx` | `TrophyOverloadBreaker` | [[DockTrophyService]] | Prozedurales Orange-Cyan Hitzevent-Reaktor-Monument (`Overload-Bändiger`) | ⏳ Batch-Import ausstehend (18/43) |
| `TrophyBazaarContractor.fbx` | `TrophyBazaarContractor` | [[DockTrophyService]] | Prozedurales Smaragd-Gold Bergungs-Emblem-Monument (`Bazaar-Kontraktor`) | ⏳ Batch-Import ausstehend (18/43) |
| `IndustrialJumpPad.fbx` | `IndustrialJumpPad` | [[WorldBuilderService]] | Prozedurales Multi-Part Industrial Launch Pad mit Hydraulik-Zylindern & Cyan-Chevrons (`IndustrialJumpPad_1..4`) | ⏳ Batch-Import ausstehend (18/43) |
| `AerialBoosterRing.fbx` | `AerialBoosterRing` | [[WorldBuilderService]] | Prozeduraler schwebender Achteck-Booster-Ring mit Cyan/Amber-Leitfinnen (`AerialBoosterRing_1..4`) | ⏳ Batch-Import ausstehend (18/43) |
| `TrophyAerialAce.fbx` | `TrophyAerialAce` | [[DockTrophyService]] | Prozedurales geflügeltes Gold-Cyan Luft-Chirurg-Monument (`Luft-Chirurg`) | ⏳ Batch-Import ausstehend (18/43) |

## Related Systems

- [[AssetRegistry]] — Runtime model swapper with seamless procedural fallback
- [[TitanSpawnerService]] — Titan heads, armor, cannons, cores, and scrap drops
- [[WorldBuilderService]] — Industrial Bazaar hub stations, holo projectors, and canyon props
- [[ToolVisualService]] — Tier 1–5 plasma cutter meshes
- [[DockService]] & [[DockDefenseService]] — Player dock structures and laser turrets
- [[Figma_Design_System]] — UI/UX counterpart

