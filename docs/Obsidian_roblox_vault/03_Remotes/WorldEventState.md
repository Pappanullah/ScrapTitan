---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# WorldEventState

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[WorldEventService]] (`FireAllClients`)

## Listeners

- [[LightingController]] (`OnClientEvent`)
- [[MainHud]] (`OnClientEvent`)

