# SCRAP TITAN: Übergabe für neue Sitzungen

Stand: 18.12.2026, Weltausbau W8 + Bilderbuch des Schrotts (auf `andere-liga`).
Alle Zahlen stehen in [ZAHLEN.md](ZAHLEN.md) und werden aus dem Code erzeugt. Hier stehen keine festen Zahlen.
Der alte Handoff (bis Overhaul 73) liegt in `docs/archiv/AGENT_HANDOFF_bis_O73.md` und ist nur Geschichte.

## 1. Was das Spiel ist
Roblox-Spiel (Luau, Rojo). Spieler zerlegen riesige Titanen mit einem Schneidgerät, tragen die Teile ins Dock,
verkaufen, werten Werkzeug, Rucksack und Ausrüstung auf, bekämpfen Zonen-Gegner und Bosse und schalten Begleiter, Talente, Stil und Sammlung frei.
Läuft auf einer bunten Inselwelt (Schrotthafen, Gießerei, Riesenrad, Spielplatz sowie 10 Zonen-Inseln mit Katapult, Seilbahnen und Schnellreise).

## 2. Ordner
| Pfad | Inhalt |
|---|---|
| `src/shared/` | Konfiguration (`config/`), Fernleitungen (`network/Remotes.luau`), kleine Helfer (`utils/`) |
| `src/server/` | `init.server.luau` startet alle Dienste; `services/` Spiellogik; `world/` Bauteile der Insel |
| `src/client/` | `init.client.luau`, `controllers/` (Eingabe, Effekte, Ton), `ui/` (Fenster), `ui/hud/` (Fenster-Bausteine) |
| `tests/run_all.luau` | Lune-Prüfungen, meist Quelltext-Prüfungen (lesen Code, starten das Spiel nicht) |
| `tools/` | Gate, Hooks, Asset-Abgleich, Doku-Zahlen |
| `assets/blender/` | 3D-Modelle (FBX), `fbx_manifest.json` |
| `docs/` | Dokumente; `docs/archiv/` ist Geschichte |

Rojo bildet `src/shared` auf `ReplicatedStorage.Shared`, `src/server` auf `ServerScriptService.Server`,
`src/client` auf `StarterPlayerScripts.Client` ab.

## 3. Wie ein Spielzug fließt
1. Der Server (`TitanSpawnerService`) lässt einen Titan erscheinen (Teile sind Instanzen mit dem Attribut `IsBreakGroup`).
2. Der Spieler hält Schneiden. `CutterController` (Client) schickt `CutBreakGroup`, `SalvageService` (Server) prüft Entfernung,
   Häufigkeit und Schaden und trennt das Teil ab.
3. `CarryService` verwaltet die Tasche, `DockService` und `ExtractionRiskService` zahlen beim Verkaufen aus.
4. `PlayerDataService` hält die Sitzung, `DataService` speichert (`SCHEMA_VERSION` steht in ZAHLEN.md und darf nicht geändert werden).
5. Der Client bekommt Zustand über `StateSync`; `MainHud` und `ui/hud/*` zeichnen ihn.

## 4. Schalter
`src/shared/config/FeatureFlags.luau`. Aktuelle Werte in ZAHLEN.md. Die `NEW_*`-Schalter sind fest an (alter Weg entfernt oder nur noch Rückfall).
Aktive Weltausbau-Systeme: 10 Zonen (`WorldConfig`, `ZoneTravelService`), 40 Gegnerarten (`EnemyConfig`, `EnemyService`), 12 Bosse (`BossConfig`, `BossService`), 6 Ausrüstungsteile × 5 Stufen (`GearConfig`, `GearService`), 8 Begleiter (`PetConfig`, `PetService`) und Boosts (`BoostService`).
Abgeschaltete, aber noch vorhandene Funktionen: Handel, Saison-Pass, Gadgets, Welt-Ereignisse, Dock-Verteidigung, Server-Kopfgeld.

## 5. Prüfen
| Was | Befehl |
|---|---|
| Format, Lint, Lune | `stylua src/ tests/`, `selene src/`, `lune run tests/run_all.luau` |
| Gesamtes Gate | `powershell -ExecutionPolicy Bypass -File .\tools\release_gate.ps1` |
| Zahlen der Doku neu erzeugen | `lune run tools/docs_zahlen_schreiben.luau` |
| Kampftest im Spiel (Studio, Play) | Chat: `/smoketest`; Server-Log muss alle `…_SMOKE_PASS` zeigen und kein `SMOKE_FAIL` |

Die schnellen Prüfungen starten das Spiel nicht. Nach jeder Löschung oder großem Umbau zusätzlich in Studio spielen und `/smoketest` ausführen.
Tests in Studio nur mit Test-Speicher (Studio schreibt nie in echte Spielstände).

## 6. Regeln und Fallstricke
Die verbindlichen Gesetze stehen in `CLAUDE.md` und `.claude/rules/scraptitan-laws.md`. Wichtigste:
- `--!strict` überall, `rbxassetid://` nur in den zwei Asphalt-Dateien, Trove nur über `Shared.utils.Trove`.
- 200-Local-Grenze: in `MainHud.init()` keine neuen äußeren Locals, in `CombatVfxController` neue Blöcke als `(function() … end)()`.
- Dateien mit Windows-Zeilenenden bearbeiten, ohne sie zu mischen; nach dem Schreiben `stylua`.
- Rojo synchronisiert Änderungen nach Studio; zum Prüfen Play stoppen und neu starten.
- `docs/ZAHLEN.md` nie von Hand ändern.

## 7. Wo steht was
| Thema | Datei |
|---|---|
| Auftrag und Phasen | `docs/AUFTRAG_ANDERE_LIGA.md`, `docs/andere-liga/` |
| Bestand, Schwächen, Stärken | `docs/BESTAND.md` |
| Werkzeuge, Downloads, Veröffentlichen ab 13+ | `docs/WERKZEUGE.md` |
| Löschliste mit Belegen | `docs/andere-liga/loeschliste.md` |
| Mängelliste, Noten, Runden | `docs/qualitaet/` |
| Design-Vision | `docs/FRONTPAGE_DESIGN_BIBLE.md` (Teile veraltet, siehe BESTAND Abschnitt 3) |
| Start-Checkliste für Veröffentlichung | `docs/LAUNCH_CHECKLIST.md` |
| Systemkarte zum Anschauen | Obsidian: `docs/Obsidian_roblox_vault/00_Dashboard.md` und `08_Generiert/Systemkarte.md` |

Nicht ausführen: `tools/generate_obsidian_vault.ps1` (Stand Overhaul 64, löscht vorhandene Notizen). Ersatz ist `lune run tools/docs_zahlen_schreiben.luau`.

## Entwickler-Konsole (DEV)
Fenster nur für den Besitzer (F9, Knopf „DEV“ oder `/dev`). Server: `src/server/services/DevConsoleService.luau` (eine Aktionsliste hinter `DevConsoleAction`, Besitzer-Prüfung, Rate-Limiter, Zurücknehmen, `selfTest` im Rauchtest). Client: `src/client/controllers/DevConsoleController.luau` und `src/client/ui/hud/DevConsoleWindow.luau`. Anleitung: `docs/DEV_KONSOLE.md`, Ideen: `docs/qualitaet/ideen-dev-konsole.md`. Neue Aktion = ein `_def(...)` im Service plus ein Knopf im Fenster.
