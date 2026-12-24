---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/init.client.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Client_Init

TL;DR: Roblox kopiert den Wert beim Spawnen erneut aus StarterGui, deshalb nachsetzen

## Datei
`src/client/init.client.luau` (164 Zeilen), Schicht: Client-Start. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AirshipController]]
- [[AnimationController]]
- [[AnnounceBanner]]
- [[AudioEngineController]]
- [[BazaarHubAnimator]]
- [[BossAnimController]]
- [[BossBarController]]
- [[BossCinematicController]]
- [[CollectionController]]
- [[CombatVfxController]]
- [[CompanionController]]
- [[CutFeelController]]
- [[CutterController]]
- [[CutterVfxController]]
- [[DetachBurst]]
- [[DevConsoleController]]
- [[DockMarkerController]]
- [[DoubleJumpController]]
- [[DroneFollow]]
- [[EmoteController]]
- [[EnemyAnimController]]
- [[EnemyFxController]]
- [[FeedbackController]]
- [[FerrisRide]]
- [[FtueGuideController]]
- [[GadgetController]]
- [[GearController]]
- [[GoldScrewController]]
- [[HarbourLifeController]]
- [[HoverboardController]]
- [[LanguageController]]
- [[LevelUpController]]
- [[LightingController]]
- [[LoadingCover]]
- [[MagnetFlight]]
- [[MainHud]]
- [[ParkourController]]
- [[PetBotController]]
- [[PlayFun]]
- [[PlaytimeGiftHud]]
- [[SceneryController]]
- [[SeeThroughController]]
- [[SettingsController]]
- [[SignController]]
- [[SpawnGuardController]]
- [[SprintController]]
- [[TitanDamageController]]
- [[TitanRigAnimator]]
- [[TutorialController]]
- [[VictoryPanel]]
- [[WeakpointController]]
- [[WildlifeController]]
- [[WorldAnimatorController]]
- [[ZoneMapController]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
