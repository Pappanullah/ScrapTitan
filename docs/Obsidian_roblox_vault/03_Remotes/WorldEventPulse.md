---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# WorldEventPulse

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[DockService]] (`FireClient`)
- [[OverloadPhaseService]] (`FireAllClients`)
- [[TitanSpawnerService]] (`FireAllClients`)
- [[WorldEventService]] (`FireAllClients`)

## Listeners

- [[AudioEngineController]] (`OnClientEvent`)
- [[CombatVfxController]] (`OnClientEvent`)
- [[FeedbackController]] (`OnClientEvent`)

