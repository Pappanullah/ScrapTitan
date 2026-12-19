# UI-Redesign — Studs UI Design System

Verknüpft mit: [[Systemkarte]]

## Überblick
Das neue UI-System orientiert sich an der **Studs UI Style Bible** (`docs/ui_redesign/UI_STYLE_BIBLE.md`):
- **Palette:** Midnight-Navy `#171A2E`, dicke `#0C0E18`-Outlines (`UIStroke`), Stud-Kachel-Hintergrund, schräge Header-Ribbons mit Nieten, Rarity-Sunbursts und glänzende Buttons.
- **Zentrale Bausteine:**
  - `src/client/ui/hud/StudsUiKit.luau` — Palette, `addOutline`, `applyStudBackdrop`, `applyButtonGloss`, `createIcon`, `createSunburst`, `createRibbonHeader`, `attachMotion`.
  - `src/shared/config/AsphaltUiAssets.luau` — Whitelist-Registry für **44/44** Open-Cloud-Asphalt-UI-Assets (16 Core-Icons, 22 Gameplay-Icons, 6 9-Slice/Pattern-Texturen).

## Pass 2 — Verbesserungen
- **Main HUD (`StartHud.luau`):** `StartTopMenuBtn` verbreitert (`148×42`, `PaddingLeft = 36`), damit `icon_settings` Abstand zu `MENU [N]` hat.
- **Side-Buttons Desktop (`ZoneMapController`, `GearController`, `CollectionController`, `DevConsoleController`):** Auf Desktop sauber nach unten links verlegt (`Y = 1, -12`) mit Studs-Outline/Gloss/Motion — 0 Overlap mit `StartDailyBtn`.
- **PlaytimeGiftHud (`PlaytimeGiftHud.luau`):** Neben dem Zahnrad oben rechts (`1, -72, 0, 16`) mit `icon_playtime` im Studs-Look.
- **DailyWindow (`DailyWindow.luau`):** 7-Segment-Streak-Leiste oben, 6 kompakte Tageskarten, doppelbreite **Tag-7-Jackpot-Karte** mit goldenem Sunburst und `icon_crate_legendary`.
- **DroneWindow (`DroneWindow.luau`):** Echte Asphalt-Icons (`icon_magnet`, `icon_cutter_t2`, `icon_boost_luck`, `icon_vip_crown`) mit Sunburst-Headern.
- **IndexWindow (`IndexWindow.luau`):** Sunburst hinter entdeckten Teilen, dunkles Stud-Raster hinter unentdeckten `?`-Silhouetten, gold-umrandete Permanent-Bonus-Leiste unten.
- **SkillWindow (`SkillWindow.luau`):** `JETZT → NÄCHSTER`-Vergleichskarten im `NEUSTART`-Reiter mit Sunburst und Gloss-Buttons.
- **QuestWindow (`QuestWindow.luau`):** Sunburst-Header auf Tages-, Wochen- und Goldschrauben-Karten + Gloss-Buttons.
- **Translations (`Translations.luau`):** `Rost-Krake` → `Rust Kraken` und Hangar-Hype-Pattern ergänzt.
