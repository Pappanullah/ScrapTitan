# ScrapTitan Strike-List Laws

Permanent workspace rules enforced by `tools/release_gate.ps1` and CI.

1. **Strict Typing Everywhere:** `--!strict` MUST be on line 1 of every `src/**/*.luau` file (`MISSING_STRICT == 0`).
2. **Asphalt `rbxassetid://` Whitelist:** ONLY `src/shared/config/AsphaltPbrAssets.luau` and `src/shared/config/AsphaltAudioAssets.luau` may contain `rbxassetid://`. All other `src/` files must have `0` hits (`RBXASSETID_HITS == 0`).
3. **Luau 200-Local-Register Limit:** Never exceed the 200-local-register limit in `MainHud.luau` (`init()`) or `CombatVfxController.luau` (top-level). Split logic into module helpers or wrap scopes in `;(function(): () ... end)()`.
4. **`string.format` Escaping:** Every literal `%` inside `string.format` format strings MUST be escaped as `%%`.
5. **Zero Circular `require()`s:**
   - `WorldBuilderService` must NOT require gameplay services.
   - `DockTrophyService` must NOT require `SalvageService`.
6. **Runtime & Security Laws:**
   - `0` `GetDescendants()` calls inside `RenderStepped` or `Heartbeat`.
   - All VFX object pools must be `<= 24` instances.
   - `LightInfluence = 0` on all `SurfaceGui`s outside `_hideModelParts`.
   - `SecurityAudit` must guard every `ProximityPrompt`.
7. **Glyph Whitelist, Schema & Shell:**
   - NO glyphs or emojis in any UI/world text (user decision: looks cheap). Symbols are drawn images (ShopIcons.draw / ImageLabel). Only plain letters, digits and ordinary punctuation.
   - `SCHEMA_VERSION == 6` in `src/server/services/DataService.luau`.
   - Windows PowerShell 5.1 only (`;` and `if ($LASTEXITCODE -ne 0)` — never `&&` or `||`).
8. **Automatic Asset Sync & Studio Hydration:**
   - Whenever any `.fbx`, `.png`, or `.ogg` asset is added or modified, run `tools/sync_all.ps1` (or `tools/sync_fbx_assets.ps1`) and hydrate `ReplicatedStorage.Assets` in Studio `Edit` mode + `save_place`.
