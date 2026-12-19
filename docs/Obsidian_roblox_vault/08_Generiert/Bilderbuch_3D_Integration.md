# Bilderbuch 3D-Welt-Integration (11/11 Blender-Modelle live)

Verknüpft mit: [[Systemkarte]] · [[UI_Redesign_Studs]]

## Hochgeladen & hydriert (175/175 Assets in `ReplicatedStorage.Assets`)
Alle 11 Modelle aus `assets/blender/bilderbuch/` wurden nach `assets/blender/exports/` übernommen, via `tools/sync_fbx_assets.ps1` auf Roblox Open Cloud hochgeladen (`0 €`), in `src/shared/config/AssetRegistry.luau` + `src/shared/config/FbxAssetIds.luau` registriert und in Studio hydriert (`skipPbrAutoMap = true`, um die bunten Bilderbuch-Farben zu erhalten):

1. **5 Wüsten-Gegner (`EnemyService.luau`):** `SandSkitter`, `CogBeetle`, `SpringJumper`, `DustDevilBot`, `ClockMender` — voll verschweißt, `CanQuery = true`, `Massless = true`.
2. **Begleiter (`CompanionController.luau`):** `Zahni` — echter 3D-Roboter-Begleiter neben dem Spieler.
3. **Ausrüstung (`ExoVisualService.luau`, `ExoCutterVisualService.luau`):** `AUSR_rucksack` (Tier-1-Exo-Pack) und `WERK_cutter1` (Tier-1-Hand-Cutter mit leuchtender Düse).
4. **Welt & Beute (`HarbourService.luau`, `ZoneTravelService.luau`):** `GEB_verkaufsstand` (Hafen-Verkaufsstand), `LAND_wueste` (58-Stud-Wahrzeichen in `GearDesert`) und `BEUTE_start` (3D-Erz-/Beute-Pickups).

## Wave 2 — 13 neue Modelle (`188/188` Assets in `ReplicatedStorage.Assets`)
Headless in Blender 5.3 erstellt, via `tools/sync_fbx_assets.ps1` hochgeladen (`0 €`), in `AssetRegistry.luau` registriert und live verdrahtet (`skipPbrAutoMap = true`):

1. **Alle 7 verbleibenden Begleiter (8/8 von `PetConfig.LIST` als echte 3D-Modelle!):** `Packo`, `Flitz`, `Schnippi`, `Herzi`, `Jaeger`, `Schildi`, `Goldi` (automatisch über `CompanionController.luau`).
2. **Alle 5 Säure-Sumpf-Gegner (`AcidSwamp` 5/5 als echte 3D-Modelle!):** `SludgeCrawler`, `AcidSpitter`, `BogLurker`, `ToxicBloom`, `MudThief` (automatisch über `EnemyService.luau`).
3. **Säure-Sumpf-Wahrzeichen (`ZoneTravelService.luau`):** `LAND_sumpf` (58-Stud blubbernder Säure-Kessel mit Pumpenturm und Beacon).

## Wave 3 — 10 neue Modelle (`198/198` Assets in `ReplicatedStorage.Assets`)
Headless in Blender 5.3 erstellt, via `tools/sync_fbx_assets.ps1` hochgeladen (`0 €`), in `AssetRegistry.luau` registriert und live verdrahtet (`skipPbrAutoMap = true`):
- **`IceFactory`:** `FrostDrone`, `IcicleTurret`, `SkidBot`, `SnowGolem`, `LAND_eis` (58-Stud Eis-Zahnrad-Turbine mit Kristall-Säulen).
- **`LavaForge`:** `EmberImp`, `LavaSlug`, `AnvilBrute`, `SparkSwarm`, `LAND_lava` (58-Stud Schmelz-Amboss-Turm mit Magma-Kaskade).

## Wave 4 & 5 — 36 neue Modelle (`234/234` Assets — 100 % 3D-Welt!)
Headless in Blender 5.3 erstellt, via `tools/sync_fbx_assets.ps1` hochgeladen (`0 €`), in `AssetRegistry.luau` registriert und live verdrahtet (`skipPbrAutoMap = true`):
- **`SkyArchipelago`:** `KiteDrone`, `CloudSniper`, `BalloonBomber`, `WindWisp`, `LAND_wolken`
- **`AbyssWreck`:** `AnglerBot`, `JellyDrifter`, `CrabTank`, `EelSnapper`, `InkSpitter`, `PearlThief`, `LAND_abyss`
- **`NeonRuins`:** `GlitchBot`, `LaserSentry`, `MirrorDouble`, `CamoStalker`, `DroneMedic`, `ScrapBandit`, `LAND_neon`
- **`ReactorCore`:** `CoreGuard`, `PlasmaWisp`, `MeltdownBrute`, `ShardSwarm`, `RodCharger`, `FusionHopper`, `LAND_reaktor`
- **`Harbor`:** `LAND_hafen` (`HarbourService.luau`)
- **Cutter & Rucksäcke Tier 2–4:** `WERK_cutter2..4` (`ExoCutterVisualService.luau`) & `AUSR_rucksack2..4` (`ExoVisualService.luau`)
- **3 Zonen-Bosse:** `Boss_BogMother`, `Boss_MagmaSmith`, `Boss_FrostForeman`




## Overhaul 83 & 84 — 100 % 3D-Boss-Revolution (`243/243` FBXs)
- 9 neue Bilderbuch-Toy-Arcade-Boss-Meshes in Blender 5.3 erstellt, via `blender/look` inspiziert (`Boss_RustKraken`, `Boss_ClockworkSphinx`) und per `tools/sync_fbx_assets.ps1` nach Open Cloud hochgeladen (`SYNC_COMPLETE total=243 failed=0`):
  - `Boss_RustKraken`, `Boss_ClockworkSphinx`, `Boss_StormAdmiral`, `Boss_LeviathanBell`, `Boss_GridWarden`, `Boss_CoreSovereign`, `Boss_SkyWhale`, `Boss_GoldColossus`, `Boss_SlagHeart`.
- `BossService.luau` verdrahtet alle **12/12** Bosse auf `AssetRegistry.cloneVisual(..., { skipPbrAutoMap = true, maxExtent = 22 })`, inkl. Idle-Hover (`baseCFrames`), expandierendem `WarningFill`-Telegraph-Ring, `LastHitAt`-Hit-Flash, `PhaseChangedAt`-Schockwelle & `VictorySting`-Finale (`BossBarController.luau`).
- Live in Roblox Studio verifiziert (`243/243` in `Edit`-Mode nach `ReplicatedStorage.Assets` gebacken, `0` Script-Errors, `0` `Infinite yield`-Warnings).
