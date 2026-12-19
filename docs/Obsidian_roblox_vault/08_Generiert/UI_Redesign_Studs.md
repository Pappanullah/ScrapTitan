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

## Pass 3 — Sekundär-Modals
- **ZoneMapWindow (`ZoneMapWindow.luau`):** Studs-Ozean-Backdrop, umrandete Gloss-Inselknoten mit goldenem Ring für den aktuellen Standort und Motion-Buttons.
- **Werkstatt (`GearController.luau`):** Material-Leiste im Studs-Panel, `40×40` Asphalt-Icon-Badges pro Ausrüstungsteil und Gloss/Motion-Upgrade-Buttons.
- **Begleiter / Gegner / Erfolge (`CollectionController.luau`):** Farbige Pet-Badges (`icon_pets`), Boss-/Gegner-Badges (`icon_boss_kraken` / `icon_combo_flame`), Erfolgs-Header (`icon_leaderboard`) und Gloss/Motion-Buttons.
- **Optionen (`SettingsWindow.luau`):** Studs-Backdrop auf allen Einstellungs-Zeilen und Gloss/Motion-Sprachbutton.
- **Starterpaket (`StarterPackWindow.luau`):** Goldener Sunburst + `icon_gift_box` statt prozeduralem Icon + Gloss/Motion-Buttons.
- **Stil (`StyleWindow.luau`):** Sunburst-Swatches mit Outline auf Dock-Skins und Gloss/Motion-Buttons auf Skins & Titeln.

## Paket 5 — Roblox Storefront Pack (`docs/ui_redesign/storefront/`)
Fertig exportiert in exakten Roblox-Creator-Hub-Maßen (0 Text, 0 Wasserzeichen, 100 % eigenständig):
- `promo_game_icon.png` (`1024×1024`) — Game Icon (Rust Kraken + Plasma-Cutter + Sunburst)
- `promo_thumb_01_titan_cut.png` (`1920×1080`) — Thumbnail 1 (First Cut Action)
- `promo_thumb_02_scrap_island.png` (`1920×1080`) — Thumbnail 2 (Living Scrap Island)
- `promo_thumb_03_boss_raid.png` (`1920×1080`) — Thumbnail 3 (3-Player Co-op Boss Raid & Mythic Chest)

## Paket 6 & 7 — Vollständige Ikonografie & Motion-Engine (`62/62` Asphalt-UI-Assets)
- **Glyph-Whitelist entfernt:** Ersetzt durch die verbindliche Regel **„Echte PNG-Icons statt Text-Glyphen“** in `CLAUDE.md`, `.claude/rules/scraptitan-laws.md` und `tests/run_all.luau`. Alle 4 Bottom-Left-Buttons (`MAP`, `GEAR`, `BOOK`, `DEV`) nutzen jetzt echte Asphalt-Icons.
- **8 individuelle Begleiter-Icons (`icon_pet_zahni` .. `icon_pet_goldi`)** live in `CollectionController.luau` + neuer **`Beste ausrüsten`**-Button + `tex_checkmark_stamp`.
- **4 Material-Icons (`icon_mat_gear`, `icon_mat_sand`, `icon_mat_bog`, `icon_mat_boss_shard`)** live in `GearController.luau`.
- **6 neue UI-Texturen:** `tex_bar_stripes`, `tex_card_shimmer`, `tex_ui_sparkle`, `tex_danger_vignette`, `tex_checkmark_stamp`, `tex_badge_ribbon_hot`.
- **StudsUiKit Motion-Engine:** `applyBarStripes`, `createCheckmark`, `playCoinBurst` (gepoolt `<= 12`, `ReducedMotion`-sicher).
- **Modal-Feinschliff:** `ZoneMapWindow` (Verbindungslinien + `icon_status_lock`), `SkillWindow` (2-Spalten `Behältst du` / `Wird zurückgesetzt` + Stripes), `DailyWindow` (Coin-Burst + Stripes), `BoostPage` (Sunburst + echte Boost-Icons).

