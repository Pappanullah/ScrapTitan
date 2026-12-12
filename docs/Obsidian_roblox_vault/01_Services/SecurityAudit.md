---
tags: [service, server]
layer: server
status: active
source: src/server/services/SecurityAudit.luau
loc: 134
security_audit: true
player_removing_cleanup: true
---

# SecurityAudit

> **Layer:** Server Service | **Source:** `src/server/services/SecurityAudit.luau` | **LOC:** 134 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `ensureUniqueItemId`, `init`, `isAlive`, `isValidFiniteNumber`, `isValidString`, `isWithinDistance`, `logViolation`, `withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- `RateLimiter`
- `Remotes`

## Referenced By

- [[AchievementService]]
- [[AuctionService]]
- [[CatapultService]]
- [[CompanionDroneService]]
- [[ContractService]]
- [[CoopExtractionService]]
- [[CraftingService]]
- [[CrewService]]
- [[DailyRewardService]]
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
- [[HoverboardService]]
- [[MonetizationService]]
- [[NpcHubService]]
- [[PitRailgunService]]
- [[QuestService]]
- [[RebirthService]]
- [[RelicService]]
- [[SabotageService]]
- [[SalvageService]]
- [[SeasonPassService]]
- [[ServerBountyService]]
- [[ServerOverdriveService]]
- [[SkillTreeService]]
- [[TitanCannonService]]
- [[TradeService]]
- [[TutorialService]]
- [[UpgradeService]]
- [[WorldBuilderService]]
- [[ZoneFastTravelService]]
- [[ZoneGameplayService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `SecurityAudit.logViolation()`
- `SecurityAudit.createLimiter()`
- `SecurityAudit.isValidFiniteNumber()`
- `SecurityAudit.isValidString()`
- `SecurityAudit.isAlive()`
- `SecurityAudit.isWithinDistance()`
- `SecurityAudit.ensureUniqueItemId()`
- `SecurityAudit.init()`

