---
name: roblox-viral-loop
description: Design and implement viral 0-30s Roblox core loops, risk-vs-reward extraction, D1/D7 retention hooks, and fair monetization for SCRAP TITAN.
---

# SCRAP TITAN — Viral Core-Loop & Retention Skill

Use this skill whenever designing or modifying gameplay loops, progression curves, rewards, quests, or monetization in `C:\Dev\Roblox\ScrapTitan`.

## 1. 0–30s Instant-Action & 10-Second Rule (Oddblock / @momentumcash)
- **10-Second Self-Explanatory Start:** A new player joining must understand what to do within **10 seconds** without reading a single wall of text.
- **Zero empty corridors:** New players must reach their first cut, drop, and cash dopamine hit within **30 seconds**.
- **Diegetic guidance & Visual Affordances:** Use 3D beams/rings (`FtueGuideController.luau`), glowing targets, and unmistakable interactive shapes/buttons (`OnboardingConfig.FTUE_STEPS`).
- **Movement = Fun:** Prefer launch pads, catapults, and ziplines between Hub, Deep Pit, and outer zones (`CatapultService.luau`, `HoverboardService.luau`).
- **2-Friends & 30-Day Retention Test:** Every social feature should create shared teamwork/competition moments (`SquadLink`, `RaidMilestones`), not just solo players sharing a server. Avoid repetitive dead-ends.

## 2. Risk-vs.-Reward Extraction & Single Sources of Truth
- All zone cash multipliers, KO loss ratios (`KO_LOSS_RATIO = 0.35`), and anti-inflation soft-caps (`6.0 .. 18.0`) live in `src/shared/config/EconomyConfig.luau`. Never hardcode duplicate multiplier tables in services.
- All onboarding steps and daily streak multipliers live in `src/shared/config/OnboardingConfig.luau` and `src/shared/config/DailyRewardConfig.luau`.
- All co-op raid milestones and squad synergy multipliers live in `src/shared/config/CoopEventConfig.luau`.

## 3. Fair Monetization & Server-Flex
- Gamepasses (`Monetization.GAMEPASSES`) and DevProducts (`Monetization.DEV_PRODUCTS`) accelerate time or add social flex (`ServerWideEvent`, `Gift_*`) — never paywall core progression.
- **Schema Freeze:** `SCHEMA_VERSION = 6` in `src/server/services/DataService.luau` must NEVER be changed.
- Every server action triggered by a client must use `SecurityAudit.isAlive(player)`, a rate-limiter with `Players.PlayerRemoving` cleanup, and `SecurityAudit.isWithinDistance(..., 16, "<Tag>")` for `ProximityPrompt`s.
