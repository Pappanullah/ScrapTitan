---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/GadgetController.luau
loc: 145
---

# GadgetController

> **Layer:** Client Controller | **Source:** `src/client/controllers/GadgetController.luau` | **LOC:** 145 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[FeedbackController]]
- [[GadgetConfig]]
- `Remotes`

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- [[BuyGadget]] (`FireServer`)
- [[UseGadget]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- [[GadgetVfx]] (`OnClientEvent`)
- [[StateSync]] (`OnClientEvent`)

## Public API

- `GadgetController.useOrBuyGadget()`
- `GadgetController.init()`

