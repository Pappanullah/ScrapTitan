---
tags: [client, ui]
layer: client
status: active
source: src/client/ui/ShopModal.luau
loc: 415
---

# ShopModal

> **Layer:** Client UI Module | **Source:** `src/client/ui/ShopModal.luau` | **LOC:** 415 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[GadgetConfig]]
- [[Monetization]]
- `Remotes`
- [[ToolTiers]]
- [[UiTheme]]
- [[Upgrades]]

## Referenced By

- [[MainHud]]

## Remotes Fired (`FireServer`)

- [[BuyDockDefense]] (`FireServer`)
- [[BuyGadget]] (`FireServer`)
- [[BuyUpgrade]] (`FireServer`)
- [[FuseCores]] (`FireServer`)
- [[RedeemCode]] (`FireServer`)
- [[SetGiftTarget]] (`FireServer`)
- [[UseGadget]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- *None*

## Public API

- `ShopModal.create()`

