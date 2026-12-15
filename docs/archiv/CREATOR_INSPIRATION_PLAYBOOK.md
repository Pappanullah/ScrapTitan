# CREATOR INSPIRATION PLAYBOOK — `@momentumcash` (34 Clips Audio-Analyse) & `@oddblockstudios` → SCRAP TITAN

Vollständige Auswertung aller **34 heruntergeladenen & angehörten `@momentumcash`-TikTok-Clips** (Audio-Batch 1–4) sowie der **`@oddblockstudios`**-Spiele (*Spear the Fish*, *Rob a Ragdoll Boss*), direkt übersetzt auf **SCRAP TITAN (`v1.0.0-rc1`)**.

---

## 1. Die 8 echten Gold-Nuggets aus den 34 `@momentumcash`-Clips (ohne Clickbait-Filler)

| # | Prinzip aus dem Audio | Konkrete Bedeutung für SCRAP TITAN | Status / Maßnahme |
| :-: | --- | --- | --- |
| 1 | **Pitch-Randomisierung (`0.92–1.08`)** *(Batch 3)* | Treffer-, Schritt- und Pickup-Sounds dürfen nie 2× exakt identisch klingen → sonst nervig nach 2 Minuten. | **Neu in `roblox-combat-juice/SKILL.md`:** In `FeedbackController.luau` & `AudioEngineController.luau` konsequent `0.92..1.08` Pitch-Variation auf Hits/Pickups/Steps anwenden. |
| 2 | **Kontextuelle Shop-Offers statt Join-Popups** *(Batch 3)* | Niemals beim Join ein Shop-Popup ins Gesicht werfen! Offers nur zeigen, wenn der Spieler sie **jetzt** braucht (z. B. Inventar/Carry voll → `DoubleCarrySpeed`, oder direkt nach K.O. → `EmergencySaveLoot`). | **Neu in `roblox-ui-polish/SKILL.md`:** Gezielter Trigger nach K.O. / vollem Carry statt statischer Popups. |
| 3 | **Fast-Food-Menü-Hierarchie im Shop** *(Batch 4)* | Klare visuelle Hierarchie, direkte Vergleichbarkeit (Preis vs. Nutzen), keine überladenen Boxen. | **Neu in `roblox-ui-polish/SKILL.md`** für `ShopModal.luau`. |
| 4 | **10-Sekunden-Test & Visual Affordances** *(Batch 1 & 4)* | Interaktive Objekte (Katapulte, Pods, Tore, kletterbare Flächen) müssen sich durch Form/Leuchten/Animation **selbst erklären**, ohne Text-Tutorial. | **Schon aktiv** durch `FtueGuideController` + `ZonePortals`; verankert in `roblox-viral-loop/SKILL.md`. |
| 5 | **2-Freunde-Simulation & 30-Tage-Retention-Check** *(Batch 1)* | Haben 2 Freunde auf demselben Server *miteinander* Spaß (Teamwork, Wettkampf, witzige Momente) oder spielen sie nur nebeneinander her? Wo wird es nach 30 Tagen repetitiv? | **Teilweise aktiv** (`SquadLink`, `CrewService`, `RaidMilestones`); weiter ausbauen in O72. |
| 6 | **16-Jährigen-„Anti-AI-Slop“-Audit & Screenshot-Winkel** *(Batch 2 & 4)* | Jede leere Map-Ecke, generische UI-Box oder unpassende Silhouette sofort als „AI-Slop“ entlarven und fixen, bis jeder Screenshot wie gewolltes Game-Design wirkt. | **Verankert** in `roblox-viral-loop/SKILL.md` & `FRONTPAGE_DESIGN_BIBLE.md`. |
| 7 | **Blender Clay-First + Low-End-Phone-Perf-Audit** *(Batch 1, 2, 3, 4)* | Erst Silhouette/Proportion prüfen, dann Materialien; Kollisionen auf fernen Deko-Props deaktivieren (`CanCollide = false`), unnötige `CastShadow = false` setzen, Low-End-Mobile-FPS testen. | **Teilweise aktiv** (`131/131` FBX + `LowVfxMode`); `CastShadow = false` Audit für O72/O73 vormerken. |
| 8 | **Prompt-Optimizer + Critic-Agent + Self-Learning `CLAUDE.md`** *(Batch 1 & 3)* | Jede Aufgabe erst sauber spezifizieren, dann von einem zweiten Modell/Agent prüfen lassen (`Antigravity ↔ Claude`) und jeden behobenen Fehler als 1-Zeilen-Regel in `CLAUDE.md` verewigen. | **100 % aktiv** über unsere `CLAUDE.md`, `run_claude_dispatch.ps1` & Post-Edit-Hooks! |

---

## 2. Was wir von `@oddblockstudios` (*Spear the Fish*, *Rob a Ragdoll Boss*) übernehmen

1. **Zero-Walking Instant Launch:** Spieler per Katapult/Dive sofort in unter 5 Sekunden in die Action schießen.
2. **Boss-Waffen-Steal:** Zerstörte Boss-Teile droppen eine zeitlich begrenzte (`15s`) übermächtige Super-Waffe.
3. **Nützliche Companions („Flipper“):** Begleiter/Drohnen tragen aktiv Beute mit (`+Carry` & Auto-Bank) statt nur passiv DPS zu liefern.

---

## 3. Umsetzungsplan: Overhaul 72 („Oddblock Action + `@momentumcash` Polish“)

