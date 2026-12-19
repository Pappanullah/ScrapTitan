# SCRAP TITAN — UI Style Bible & Top-10 UX Blueprint

**Status:** Phase 2 & 3 Design-System (noch kein neuer UI-Code — erst Abnahme der Gemini-Referenzen in `docs/ui_redesign/eingang/`)
**Basis-Commit:** `cb5464d` (`andere-liga`) · **Vorher-Backup-Tag:** `backup-vor-ui-reset` (`8f435b0`)
**Gesetze:** 100 % eigene Gestaltung (keine Eier, keine fremden Namen/Marken/Icons), `SCHEMA_VERSION = 6`, `≥ 48×48 px` Touch-Ziele, `≥ 14 px` Schrift, `≤ 20–25 %` belegte Handy-HUD-Fläche (`75 %+` freier 3D-Viewport), `DE/EN` via `Translations.luau`, `ReducedMotion` & `LowVfxMode` Pflicht.

---

## 1. Top-10-Roblox-Benchmark → Konkrete SCRAP-TITAN-UX-Übersetzung

| # | Spiel (Benchmark) | Psychologisches / Ergonomisches Prinzip | Konkrete Übersetzung in SCRAP TITAN |
| :-: | --- | --- | --- |
| 1 | **Steal An Egg** *(14M+ Peak)* | Laute, sofort lesbare **Rarity-Hierarchie** (Sunburst-Strahlen, fette Farbrahmen, Puls-Glow), **Live-Restock-Timer**, laute Multiplikator-Sichtbarkeit (`x1.3`, `x4.0`) & großer Primary-CTA unten rechts. | 5-stufige **Scrap-Rarity-Karten** mit einfärbbaren Sunburst-Strahlen (`Common` → `Mythical`), Live-Deal-/Rotation-Timer im Shop, sichtbarer Cash-/Rebirth-Multiplikator (`x1.3`) in der Player-Card und schräger **`CUT [E]`**-Button + **`Auto: ON`**-Toggle unten rechts. |
| 2 | **Steal a Brainrot** *(13M+ Peak)* | Extrem schneller Dopamin-Loop: jeder Fortschritt sofort als fette, kontrastreiche Zahl mit schwarzer Comic-Outline lesbar. | Animierte Cash-/Goldschrauben-Counter, `x2`-Multiplikator-Badges auf Active-Boost-Bubbles und knackige Popup-Zahlen ohne Textwände. |
| 3 | **Blox Fruits** *(~66B Visits)* | Klare **Zonen-, Boss- & Mastery-Balken**, kompakte **Active-Boost-Timer-Bubbles** rechts, Null-Clutter während des Kampfes. | Titan-/Boss-Balken oben Mitte; runde Boost-Bubbles mit Restzeit (`12:21`, `03:32`) rechts unter der Starter-Card; Neben-Widgets dimmen im aktiven Schnitt/Boss-Kampf automatisch weg. |
| 4 | **Adopt Me!** | Suchtfördernde **Collection-/Index-Psychologie** (`?`-Silhouetten + sichtbare **Permanent-Belohnung**), sicheres **2-Spalten-Trade-Fenster** & **1-Klick `Equip Best`**. | Index-Tabs (`Teile`, `Kerne`, `Gegner`, `Bosse`, `Begleiter`) mit dunklen Stud-Silhouetten `?` und Belohnungsleiste (*„Finde alle 18 Teile → x1.5 Luck dauerhaft“*); `Equip Best` in Begleiter/Drohnen; 2-Spalten-Trade (FeatureFlag-ready) mit doppelter Bestätigung. |
| 5 | **Brookhaven RP** *(~90B Visits)* | **1-Klick-Verständlichkeit für 8–12-Jährige** ohne verschachtelte Tech-Menüs. | Jedes Hauptsystem hat ein sofort erkennbares 3D-Comic-Icon + 1-Wort-Label (`Pets`, `Index`, `Shop`, `Pass`, `Rebirth`, `Daily`). |
| 6 | **99 Nights in the Forest** *(7M+ Peak)* | Atmosphärisches **Risiko-Feedback** ohne die Spielfigur zu verdecken. | Subtile Gefahren-Vignette am Bildschirmrand bei Boss-Angriffen, kompakte Warn-Banner unter dem Boss-Balken (niemals über dem Avatar). |
| 7 | **Murder Mystery 2** | **3D-Treppchen-Podium (Platz 1–2–3)** mit Krone als Statussymbol & klare Skin-/Inventar-Vorschau. | Leaderboard-Screen mit goldenem Platz-1-Podest (Krone), silbernem Platz 2, bronzenem Platz 3 + Scroll-Liste Platz 4+ und blau hervorgehobener `You`-Zeile. |
| 8 | **Fish It!** | Entspannender **„Noch-ein-Versuch“-Flow** mit runden **Playtime-Reward-Ringen** (nächste Gratis-Belohnung immer greifbar). | 8 kreisförmige Radial-Progress-Ringe (`Ready! / Claim` leuchtet hellgrün + `Claim All`-Button), sanfte Sound-Steigerung und Münzflug in die Cash-Pill. |
| 9 | **RIVALS** | **Snappy 60-FPS-Micro-Interactions** (< 16 ms Feedback, Squash/Stretch, Hit-Confirm, scharfer Kontrast). | Einheitliche `TweenService`-Juice-Engine (`Back.Out`, Hover-Tilt `±2°`, Click-Squash `0.93×`, Dock-Popout, `0.92..1.08` Anti-Repeat-Pitch). |
| 10 | **+1 Speed Keyboard Escape** | **Sichtbare, eskalierende Zahlen-Motivation** direkt im Blickfeld (< 60s zum nächsten Ziel). | Multiplikator-Pill + kompakter 2-Slot-Quest-Tracker links mit Fortschrittsbalken und 1-Klick `GO`-Magnetpfeil. |

