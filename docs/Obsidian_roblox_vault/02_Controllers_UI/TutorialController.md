---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/TutorialController.luau
loc: 326
---

# TutorialController

> **Layer:** Client Controller | **Source:** `src/client/controllers/TutorialController.luau` | **LOC:** 326 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[FeedbackController]]
- `Remotes`
- [[TitanConfig]]
- [[UiTheme]]

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- [[SkipTutorial]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- [[StateSync]] (`OnClientEvent`)
- [[TutorialComplete]] (`OnClientEvent`)

## Public API

- `TutorialController.init()`

