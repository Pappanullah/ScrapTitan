---
tags: [remote, network]
layer: network
direction: "Bidirectional"
status: active
source: src/shared/network/Remotes.luau
---

# PlayEmote

> **Layer:** Network RemoteEvent | **Direction:** `Bidirectional` | **Declared in:** `src/shared/network/Remotes.luau` | **Dashboard:** [[00_Dashboard]]

## Senders

- [[EmoteController]] (`FireServer`)
- [[EmoteService]] (`FireAllClients`)

## Listeners

- [[EmoteController]] (`OnClientEvent`)
- [[EmoteService]] (`OnServerEvent`)