### 6 Eigenständige „Outside-the-Box“-Upgrades
1. **Kontext-intelligentes Kampf-HUD:** Beim aktiven Schneiden oder Boss-Angriff fahren Quest-Box & Starter-Pack-Card weich zurück (`GroupTransparency` / Slide) → **85 %+ freier Blick** auf den Kampf.
2. **Diegetische 2D ↔ 3D-Icon-Brücke:** Dieselben Icons (Verkaufsstand-Korb, Schmiede-Schlüssel, Drohnen-Pfote, Zonen-Kompass) erscheinen im 2D-HUD **und** auf den 3D-Insel-Schildern.
3. **1-Klick „Next Goal“-Magnet (`GO`-Button):** Jeder Quest-Eintrag besitzt einen echten `GO`-Button, der den 3D-Wegpfeil direkt zum Ziel (Titan, Zone, Shop, Dock) aktiviert.
4. **Zero-Spam Red-Dot-Badges:** Rote Kreise (`1`, `3`, `!`) erscheinen **nur**, wenn eine kostenlose Belohnung abholbereit oder ein Upgrade sofort kaufbar ist.
5. **Celebration- & Unlock-Momente:** Rarity-Sunburst-Banner + Konfetti/Funken + Fanfare bei Boss-Kill, neuer Zone, Rebirth, Tag-7-Jackpot oder Index-Set-Abschluss (`ReducedMotion`-kompatibel).
6. **Mobile-First + Gamepad-Ergonomie:** Daumenzonen unten links/rechts, automatische Breakpoints (`Compact Mobile < 750 px` / `Desktop` / `Ultrawide`), Shortcuts (`E`, `B`, `N`, `M`, `Esc`) & Gamepad (`B` schließt, `LB`/`RB` wechselt Tabs).

---

## 2. Visuelle Tokens, Typografie & Geometrie

