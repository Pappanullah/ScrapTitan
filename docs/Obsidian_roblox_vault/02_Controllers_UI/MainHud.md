---
tags: [client, ui]
layer: client
status: active
source: src/client/ui/MainHud.luau
loc: 7359
---

# MainHud

> **Layer:** Client UI Module | **Source:** `src/client/ui/MainHud.luau` | **LOC:** 7359 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[ActionFeedHud]]
- [[BossPhaseConfig]]
- [[ComboBannerHud]]
- [[CrateRouletteModal]]
- [[CustomizationModal]]
- [[DailyRewardModal]]
- [[DroneFusionModal]]
- [[FastTravelModal]]
- [[GadgetConfig]]
- [[IndexModal]]
- [[MinimapHud]]
- [[Overhaul72Hud]]
- [[QuestAndCodesModal]]
- `Remotes`
- [[SeasonPassConfig]]
- [[SeasonPassModal]]
- [[SettingsModal]]
- [[ShopModal]]
- [[SkillTreeModal]]
- [[TitanConfig]]
- [[TradeModal]]
- [[UiTheme]]

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- [[AuctionBid]] (`FireServer`)
- [[ClaimContract]] (`FireServer`)
- [[DropScrap]] (`FireServer`)
- [[ToggleDockShield]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- [[AerialBoostState]] (`OnClientEvent`)
- [[AuctionUpdate]] (`OnClientEvent`)
- [[BossAttackTelegraph]] (`OnClientEvent`)
- [[CannonStateSync]] (`OnClientEvent`)
- [[ContractSync]] (`OnClientEvent`)
- [[CoopSynergyState]] (`OnClientEvent`)
- [[CrewUpdate]] (`OnClientEvent`)
- [[InspectDockShowcase]] (`OnClientEvent`)
- [[OpenContractBoard]] (`OnClientEvent`)
- [[OpenHubStation]] (`OnClientEvent`)
- [[OverloadPhaseState]] (`OnClientEvent`)
- [[SpinResult]] (`OnClientEvent`)
- [[StateSync]] (`OnClientEvent`)
- [[TitanCollapseFinisher]] (`OnClientEvent`)
- [[TitanMutatorSync]] (`OnClientEvent`)
- [[TitanStaggerState]] (`OnClientEvent`)
- [[TitanStateSync]] (`OnClientEvent`)
- [[Toast]] (`OnClientEvent`)
- [[TradeUpdate]] (`OnClientEvent`)
- [[TrophyShowcaseSync]] (`OnClientEvent`)
- [[WorldEventState]] (`OnClientEvent`)

## Public API

- `MainHud.openModalForTest()`
- `MainHud.init()`

