---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/CutterController.luau
loc: 348
---

# CutterController

> **Layer:** Client Controller | **Source:** `src/client/controllers/CutterController.luau` | **LOC:** 348 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[FeedbackController]]
- `Remotes`
- [[TitanConfig]]

## Referenced By

- [[AnimationController]]

## Remotes Fired (`FireServer`)

- [[CutBreakGroup]] (`FireServer`)
- [[CutterOverdrive]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- *None*

## Public API

- `CutterController.setMobileCutting()`
- `CutterController.getCurrentTarget()`
- `CutterController.isCutting()`
- `CutterController.init()`

