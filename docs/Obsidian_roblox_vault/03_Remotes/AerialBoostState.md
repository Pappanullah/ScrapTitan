---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# AerialBoostState

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[OverloadPhaseService]] (`FireClient`)
- [[SalvageService]] (`FireClient`)
- [[WorldBuilderService]] (`FireClient`)

## Listeners

- [[AudioEngineController]] (`OnClientEvent`)
- [[CombatVfxController]] (`OnClientEvent`)
- [[ComboBannerHud]] (`OnClientEvent`)
- [[MainHud]] (`OnClientEvent`)

