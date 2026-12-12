---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# ActionFeed

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[AchievementService]] (`FireAllClients`)
- [[AnalyticsService]] (`FireClient`)
- [[BossRushService]] (`FireAllClients`)
- [[BountyService]] (`FireAllClients`)
- [[ContractService]] (`FireAllClients`)
- [[CoopExtractionService]] (`FireAllClients`)
- [[DuoChallengeService]] (`FireClient`)
- [[FinisherChainService]] (`FireAllClients`)
- [[OverloadPhaseService]] (`FireAllClients`)
- [[PitRailgunService]] (`FireAllClients`)
- [[RaidRewardService]] (`FireAllClients`)
- [[SalvageService]] (`FireAllClients`)
- [[ServerBountyService]] (`FireAllClients`)
- [[ServerOverdriveService]] (`FireAllClients`)
- [[SupplyDropService]] (`FireAllClients`)
- [[TitanBossAttackService]] (`FireAllClients`)
- [[TitanCannonService]] (`FireAllClients`)
- [[TitanShieldService]] (`FireAllClients`)
- [[TitanSpawnerService]] (`FireAllClients`)
- [[TitanWindowService]] (`FireAllClients`)
- [[WeatherService]] (`FireAllClients`)

## Listeners

- [[ActionFeedHud]] (`OnClientEvent`)