## Etappe 2 — Paket 6B/7B (`76/76` UI-Assets), Playtime-Modal & 2-Spalten-Pet-Studio
- **14 neue Icons (`76/76` in `AsphaltUiAssets.luau`):** 10 Zonen-Embleme (`icon_zone_harbor` .. `icon_zone_secret`) + 4 Combat-/Event-Icons (`icon_skull_boss`, `icon_bounty_target`, `icon_coop_squad`, `icon_trophy_cup`).
- **Playtime-Rewards-Modal (`PlaytimeRewardsWindow.luau` + `PlaytimeGiftHud.luau`):** Klickbare `Bonus`-Pill mit `tex_radial_ring` öffnet 8 Zeitstufen im 4×2-Grid.
- **2-Spalten-Pet-Studio (`CollectionController.luau`):** Links 2×4-Grid mit allen 8 `icon_pet_*`, rechts Detail-Vorschau-Karte mit Sunburst, Material-Icon und Gloss-Buttons.
- **10-Zonen-Karte (`ZoneMapWindow.luau`):** Überlappungsfreie feste Kartenpositionen, alle 10 Zonen-Icons, Multiplikator-Chips (`1.0×`..`10×`) und Verbindungslinien.
- **Boss-HP-Bar (`MainHud.luau`), Shop (`ShopWindow.luau`), Skills (`SkillWindow.luau`), Dock (`StartHud.luau`):** `icon_boss_kraken`, `tex_bar_stripes`, Phasen-Ticks (`25/50/75%`), `TIPP`-Ribbon + Coin-Burst, Tier-Verbindungspfeile, Active-Dock-Highlight.

## Overhaul 81 & 82 — Zero-Glyph-Sweep, Damage-Trail & Low-HP-Vignette
- **Zero-Glyph-Sweep:** Alle verbleibenden Text-Symbole (`★`, `◆`, `✓`, `■`) aus `MainHud`, `DroneWindow`, `SkillWindow`, `StyleWindow`, `QuestWindow`, `DailyWindow` (`tex_checkmark_stamp`!) und `CollectionController` entfernt.
- **Boss-HP-Bar Damage-Trail (`MainHud.luau`):** Verzögerter weißer Nachlaufbalken (`0.35s`) hinter dem HP-Fill (0 neue äußere `local`s in `init()`).
- **Low-HP Danger-Vignette (`StartHud.luau`):** `tex_danger_vignette` blendet unter `35%` HP sanft ein (`LowVfxMode`-sicher).






## Overhaul 83 & 84 — Zero-Glyph-Guard, Zonen-Titelkarte & ZoneMap-Abnahme
- `ZoneAtmosphereController.luau`: kompakte Studs-Zonen-Titelkarte mit echtem Zonen-PNG-Icon + Loot-Faktor (`ReducedMotion`-sicher) & genau 1 leichtgewichtiger Client-Ambient-`ParticleEmitter` (`LowVfxMode`-sicher).
- `ExoCutterVisualService.luau` & `ExoVisualService.luau`: eskalierende `T1→T4` Partikel-Signaturen (+ `Trail` ab Tier 3).
- `AudioEngineController.luau`: musikalische Combo-Pitch-Staffelung (`0.92 → 1.36`, Reset nach `1.4s`).
- `DockMarkerController.luau`: `Infinite yield` auf `ScrapTitanArena` behoben (`FindFirstChild` + `ChildAdded`).
- `ZoneMapWindow.luau`: 2-Reihen-Layout live abgenommen (`0` Text-Berührungen zwischen `Sky Archipelago` und `Neon City Ruins`).
- Lune Checks **36–38** aktiv (`38/38 PASS`): Zero-Glyph-Guard, Boss-Mesh-Parität (`12/12`), No-Infinite-Yield-Guard.