### Farbpalette (Midnight-Navy + fette Comic-Outlines + klare Akzente)
| Token | Hex | RGB | Einsatz |
| --- | --- | --- | --- |
| `OUTLINE` | `#0C0E18` | `12, 14, 24` | 3–4 px harte Comic-Rahmen um jedes Panel, jeden Button & jedes Icon |
| `BG_VOID` | `#121526` | `18, 21, 38` | Tiefster Hintergrund / leere Slots / Modal-Backdrop |
| `BG_PANEL` | `#171A2E` | `23, 26, 46` | Haupt-Fensterkörper (mit subtiler Stud-Kacheltextur) |
| `BG_CARD` | `#1E223D` | `30, 34, 61` | Karten, Quest-Zeilen, Liste |
| `BG_ELEVATED` | `#262B4E` | `38, 43, 78` | Aktive Zeilen, Hover-Zustand |
| `TEXT_MAIN` | `#FFFFFF` | `255, 255, 255` | Primärtext (Kontrast ≥ 14:1 auf `BG_PANEL`) |
| `TEXT_DIM` | `#C4CEE8` | `196, 206, 232` | Sekundärtext (Kontrast ≥ 8.5:1 auf `BG_PANEL`) |
| `ACCENT_CASH` | `#43D959` | `67, 217, 89` | Cash-Pill, `Claim`, `Accept`, `Redeem`, `Ready!` |
| `ACCENT_SCREW` | `#2EC8FF` | `46, 200, 255` | Goldschrauben/Gems-Pill, `Index`, `Playtime`, `Go`, `You`-Zeile |
| `ACCENT_GOLD` | `#FFD23F` | `255, 210, 63` | `Quests`, `Pass`, `Leaderboard`, `CUT [E]`, Tag-7-Jackpot |
| `ACCENT_SHOP` | `#FF4C5E` | `255, 76, 94` | `Shop`-Ribbon, `Decline`, `Delete`, `Reset`, Red-Dot-Badge |
| `ACCENT_MECH` | `#B56BFF` | `181, 107, 255` | `Pets/Drohnen`, `Codes`, `Starter Pack` |
| `ACCENT_REBIRTH` | `#FF4DA6` | `255, 77, 166` | `Rebirth`-Ribbon & CTA |
| `ACCENT_DAILY` | `#6CEB3B` | `108, 235, 59` | `Daily Rewards` & `Trade` |
| `ACCENT_STEEL` | `#8F9BC0` | `143, 155, 192` | `Menu` & `Settings` |

### 5 Rarity-Farbstufen (für Sunburst-Karten & Glow-Rahmen)
| Rarity | Basis-Farbe | Sunburst-Tint | Rahmen |
| --- | --- | --- | --- |
| **Common** | `#B8C2D6` | `#E6EBF5` | `#7A859C` |
| **Rare** | `#2EC8FF` | `#6EE0FF` | `#1296D4` |
| **Epic** | `#A855F7` | `#C98BFF` | `#7E22CE` |
| **Legendary** | `#FFB020` | `#FFD966` | `#D97706` |
| **Mythical** | `#FF3B9A` | `#FF78BC` | `#C2186A` |

### Typografie & Geometrie-Regeln
- **Display-Font (Titel, Zahlen, Ribbon-Header, CTAs):** `Enum.Font.FredokaOne` / `Enum.Font.GothamBlack`, `UIStroke` in `#0C0E18` (`Thickness = 2–3 px`), dezenter Drop-Shadow (`+2 px Y`).
- **Body-Font (Labels, Stats, Beschreibungen):** `Enum.Font.GothamBold` / `GothamMedium`, effektive Größe **≥ 14 px** am Handy, überall `TextTruncate.AtEnd`.
- **Slant-Sprache:** Einheitlich **`-6°` bis `-8°`** Neigung (`Rotation = -6` oder schräges 9-Slice-Sprite) für Header-Ribbons, primäre CTAs (`Claim`, `CUT [E]`, `Redeem`) und den Close-`X`-Knopf.
- **Stud-/Nieten-Kachel:** Subtile graustufen-tintbare Kacheltextur (`TileSize = 48×48 px`, `ImageTransparency = 0.88–0.92`) über allen dunklen Panels und Fortschrittsbalken.
- **9-Slice-Rahmen:** Scharfe Comic-Panels mit `3–4 px` Außenlinie (`#0C0E18`), innerem `1–2 px` Lichtsaum (`rgba(255,255,255,0.12)`) und `10–14 px` Corner-Radius.
- **Ergonomie-Grenzen:** Touch-Ziele **≥ 48×48 px**, Abstand zwischen Buttons **≥ 8 px**, HUD-Gesamtfläche am Handy (`667×375`) **≤ 20–25 %**.

