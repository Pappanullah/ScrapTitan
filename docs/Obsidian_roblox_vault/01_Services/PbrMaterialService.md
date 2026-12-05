---
tags: [service, server]
layer: server
status: active
source: src/server/services/PbrMaterialService.luau
loc: 162
security_audit: false
player_removing_cleanup: false
---

# PbrMaterialService

> **Layer:** Server Service | **Source:** `src/server/services/PbrMaterialService.luau` | **LOC:** 162 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AsphaltPbrAssets]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `PbrMaterialService.init()`
- `PbrMaterialService.getVariantNames()`
- `PbrMaterialService.isActive()`

