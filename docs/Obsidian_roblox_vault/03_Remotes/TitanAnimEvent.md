---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# TitanAnimEvent

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[OverloadPhaseService]] (`FireAllClients`)
- [[TitanBossAttackService]] (`FireAllClients`)
- [[TitanSpawnerService]] (`FireAllClients`)

## Listeners

- [[AudioEngineController]] (`OnClientEvent`)
- [[TitanRigAnimator]] (`OnClientEvent`)