---

## 3. Vollständige 16-Screen-Zuordnung (SCRAP TITAN ↔ Bestehende Services)

| # | Screen / Overlay | Akzent-Ribbon | Bestehendes Backend / Modul | Besonderheit / FeatureFlag |
| :-: | --- | --- | --- | --- |
| 1 | **Haupt-HUD** | — | `StartHud`, `MainHud`, `NextGoalPill`, `BossBarController` | Player-Card + XP/Rebirth (`x1.3`), 2-Slot-Quest-Tracker + `More`, `Daily`-Icon, Cash- & Goldschrauben-Pills (`+`), Starter-Pack-Card (nur wenn ID > 0 / Studio-Preview), Boost-Timer-Bubbles, 5-Slot-Bottom-Dock, schräger `CUT [E]` + `Auto: ON`. |
| 2 | **Shop** | `#FF4C5E` | `ShopWindow`, `UpgradeService`, `BoostService`, `MonetizationService` | Vertikale Icon-Tabs links: `Cutter/Upgrades`, `Boosts`, `Drones/Gear`, `Passes`; Stock-/Rotation-Timer; 3-Spalten-Sunburst-Karten. |
| 3 | **Begleiter (Pets & Drohnen)** | `#B56BFF` | `DroneWindow`, `PetService`, `CompanionDroneService`, `DroneFusionService` | Grid mit Level + Multiplikator (`x4.0`), `Equip Best`, `Fuse/Delete`; rechtes Detail-Panel mit Rarity-Banner & Stats. |
| 4 | **Sammlung / Index** | `#2EC8FF` | `IndexWindow`, `AchievementService` | Tabs: `Titan-Teile`, `Kerne`, `Gegner`, `Bosse`, `Begleiter`; Stud-Grid mit `?`-Silhouetten + **Set-Belohnungsleiste** (*„Finde alle X → permanenter Bonus“*). |
| 5 | **Season Pass** | `#FFD23F` | `SeasonPassModal`, `SeasonPassService` | Dual-Track `Free`/`Premium`, Tier-XP-Balken, Claimed-Haken, aktive grüne Highlight-Box, Schloss-Icons (gekoppelt an `FeatureFlags.SEASON_PASS`). |
| 6 | **Rebirth & Talente** | `#FF4DA6` | `SkillWindow`, `RebirthService`, `SkillTreeService` | `Now → Next` Vergleichskarten, 2-Spalten-Liste (`Behältst du` vs. `Wird zurückgesetzt`), Fortschrittsbalken + dicker `Rebirth`-CTA; Tab-Wechsel zu Talenten. |
| 7 | **Menu-Hub („Mehr“)** | `#8F9BC0` | `StartHud` Mehr-Overlay | Kompaktes 5-Karten-Overlay: `Playtime`, `Codes`, `Leaderboard`, `Trade/Crew`, `Settings`. |
| 8 | **Daily Rewards** | `#6CEB3B` | `DailyWindow`, `DailyRewardService` | 7-Tage-Streak-Leiste + 6 Tageskarten + doppelt breite **Tag-7-Jackpot-Karte** mit Sunburst-Glow + Countdown. |
| 9 | **Quests & Aufgaben** | `#FFD23F` | `QuestWindow`, `QuestService`, `QuestRotation` | Tabs: `Heute` / `Woche` / `Jagd`, Reset-Timer, horizontale Karten mit Icon, Belohnung & `Claim` / **`GO`** / `✓ Done`. |
| 10 | **Playtime Rewards** | `#2EC8FF` | `PlaytimeGiftHud`, `PlaytimeGiftService` | 8 runde **Radial-Progress-Ringe** mit Live-Timer, grüne `Ready! / Claim`-Karten + `Claim All`. |
| 11 | **Codes** | `#B56BFF` | `QuestWindow` (Codes-Tab), `MonetizationService` | Textbox + fetter grüner `Redeem`-Button + Live-Feedback + `Eingelöste Codes`-Liste. |
| 12 | **Leaderboard** | `#FFD23F` | `LeaderboardService` | Tabs: `Cash` / `Rebirths` / `Playtime`, **3D-Treppchen-Podium Platz 1–2–3** mit Krone + Scroll-Liste Platz 4+ + blaue `You`-Zeile. |
| 13 | **Trade / Co-op** | `#6CEB3B` | `TradeModal`, `TradeService`, `CrewService` | 2-Spalten-Fenster `Du` vs. `Spieler`, Ready-Haken, Sicherheits-Hinweis, `Decline`/`Accept` (gekoppelt an `FeatureFlags.TRADE`). |
| 14 | **Settings** | `#8F9BC0` | `SettingsWindow`, `PlayerSettingsService`, `LanguageController` | `Music`- & `SFX`-Slider mit `%`, 2-Spalten-Toggles (`Benachrichtigungen`, `Sparmodus`, `Fremde Begleiter`, `Animationen überspringen`, `Handelsanfragen`, `Ruhige Bilder`, `DE/EN`), Version-Footer + `Reset`. |
| 15 | **Weltkarte (`ZoneMap`)** | `#2EC8FF` | `ZoneMapWindow`, `ZoneTravelService`, `WorldConfig` | 10 Zonen-Inseln im Chunky-Studs-Stil mit Freischalt-Status, Multiplikator & 1-Klick-Reise. |
| 16 | **Ausrüstung (`Gear`) & Overlays** | `#FFB020` | `GearService`, `ContextOfferHud`, `ComboBannerHud` | 6 Ausrüstungsteile × 5 Stufen + Boss-/Titan-Sieg-Banner + faire Kontext-Offer-Karte (nie beim Join). |