1. **Hub-to-Pit Launch Catapult (`WorldBuilderService` / `ZoneGameplayService`):** Katapult am Hub-Rand mit Sound (`0.92..1.08` Pitch-Randomisierung) + Speedlines direkt in den Deep Pit / Zone 1 (`< 5s` bis zum ersten Cut).
2. **Dropped Titan-Cannon (`15s` Super-Weapon):** Zerstören von `ShoulderPod_L`/`ShoulderPod_R` droppt aufsammelbare Titan-Kanone (`+75 %` Cut-DMG, goldener Beam, `Massless = true`).
3. **Companion Drone Auto-Haul Bonus:** Aktive Drohnen erhöhen spürbar Tragekapazität & Auto-Bank-Effizienz.
4. **Audio- & Kontext-Offer-Polish:** `0.92..1.08` Pitch-Variation auf allen Hit-/Pickup-SFX + kontextuelles `EmergencySaveLoot`-Offer nur bei Verlust von Volatile Cargo (`> 0`).
5. **UI-Button- & Icon-Juice (`@phoxik.dev`):** `UiTheme.addButtonJuice` + `NavTile` erhalten Hover-Tilt/Lean, Icon-Jump (`Shop`/`Index`/`Settings`) und Text-/Card-Gleam-Sweep (`TweenService`).
6. **Top-10 Heavy-Model- & Shadow-Audit (`@polyverse.sim`):** Die 10 schwersten Deko-/World-Models auf `CastShadow = false` & `CollisionFidelity` prüfen, ohne die Optik zu verändern.
7. **Friend-Referral- & Co-op-Bonus (`@polyverse.sim`):** Sichtbarer Friend-Invite-Trigger + Live-Banner für `+15%% Friend Boost` (auf bestehendes `AnalyticsService`-Tracking aufsetzen, da Freunde ~2× länger bleiben).

---

## 4. Wave-2 Erkenntnisse (14 neue TikTok-Clips: `@momentumcash`, `@phoxik.dev`, `@polyverse.sim` u. a.)

Auswertung der 14 zusätzlichen Audio-Streams (`wave2_batch_1.mp3` & `wave2_batch_2.mp3`):

| # | Creator & Thema | Konkrete Erkenntnis für SCRAP TITAN | Maßnahme / Verortung |
| :-: | --- | --- | --- |
| 1 | **`@phoxik.dev`** *(Figma / UI Animation)* | Flache UI wirkt sofort lebendiger durch 4 Micro-Animations: **Wisp** (sanftes Schweben), **Lean/Tilt** bei Button-Hover, **Jump** bei Nav-Icons (Shop/Index/Settings) und **Gleam/Shine** über Text & Karten. | In **Overhaul 72** über `UiTheme.lua` (`TweenService`, ohne Register-Limit in `MainHud.init()` zu sprengen). |
| 2 | **`@polyverse.sim`** *(Algorithmus & erste 1.000 Spieler)* | 1) Bis zu **5 Thumbnail A/B-Tests** im Creator Hub nutzen; 2) **Friend Referral & Co-op** verdoppeln die Session-Länge (~2× Retention); 3) **1st-Minute Drop-Off** & **28-Day Retention** sind Algorithmus-Treiber (**niemals** „Free Robux“ in Titel!); 4) **10-Sekunden-Test**, **10-Jährigen-Test** & **Roblox Funnel Analytics**; 5) **Top-10 schwerste Performance-Models** optimieren. | Funnel-Tracking + Friend-Bonus + Top-10-Model-Audit in **O72**; 5× Thumbnail-Rotation in `docs/LAUNCH_CHECKLIST.md`. |
| 3 | **`@momentumcash`** *(Clip 8: Interactive 3D Menus)* | Weg von rein flachen 2D-Menüs hin zu **interaktiven 3D-/diegetischen Menüs**, die auf die Spielwelt reagieren (*„Pizza Hour“*-Prinzip). | Diegetische Hub-Terminals & weltreaktive HUD-Akzente weiter schärfen. |
| 4 | **`@momentumcash`** *(Clips 1, 2, 4: Audio-Audit, Top-20-Thumbnails & 3-Agent-Monetarisierung)* | Ganzheitlicher **Sound-Design-Mix** (Lautstärke/Pitch/EQ aufeinander abstimmen), Top-20-Thumbnail-Psychologie für 3 eigene Varianten, und **3-Agent-Monetarisierungs-Debatte** (*Blox Fruits* / *Steal a Brainrot* / *Dress to Impress*). | Sound-Mix-Balance in `AudioEngineController` + `docs/LAUNCH_CHECKLIST.md` + Monetarisierungs-Gegenprüfung. |
| 5 | **`@uncleandrewrantsofficial`** | Satire auf generischen AI-„Build“-Slop: Kein Template-Klon, sondern spürbar handgefertigtes Core-Gameplay & eigener Stil. | Bestätigt unsere Anti-Slop-Doktrin. |
| 6 | **`@dreamspiredev`, `@oddblockstudios` (Clip 7), `@dev5s_`, `@ekxu2`, `@jubydandev`, `@momentumcash` (Clips 11–12)** | Reine Musik-/Ambient-Montagen ohne gesprochene Tutorial-Inhalte im Audio. | Keine neuen Audio-Regeln nötig (visuelle Inspiration separat bei Bedarf). |
