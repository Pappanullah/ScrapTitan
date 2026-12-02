---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# TitanStaggerState

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[SalvageService]] (`FireAllClients`)

## Listeners

- [[CombatVfxController]] (`OnClientEvent`)
- [[MainHud]] (`OnClientEvent`)
- [[TitanRigAnimator]] (`OnClientEvent`)

