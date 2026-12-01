---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/HoverboardController.luau
loc: 59
---

# HoverboardController

> **Layer:** Client Controller | **Source:** `src/client/controllers/HoverboardController.luau` | **LOC:** 59 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[FeedbackController]]
- `Remotes`

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- [[ToggleHoverboard]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- [[HoverboardState]] (`OnClientEvent`)

## Public API

- `HoverboardController.init()`

