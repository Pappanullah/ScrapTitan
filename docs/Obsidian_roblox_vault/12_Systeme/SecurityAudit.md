---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/SecurityAudit.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SecurityAudit

TL;DR: Phase 9: ein Flut-Client darf das Server-Log nicht fuellen. Die ersten 20, danach jede 100.

## Datei
`src/server/services/SecurityAudit.luau` (152 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[AchievementService]]
- [[BoostService]]
- [[CatapultService]]
- [[CompanionDroneService]]
- [[CoopExtractionService]]
- [[CraftingService]]
- [[CrewService]]
- [[DailyRewardService]]
- [[DevConsoleService]]
- [[DockDefenseService]]
- [[DockService]]
- [[DockSkinService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[DroneFusionService]]
- [[DuoChallengeService]]
- [[EmoteService]]
- [[ExtractionRiskService]]
- [[GadgetService]]
- [[GearService]]
- [[HarbourService]]
- [[HoverboardService]]
- [[MonetizationService]]
- [[PetService]]
- [[QuestService]]
- und 14 weitere

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `logViolation`, `PlayerRemoving`, `withTransferLock`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
