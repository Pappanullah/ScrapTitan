# SCRAP TITAN — Verbindliche Projekt- & Architektur-Gesetze (CLAUDE.md)

## 1. Projektkontext & Pflichtlektüre
- **Repo:** `C:\Dev\Roblox\ScrapTitan` (`origin/main`, Windows 11, PowerShell 5.1)
- **Aktueller Stand:** Auftrag „Andere Liga“ (`docs/AUFTRAG_ANDERE_LIGA.md`, Fortschritt in `docs/andere-liga/`). Alle Zahlen (Dateien, Zeilen, Prüfungen, Modelle, Schalter) stehen in `docs/ZAHLEN.md`, automatisch aus dem Code erzeugt; hier stehen bewusst keine festen Zahlen mehr.
- **Vor jeder größeren Aufgabe lesen:**
  - `docs/AGENT_HANDOFF.md` (Ordner, Spielzug-Ablauf, Prüfbefehle, Fallstricke, Verweise)
  - `docs/FRONTPAGE_DESIGN_BIBLE.md` (Top-10-Roblox-Design-Vision, Core-Loop, Retention)
  - `.claude/rules/scraptitan-laws.md` (permanent erzwungene Gesetze)
  - `docs/Obsidian_roblox_vault/00_Dashboard.md` (bei Bedarf für Querverweise)
- **Kommunikationsstil:** Deutsch, direkt, pragmatisch, ohne Floskeln. Keine generischen Platzhalter.

## 2. Die 12 Unverhandelbaren Gesetze (Verstoß = sofortiger Fix vor Abschluss)
1. **`--!strict` Pflicht:** Jede `.luau`-Datei unter `src/` MUSS auf Zeile 1 mit `--!strict` beginnen (`MISSING_STRICT == 0`).
2. **Asphalt `rbxassetid://` Whitelist:** NUR `src/shared/config/AsphaltPbrAssets.luau` und `src/shared/config/AsphaltAudioAssets.luau` dürfen `rbxassetid://` enthalten. Überall sonst `0` Treffer (`RBXASSETID_HITS == 0`).
3. **Trove-Import-Gesetz:** NIEMALS `ReplicatedStorage.Packages.Trove` oder `Packages.Trove` importieren (`_Index` crasht zur Laufzeit). Immer `require(Shared:WaitForChild("utils"):WaitForChild("Trove"))`.
4. **`string.format` Escaping:** Jedes literale `%` innerhalb von `string.format(...)` MUSS als `%%` escaped werden (außerhalb von `string.format` normales `%`).
5. **Luau 200-Local-Register-Limit:**
   - In `src/client/ui/MainHud.luau` NIEMALS neue äußere `local`-Variablen oder `local function`s in `MainHud.init()` anlegen — nur Modul-Helper oberhalb von `init()`.
   - In `src/client/controllers/CombatVfxController.luau` neue Top-Level-Blöcke immer in `;(function(): () ... end)()` kapseln.
6. **0 zirkuläre `require()`s:**
   - `WorldBuilderService.luau` darf KEINE Gameplay-Services per `require()` laden.
   - `DockTrophyService.luau` darf `SalvageService.luau` NICHT `require()`n.
7. **Performance, Physik & Security:**
   - `0 GetDescendants()` in `RenderStepped` oder `Heartbeat`.
   - Alle VFX-Pools strikt `<= 24` Instanzen (`MAX_* <= 24`).
   - `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers` sowie `Players.PlayerRemoving`-Cleanup konsequent einhalten.
   - Charakter-Attachments zwingend `Massless = true`, `CanCollide = false`, `CanQuery = false`, `Anchored = false` + `WeldConstraint`.
   - `LightInfluence = 0` auf JEDEM `SurfaceGui` und `BillboardGui`.
   - Jeder neue `ProximityPrompt` braucht `SecurityAudit.isAlive(player)`, Rate-Limiter (+ `PlayerRemoving`-Cleanup) und `SecurityAudit.isWithinDistance(player, pos, 16, "<Tag>")`.
8. **Glyph-Verbot (0 Tofu-Boxen `▯`):** **Keine** Glyphen und keine Emojis in UI-Texten (Nutzerentscheid: wirkt billig; auch nicht `⚙ ■ ◈ ✓ ⇄ ⚡ ★ ◆`). Symbole sind gezeichnete Bilder (`ShopIcons.draw` bzw. ImageLabel). Test 14 in `tests/run_all.luau` erzwingt das.
9. **`UiTheme.COLORS` Token-Gesetz:** Nur real existierende Keys aus `src/client/ui/UiTheme.luau` verwenden (`TEXT_MAIN`, `TEXT_DIM`, `ACCENT_AMBER`, `ACCENT_GOLD`, `ACCENT_CYAN`, `ACCENT_DANGER`, `ACCENT_SUCCESS`, `ACCENT_MAGENTA`, `BG_VOID`, `BG_DARK`, `BG_PANEL`, `BG_ELEVATED`, `BG_CARD`, `BG_GLASS`, `OUTLINE`).
10. **DataStore-Schema einfrieren:** `SCHEMA_VERSION = 6` in `src/server/services/DataService.luau` NIEMALS ändern!
11. **Windows PowerShell 5.1 & Secrets:**
    - In Shell-Befehlen NIEMALS `&&` oder `||` — immer `;` und `if ($LASTEXITCODE -eq 0) { ... }`.
    - Vor Rokit/Git-CLI immer PATH setzen:
      `$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"`
    - `RBXCLOUD_API_KEY` und `ASPHALT_API_KEY` NIEMALS ausgeben, loggen, in Dateien schreiben oder committen.
12. **Asset-Sync & Release-Gate:**
    - Bei neuen/geänderten `.fbx`/`.png`/`.ogg`-Assets `tools/sync_all.ps1` bzw. `tools/sync_fbx_assets.ps1` ausführen und `AssetRegistry.luau` synchron halten.
    - Vor jedem Abschluss eines Tasks MUSS `powershell -ExecutionPolicy Bypass -File .\tools\release_gate.ps1` mit `EXIT 0` (`selene 0/0/0`, alle Lune-Checks grün, Anzahl in `docs/ZAHLEN.md`) bestehen. Zusätzlich nach Löschungen oder großen Umbauten: Spiel in Studio starten und `/smoketest` im Chat ausführen (alle `SMOKE_PASS`, kein `SMOKE_FAIL`).

## 3. Verifikations-Befehle (PowerShell 5.1)
- Linter: `selene src/`
- Format-Check: `stylua --check <datei>`
- Lune-QA-Suite (inkl. Doku-Abgleich, Check 27): `lune run tests/run_all.luau`
- Doku-Zahlen neu erzeugen, wenn Check 27 „veraltet“ meldet: `lune run tools/docs_zahlen_schreiben.luau`
- Full Gate: `powershell -ExecutionPolicy Bypass -File .\tools\release_gate.ps1`
