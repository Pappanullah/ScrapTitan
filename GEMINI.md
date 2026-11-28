# SCRAP TITAN — Projektregeln & Architektur (`GEMINI.md`)

## 1. Projekt-Identität
- **Titel:** SCRAP TITAN
- **Genre:** Extraction-Salvage × Social-Sabotage × Clean Diorama Low-Poly / Stylized Horror-Light
- **Ziel:** Kommerziell tragfähiges, systemisches Solo-Dev-Spiel mit hoher Replayability (entspanntes Sammeln + plötzliches Core-Alarm-/Klau-Chaos).

## 2. Luau-Code-Standards
- **Strict Mode Pflicht:** Jede `.luau`-Datei beginnt in Zeile 1 mit `--!strict`.
- **Explizite Typisierung:** Alle Funktionsparameter, Rückgabewerte und exportierten `export type`-Definitionen müssen explizit typisiert sein (`any` vermeiden).
- **Formatierung & Linting:**
  - Formatierung über `StyLua` (`stylua.toml`).
  - Statische Analyse über `Selene` (`selene.toml`).

## 3. Architektur (Single-Script & Server-Authoritative)
- **Single-Script-Architecture:**
  - Genau **1** Server-Entrypoint: `src/server/init.server.luau`
  - Genau **1** Client-Entrypoint: `src/client/init.client.luau`
  - Keine losen `Script`-/`LocalScript`-Instanzen in Services oder Workspace.
- **Ordner-Verantwortlichkeiten:**
  - `src/server/services/*Service.luau` → Geschäftslogik, Persistenz, Monetization, Physics-/World-State.
  - `src/client/controllers/*Controller.luau` → Input, Kamera, VFX, Audio, clientseitiges Feedback.
  - `src/client/ui/*` → Reaktive UI-Komponenten.
  - `src/shared/config/*` → Unveränderliche Konfigurationsdaten (Items, Upgrades, Monetization-IDs).
  - `src/shared/network/*` → Netzwerk-Schemas und Remote-Definitionen.
  - `src/shared/utils/*` → Reine Hilfsfunktionen ohne Side-Effects.
- **Strikt Server-Authoritative:**
  - Der Client darf **niemals** Geld, Inventar, Upgrades, Schaden, Diebstahl-Erfolg oder RNG-Ergebnisse berechnen oder vorgeben.
  - Der Client sendet ausschließlich Intents (z. B. „Aktion angefragt“). Der Server entscheidet und repliziert den neuen Zustand.

## 4. Namenskonventionen
- **Dateien, Module & Klassen/Services:** `PascalCase` (z. B. `TitanSpawnerService.luau`, `CutterController.luau`).
- **Lokale Variablen & Funktionen:** `camelCase` (z. B. `calculateReward`, `playerState`).
- **Konstanten:** `UPPER_SNAKE_CASE` (z. B. `MAX_REACH_STUDS`, `CORE_ALARM_THRESHOLD`).
- **Private Felder & interne Helfer:** `_leadingUnderscore` (z. B. `_rateLimits`, `_cleanupPlayer`).

## 5. Anti-Cheat-Pflichtregeln
- **Rate-Limiting:** Jedes Client→Server-Remote benötigt einen serverseitigen **Token-Bucket-Rate-Limiter**.
- **Sanity-Checks auf dem Server:**
  - **Distanz-Check:** `(playerPos - targetPos).Magnitude <= maxReach + 4` Studs.
  - **Cooldown- & State-Check:** Aktion nur erlauben, wenn Spieler lebt, nicht betäubt ist und der serverseitige Cooldown abgelaufen ist.
  - **Sichtlinien-/Zonencheck** bei Sabotage-, Haken- und Diebstahl-Aktionen.
- **Payload-Validierung:** Alle Client-Eingaben serverseitig auf Typ, `NaN`/`inf` (`math.isfinite` / `x == x`) und gültige Wertebereiche prüfen.
- **Datenpersistenz:** Ausschließlich über **ProfileStore** mit Session-Locking (verhindert Item-/Cash-Duplication-Glitches).

## 6. Hard-Cap-Scope-Grenzen (Solo-Dev)
- **Maps / Zonen:** Max. 1 kompakte Haupt-Map (`<= 400×400` Studs, 12 Spieler-Docks am Rand + zentrale Grube).
- **Core-Mechaniken:** Max. 3 verzahnte Systeme (Salvage/Extract, Core-Alarm/Sabotage-Klau, Dock-Upgrade/Overcharge).
- **UI-Screens:** Max. 5 Screens (HUD, Inventar/Index, Shop, Upgrades, Settings/Codes).
- **3D-Asset-Budget:** Max. 25–40 modulare Low-Poly-Meshes in `assets/blender/` mit **1** gemeinsamer Farbpaletten-Textur (`palette.png`).

## 7. Git & GitHub Workflow
- **Remote Repository:** `https://github.com/Pappanullah/ScrapTitan.git` (`origin`).
- Nach jedem abgeschlossenen Meilenstein oder jeder Code-/Asset-Änderung müssen alle Änderungen sauber mit `git add -A`, aussagekräftigem Commit und `git push` auf GitHub gesichert werden.
