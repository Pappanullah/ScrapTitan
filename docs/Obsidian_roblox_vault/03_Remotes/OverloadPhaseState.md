---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# OverloadPhaseState

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[OverloadPhaseService]] (`FireAllClients, FireClient`)

## Listeners

- [[AudioEngineController]] (`OnClientEvent`)
- [[CombatVfxController]] (`OnClientEvent`)
- [[LightingController]] (`OnClientEvent`)
- [[MainHud]] (`OnClientEvent`)

