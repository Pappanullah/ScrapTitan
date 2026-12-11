# SCRAP TITAN — Launch-Checkliste v1.0.0-rc1 (Creator Hub)

## 1. Gamepasses (4) — IDs in `src/shared/config/Monetization.luau` eintragen (aktuell `id = 0`)
- [ ] `VIP` — 299 R$ — ID: ______
- [ ] `DoubleCarrySpeed` — 199 R$ — ID: ______
- [ ] `AutoMagnet` — 149 R$ — ID: ______
- [ ] `DoubleLuck` — 499 R$ — ID: ______

## 2. DevProducts (9) — IDs eintragen (aktuell `id = 0`)
- [ ] `StarterPack` — 79 R$ — ID: ______
- [ ] `EmergencySaveLoot` — 49 R$ — ID: ______
- [ ] `ServerWideEvent` — 199 R$ — ID: ______
- [ ] `SpinWheel1x` — 99 R$ — ID: ______
- [ ] `SpinWheel5x` — 399 R$ — ID: ______
- [ ] `Gift_VIP` — 299 R$ — ID: ______
- [ ] `Gift_DoubleCarrySpeed` — 199 R$ — ID: ______
- [ ] `Gift_AutoMagnet` — 149 R$ — ID: ______
- [ ] `Gift_DoubleLuck` — 499 R$ — ID: ______

## 3. Storefront-Copy

### Deutsch
- **Titel:** SCRAP TITAN
- **Hook:** Zerlege kolossale Schrott-Titanen, schleppe die Beute durch gefährliche Zonen und bau dein Hangar zum ultimativen Exo-Suit-Arsenal aus.
- **Features:**
  - 5 einzigartige Zonen
  - 3-Phasen-Bosskampf
  - Volatile-Extraction-Risk: Beute riskieren oder sicher extrahieren
  - Co-op-Raid-Meilensteine mit Squad-Belohnungen
  - 4-Tier-Exo-Suit & Hangar-Rebuild
- **Steuerung:** `E` Schneiden · `F` Magnet · `Shift` Boost · `M` Schnellreise

### English
- **Title:** SCRAP TITAN
- **Hook:** Carve up colossal scrap Titans, haul the loot through dangerous zones and rebuild your hangar into the ultimate exo-suit arsenal.
- **Features:**
  - 5 unique zones
  - 3-phase boss fight
  - Volatile extraction risk: gamble your loot or extract safely
  - Co-op raid milestones with squad rewards
  - 4-tier exo suit & hangar rebuild
- **Controls:** `E` Cut · `F` Magnet · `Shift` Boost · `M` Fast travel

### Design-/Storefront-Asset-IDs
- Canva 1:1 Icon: `DAHc_9W6UfE`
- Canva 16:9 Thumbnail: `DAHc_ypxdjw`
- Figma Design System: `HEEPobDMouKhQzOJZkfeWI`

## 4. Verifizierte RC1-Release-Metriken
- Version: `v1.0.0-rc1`
- `130` `--!strict` `.luau`-Dateien
- `131/131` Blender-PBR-Assets
- `37/37` Asphalt-Assets
- `21/21` Lune-QA-Checks
- `33/33` Smoke-Flags
- `SCHEMA_VERSION = 6`

## 4b. Overhaul 73 Ergaenzungen (Stand: lokal + Live-Smoke gruen, Version bleibt `rc1`)
- `140` `.luau`-Dateien, `23/23` Lune-Checks, `35` Smoke-Flags (live in Studio verifiziert)
- Offers laufen ohne Produkt-ID als "DEV PREVIEW": **IDs in `Monetization.luau` eintragen** (`DoubleCarrySpeed`, `EmergencySaveLoot`)
- **5 Thumbnail-Varianten (A/B-Test, je 7 Tage / min. 1000 Impressions):** (A) Titan-Kanone goldener Beam, (B) Katapult-Flug ueber den Pit, (C) Squad vor Boss-Telegraph, (D) Loot-Haul mit Drohne, (E) K.O.-Moment mit Volatile-Cargo-Explosion
- **Funnel-Plan:** Join -> FirstCut (Ziel < 30 s) -> FirstPickup -> FirstBank -> FirstUpgrade -> Session 2 (D1); Metriken ueber vorhandene `AnalyticsService`-Onboarding-Steps und `LogCustomEvent("FriendCoopJoin")`
- Vor Publish noch messen: MicroProfiler (Hub/Pit/Boss-Phase 3), Mobile + Netzwerk-Simulation, 2-Client-Duo-Test

## 5. Pre-Publish
- [ ] DataStore-/API-Access im Creator Hub aktivieren
- [ ] Gamepass-/DevProduct-IDs in `Monetization.luau` eintragen
- [ ] Age Questionnaire ausfüllen
- [ ] Public Publish
