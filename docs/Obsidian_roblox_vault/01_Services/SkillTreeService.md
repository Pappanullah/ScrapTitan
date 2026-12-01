---
tags: [service, server]
layer: server
status: active
source: src/server/services/SkillTreeService.luau
loc: 118
security_audit: true
player_removing_cleanup: true
---

# SkillTreeService

> **Layer:** Server Service | **Source:** `src/server/services/SkillTreeService.luau` | **LOC:** 118 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[SkillTreeConfig]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[RespecSkills]] (`OnServerEvent`)
- [[UnlockSkill]] (`OnServerEvent`)

## Public API

- `SkillTreeService.setBonusSocketCallback()`
- `SkillTreeService.init()`

