---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# StateSync

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[PlayerDataService]] (`FireClient`)

## Listeners

- [[AnimationController]] (`OnClientEvent`)
- [[CombatVfxController]] (`OnClientEvent`)
- [[ComboBannerHud]] (`OnClientEvent`)
- [[FeedbackController]] (`OnClientEvent`)
- [[FtueGuideController]] (`OnClientEvent`)
- [[GadgetController]] (`OnClientEvent`)
- [[MainHud]] (`OnClientEvent`)
- [[MinimapHud]] (`OnClientEvent`)
- [[Overhaul72Hud]] (`OnClientEvent`)
- [[TutorialController]] (`OnClientEvent`)

