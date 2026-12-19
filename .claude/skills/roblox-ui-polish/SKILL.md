---
name: roblox-ui-polish
description: Build and polish SCRAP TITAN UI/HUD components with zero overlap on 1920x477 and 1080p, responsive UIScale modals, and strict Luau register-limit compliance.
---

# SCRAP TITAN — AAA UI & HUD Polish Skill

Use this skill whenever editing `src/client/ui/MainHud.luau`, `src/client/ui/UiTheme.luau`, or any modal under `src/client/ui/`.

## 1. Luau 200-Local-Register Limit (CRITICAL)
- `MainHud.init()` is at Luau's **200-local-register limit**.
- **NEVER** declare new outer `local` variables or `local function`s inside `MainHud.init()`.
- Always define new HUD blocks as module-level helpers (`local function _initMyHud(screenGui: ScreenGui): ()`) **above** `MainHud.init()`, and call them with a single line inside `MainHud.init()`.

## 2. Theme Tokens, Contextual Offers & Responsive Modals
- Only use valid palette keys from `src/client/ui/UiTheme.luau` (`TEXT_MAIN`, `TEXT_DIM`, `ACCENT_AMBER`, `ACCENT_GOLD`, `ACCENT_CYAN`, `ACCENT_DANGER`, `ACCENT_SUCCESS`, `ACCENT_MAGENTA`, `BG_VOID`, `BG_DARK`, `BG_PANEL`, `BG_ELEVATED`, `BG_CARD`, `BG_GLASS`).
- **No Annoying Join Popups (`@momentumcash` Rule):** Never auto-open monetization/shop popups on player join. Surface targeted offers only at high-intent moments (e.g., Carry capacity full or right after losing Volatile Cargo).
- **Fast-Food Menu Hierarchy:** Keep shop cards scannable in `< 2s` (clear title, 1-line benefit, high-contrast price/CTA button).
- All modals must use `UiTheme.createModalShell(...)` so `UiTheme.computeResponsiveModalScale(targetW, targetH, viewportSize)` (`0.52..1.0`) prevents top/bottom clipping on `1920x477` Studio viewports and mobile screens.
- Use `Enum.TextTruncate.AtEnd` on dynamic labels and `LightInfluence = 0` on every `SurfaceGui` and `BillboardGui`.

## 3. Glyph Whitelist & `string.format` Safety
- NO glyphs or emojis in text at all (also not ⚙ ■ ◈ ✓ ⇄ ⚡ ★ ◆). Use drawn icons (ShopIcons.draw / ImageLabel). tests/run_all.luau check 14 enforces this.
- Escape every literal `%` inside `string.format(...)` as `%%` (and keep normal `%` outside `string.format`).
