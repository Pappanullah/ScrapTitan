---
name: roblox-combat-juice
description: Implement high-impact Roblox combat VFX, boss phases, camera/FOV punch, and spatial audio in SCRAP TITAN without frame drops or memory leaks.
---

# SCRAP TITAN — Combat Juice, Boss Phases & VFX Performance Skill

Use this skill whenever editing `src/client/controllers/CombatVfxController.luau`, `FeedbackController.luau`, `TitanRigAnimator.luau`, `TitanBossAttackService.luau`, or `TitanShieldService.luau`.

## 1. Frame-Loop & Pool Hard Limits
- **0 `GetDescendants()`** calls inside `RenderStepped` or `Heartbeat` (cache references on spawn/init).
- Keep every VFX object pool `MAX_* <= 24` instances.
- Wrap new top-level blocks in `CombatVfxController.luau` inside `;(function(): () ... end)()` (with leading semicolon) to respect Luau's 200-local-register limit.
- Always respect player settings attributes: `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers`.
- Use `require(Shared:WaitForChild("utils"):WaitForChild("Trove"))` for connection/instance cleanup (never `Packages.Trove`).

## 2. Audio & Asset Rules
- **0 `rbxassetid://`** outside `src/shared/config/AsphaltPbrAssets.luau` and `src/shared/config/AsphaltAudioAssets.luau`.
- Resolve all custom SFX through `AsphaltAudioAssets.resolveSoundId(key, fallbackBuiltIn)` or `rbxasset://sounds/`.
- **Anti-Fatigue Pitch Randomization (`@momentumcash` Rule):** Always randomize pitch on repetitive hit, footstep, cut-tick, and pickup sounds between `0.92` and `1.08` so the exact same sound never plays identically twice in a row.
- All character-welded attachments (exo-packs, carried cores, cutters, temporary super-weapons) must set `Massless = true`, `CanCollide = false`, `CanQuery = false`, `Anchored = false` + `WeldConstraint`.

## 3. Boss Phases & Telegraphs
- Use `BossPhaseConfig` (`resolvePhase`, `getPhaseSpec`, `computeWeakpointComboMult`) for phase scaling (`ArmoredSiege`, `OverchargeSurge`, `AbyssalMeltdown`).
- Every boss special attack must have a clear ground/audio telegraph before damage and reward dodging/countering (`BossCounterWindowUntil`).