---

## 4. Motion-, Micro-Interaction- & Audio-Juice-Spezifikation

| Interaktion | Tween / Verhalten | Dauer & Easing | Guard |
| --- | --- | --- | --- |
| **Fenster öffnen** | Backdrop Fade `0 → 0.52`, Scale `0.86 → 1.0` | `0.22 s`, `Enum.EasingStyle.Back`, `Out` | `ReducedMotion` → `0.10 s` Fade |
| **Fenster schließen** | Scale `1.0 → 0.90`, Backdrop Fade `→ 0` | `0.14 s`, `Enum.EasingStyle.Quad`, `In` | `ReducedMotion` → sofort |
| **Bottom-Dock Tab-Popout** | Aktives Icon hebt sich `-10 px`, Scale `1.12×`, Soft-Glow | `0.18 s`, `Back.Out` | `ReducedMotion` → nur Highlight |
| **Button Hover** | Scale `1.06×`, Tilt `±2°` | `0.10 s`, `Quad.Out` | `LowVfxMode` / Touch skip |
| **Button Click** | Squash `0.93×` → Rückfedern `1.0×` | `0.06 s` + `0.14 s` `Back.Out` | — |
| **Claim-Ready-Puls** | Scale `1.0 ↔ 1.045`, Border-Glow | `1.1 s` Sine-Loop | `ReducedMotion` → statischer Glow |
| **Rarity-Gleam-Sweep** | Diagonaler Glanz-Streifen unter Text-Ebene | `0.55 s` bei Hover/Open | `LowVfxMode` → aus |
| **Währungs-Counter** | Rollendes Hochzählen (`Lerp`) + Münzflug in Cash-Pill | `0.35 s` | `LowVfxMode` → kein Münzflug |
| **Kampf-Auto-Dim** | Quest-Box & Starter-Card dimmen auf `0.18` / sliden weg | `0.25 s` `Quad.Out` | nur während aktivem Cut/Boss |
| **UI-Audio** | Click, Hover, Open, Claim, Error (`0.92..1.08` Anti-Repeat-Pitch) | Sofort (< 16 ms) | `MuteAudio` respektiert |
