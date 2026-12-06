---
tags: [service, server]
layer: server
status: active
source: src/server/services/AssetHydratorService.luau
loc: 82
security_audit: false
player_removing_cleanup: false
---

# AssetHydratorService

> **Layer:** Server Service | **Source:** `src/server/services/AssetHydratorService.luau` | **LOC:** 82 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AssetRegistry]]
- [[FbxAssetIds]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `AssetHydratorService.hydrateAll()`
- `AssetHydratorService.init()`

