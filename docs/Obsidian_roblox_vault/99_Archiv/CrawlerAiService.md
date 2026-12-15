---
tags: [service, server]
layer: server
status: active
source: src/server/services/CrawlerAiService.luau
loc: 321
security_audit: false
player_removing_cleanup: false
---

# CrawlerAiService

> **Layer:** Server Service | **Source:** `src/server/services/CrawlerAiService.luau` | **LOC:** 321 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AssetRegistry]]
- [[CarryService]]
- [[MutationConfig]]
- [[PlayerDataService]]
- [[TitanConfig]]

## Referenced By

- [[SalvageService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `CrawlerAiService.damageCrawler()`
- `CrawlerAiService.startSwarm()`
- `CrawlerAiService.stopSwarm()`
- `CrawlerAiService.init()`

