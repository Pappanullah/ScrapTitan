---
tags: [remote, network]
layer: network
direction: "Server -> Client"
status: active
source: src/shared/network/Remotes.luau
---

# CoreAlarmState

> **Layer:** Network RemoteEvent | **Direction:** `Server -> Client` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[CoreAlarmService]] (`FireAllClients, FireClient`)

## Listeners

- [[AudioEngineController]] (`OnClientEvent`)
- [[FeedbackController]] (`OnClientEvent`)
- [[LightingController]] (`OnClientEvent`)
- [[SabotageController]] (`OnClientEvent`)

