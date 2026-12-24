# SCRAP TITAN: Übergabe für neue Sitzungen

Stand: 15.12.2026, Phase 4 des Auftrags „Andere Liga“ (`docs/AUFTRAG_ANDERE_LIGA.md`).
Alle Zahlen stehen in [ZAHLEN.md](ZAHLEN.md) und werden aus dem Code erzeugt. Hier stehen keine festen Zahlen.
Der alte Handoff (bis Overhaul 73) liegt lokal unter `_archiv/2026-12-24/phase0_aufraeumen/` und ist nur Geschichte. Aktuelle Ordnerkarte: `docs/KERN/ORIENTIERUNG.md`, Status: `docs/KERN/STATUS.md`.

## 1. Was das Spiel ist
Roblox-Spiel (Luau, Rojo). Spieler zerlegen einen riesigen Titan mit einem Schneidgerät, tragen die Teile ins Dock,
verkaufen, werten auf, schalten Talente, Stil und Sammlung frei. Läuft auf einer bunten Insel (Dock, Schmiede, Hafen, Gießerei).

## 2. Ordner
| Pfad | Inhalt |
|---|---|
| `src/shared/` | Konfiguration (`config/`), Fernleitungen (`network/Remotes.luau`), kleine Helfer (`utils/`) |
| `src/server/` | `init.server.luau` startet alle Dienste; `services/` Spiellogik; `world/` Bauteile der Insel |
| `src/client/` | `init.client.luau`, `controllers/` (Eingabe, Effekte, Ton), `ui/` (Fenster), `ui/hud/` (Fenster-Bausteine) |
| `tests/run_all.luau` | Lune-Prüfungen, meist Quelltext-Prüfungen (lesen Code, starten das Spiel nicht) |
| `tools/` | Gate, Hooks, Asset-Abgleich, Doku-Zahlen |
| `assets/blender/` | 3D-Modelle (FBX), `fbx_manifest.json` |
| `docs/` | Dokumente; Geschichte liegt in `_archiv/` (lokal, nicht in Git) |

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
Abgeschaltete, aber noch vorhandene Funktionen (für Phase 8): Handel, Saison-Pass, Gadgets, Welt-Ereignisse, Dock-Verteidigung, Server-Kopfgeld.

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
Fenster nur für den Besitzer (F9, Knopf „DEV“ oder `/dev`). Server: `src/server/services/DevConsoleService.luau` (eine Aktionsliste hinter `DevConsoleAction`, Besitzer-Prüfung, Rate-Limiter, Zurücknehmen, `selfTest` im Rauchtest). Client: `src/client/controllers/DevConsoleController.luau` und `src/client/ui/hud/DevConsoleWindow.luau`. Anleitung: `docs/DEV_KONSOLE.md`, Ideen: die Ideenliste der Dev-Konsole (jetzt im Archiv). Neue Aktion = ein `_def(...)` im Service plus ein Knopf im Fenster.

## Gratis-3D-Pipeline (23.12.2026)
Standard fuer neue Modelle: Studio `generate_mesh` mit Referenzbild und vier Teilnamen, Beschreibung, Messung und Quellen in `docs/neubau-360/modelle/ANLEITUNG_GRATIS_3D.md`; Rezepte der Testmodelle `docs/neubau-360/modelle/gratis3d/rezepte.json`; Vergleichsbild `docs/neubau-360/modelle/gegner/vergleich_gratis3d.png`. Neu im Code: Attribut `KeepTexture` (EnemyService setzt es bei texturierten Vorlagen, ArtDirectionService loescht dann die Textur nicht). Stolperstein: Teilnamen mit Hex-Suffix faerben die Teile (auch `FFFFFF` macht sie weiss). Offene Tore: Besitzer/Rechte der erzeugten Assets, Handy-Test mit 20 Gegnern. Die 36 Blender-FBX bleiben als Reserve; nichts wurde gespeichert oder hochgeladen (Studio hat die Test-Meshes selbst als Assets abgelegt, M-0603).

## Claude Design und Parallel-Sitzungen (Stand 23.12.2026, abends)
Claude-Design-Dateien liegen in `docs/neubau-360/modelle/claude_design/` (Lauf 1 und 2 der Lava-Schnecke, Referenzbilder, `PROMPT_ZUSATZ.md`). Messwerkzeug `tools/referenzen/glb_messen.py`, Pruefung Test 37. Es arbeiten zeitweise zwei Sitzungen auf `andere-liga` (Commit a968c5f stammt aus der anderen): vor jedem Commit `git log` und `git status` lesen. Studio-Import der GLB ist noch nicht verifiziert (M-0626); das Studio des Nutzers ist deutsch (Datei, Importieren).
**Stand Studio-Import (23.12. abends):** v1-Import gemessen, Vertexfarben kommen an, Blick +Z (M-0637..0648). Brueckenskript `tools/referenzen/studio_bb_aus_import.luau` und Teil-Attribut `Glow` in `EnemyService` neu. Naechste Schritte: v2 importieren (flache Materialfarben ungeprueft), Brueckenskript am Import laufen lassen, Foto im Spiel (Play), Pakete 3 bis 9 aus dem Auftrag fffb.
**Claude-Design-Pakete (23.12. abends):** 80 Ordner unter `docs/neubau-360/modelle/claude_design/pakete/` (Uebersicht `00_UEBERSICHT.md`, Werkzeug `tools/referenzen/pakete_bauen.py`). Reihenfolge und Anleitung dort. Abgegebene GLB kommen nach `claude_design/ausgabe/<Id>.glb`; danach Studio-Import, `tools/referenzen/studio_bb_aus_import.luau` (Hex-Tabelle je Figur aus den extras), Foto im Spiel. Frei fuer die naechste Sitzung: Paket 5 (Abspieler fuer Clips, Handy-Messung), Paket 6 (Piloten), 7 (Wellen), 8 (Werkzeuge, Bedingungen), 9 (Skill, Gedaechtnis).

**313-Bilder-Lauf (23.12. nachts):** Alle 313 Bilder aus `docs/ui-neubau/04_ergebnisse/roh/musterspiel` sind einzeln gesehen und stehen in `docs/neubau-360/00_BILDKATALOG.md` (Abschnitt Katalog 313); Auswertung, Fehlerlisten und Gegenregeln in `docs/neubau-360/00_BILDKATALOG_AUSWERTUNG.md`, Schutzregeln in `gemini_auftraege/00_ANLEITUNG.md`. Messwerkzeug `tools/referenzen/bild_pruefen.py`, GLB-zu-FBX `tools/referenzen/glb_zu_fbx.py`. In `claude_design/ausgabe/` liegen `LavaSlug.glb` und `SnowGolem.glb` (Test 37 prueft den Ordner mit). Naechste Schritte: Teil B (nachbesserung2), Teil C (Bilder ins Spiel), Pakete 5 bis 9. Letzte Maengel-Nummer M-0689, Randideen bis 62.

**Stand nach Nutzungsgrenze (23.12. nachts):** Teil A fertig und gepusht (157fb07). Teil B teilweise (Prompts in `gemini_auftraege/nachbesserung2`, siehe M-0690). Teil C: `docs/ui-neubau/BILD_ZU_FENSTER.md`, `tools/referenzen/pakete_gross.py` fertig; Himmel je Insel noch offen (M-0693, Mittagsfarben in Notizen: Wueste F8C967, Moor 8DB248, Eis 6AD1F7, Lava CB4638, Himmel 48A5F0, Tiefsee 42B3B8, Neon EE59E8, Reaktor EA8339 jeweils oben). Pakete 5 bis 9 und Teil E offen. Letzte Maengel-Nummer M-0694.

**Claude-Design-Massenfertigung (24.12.2026):** Pruefung in `docs/neubau-360/modelle/VOLLSTAENDIGKEIT.md`, Messversuch vorbereitet in `MODELLVERGLEICH.md` (noch kein Lauf), Limit-Plan `LIMIT_PLAN.md`, Anleitung `ANLEITUNG_CLAUDE_DESIGN.md` und `KURZFASSUNG_CLAUDE_DESIGN.md`. Werkzeuge `vollstaendigkeit.py`, `lauf_messen.py`, `schlank_bauen.py`. Geliefert: LavaSlug, SnowGolem, CamoStalker (7 GLB in Test 37). Randideen 63 bis 78. Letzte Maengel-Nummer M-0707. Naechster Schritt: Messlaeufe 1 bis 6 durch den User, dann Wellen.

**Annahme-Automat (24.12.2026):** feste Ablage `docs/neubau-360/modelle/claude_design/{eingang,ausgabe,seiten,fassungen,renders,bericht}` und `INDEX.md`; Werkzeuge `annehmen.py`, `wache.py`, `glb_render.py`, `sil_iou.py`, `bb_bauen.luau`. Drei Lieferungen angenommen (LavaSlug rot nur Namen, SnowGolem gruen, CamoStalker gruen aber schwache Referenztreue). Studio-Weg: Open Cloud Upload plus insert_asset moeglich (Rechte da), braucht Ja fuer Ordner `assets/blender/exports/claude_design` und "Upload jetzt" (M-0710, M-0712). Letzte Maengel-Nummer M-0720, Randideen bis 98.

**Studio-Probe LavaSlug (24.12.2026, Stufe B):** Upload per Open Cloud (Asset 126415629670056) und insert_asset gehen ohne Klick; Animationen kommen NICHT mit (M-0721); im Spiel ist die Figur schwarz wegen doppelter Tönung (M-0722, Werkzeug glb_vertexfarben_weiss.py). Naechster Schritt: weisse Fassung hochladen (Ja des Users), bb_bauen.luau, Foto.

**Ablauf je Modell ab 24.12.2026:** Lieferung in `eingang\` -> `annehmen.py` -> `annehmen.py --roblox <Id>` (weisse Vertexfarben) -> Kopie nach `assets/blender/exports/claude_design/` -> Upload (nur nach "Upload jetzt <Datei>") -> `insert_asset` -> `bb_bauen.luau` -> Foto. LavaSlug so bis Foto geprueft (B, PC); Assets: 126415629670056 (dunkel, verworfen), 86532073974755 (weiss, gueltig). Offen: Animationen, Handy, FPS, Smoketest.

**SnowGolem (24.12.2026):** Asset 125159736878781 (weisse Fassung), BB_SnowGolem gebaut, Foto PC `docs/neubau-360/fotos/snowgolem_nachher_pc.jpg` (B). Studio-Edit-Place ungespeichert (LavaSlug und SnowGolem).

**Place gespeichert (24.12.2026, Version 610):** BB_LavaSlug und BB_SnowGolem im Place, Reste in ServerStorage.ModellImporte. Animationen, Handy, FPS, Smoketest weiter offen.

**Smoketest und Bildrate (24.12.2026):** /smoketest 40 PASS, 0 FAIL, 0 Fehler (B). 20 gemischte Gegner im Himmel: 61,1 FPS Mittel, 46,1 beim schlechtesten Zwanzigstel gegen 71,5 und 59,5 leer (PC-Studio, C); Handy unbekannt. Achtung: Test-Gegner aus einem per require geladenen EnemyService landen in einem zweiten Ordner ZoneEnemies.

**Durchsatz-Offensive (24.12.2026):** Messung `python3 -X utf8 tools/durchsatz.py` (Tagesbericht `docs/qualitaet/tagesbericht.md`): erledigt mit B/A je aktiver Stunde 5,29 (12.-15.12.) gegen 2,34 (16.-24.12.); Gate ist mit 11,2 s kein Engpass. Neue Werkzeuge: `tools/vorab.py` (0,6 s, 9 Regeln inkl. Fremdnamen), `tools/referenzen/stapel.py` + `bb_stapel.luau` (Stapel bis 10, Trockenlauf), `tools/referenzen/glb_clips.py` (Animationen messen und als Luau-Tabelle; Abspieler AP-1 NICHT gebaut). Dokumente: die Zeitfresser-Liste (jetzt im Archiv), `docs/qualitaet/ENTSCHEIDUNGEN.md` (Standardantworten), `docs/WARTESCHLANGE_USER.md`, `docs/LAUNCH_LANDKARTE.md` (Ampel, Meilensteine M1 bis M6, AP-1 bis AP-6), `docs/neubau-360/LUECKENLISTE_BILDER.md`, Randideen 99 bis 133, Maengel M-0738 bis M-0771. ZAHLEN.md zaehlt jetzt 37 Lune-Checks (recordPass-Aufrufe).

**Animations-Abspieler AP-1 (24.12.2026):** gebaut, `FeatureFlags.ENEMY_ANIMATIONS = false` (aus). Daten `src/shared/config/EnemyClips/<Id>.luau` (SnowGolem, LavaSlug) aus `glb_clips.py --rig` (oder `stapel.py --rig`); Server `EnemyAnimRig.attach` (in `_buildMeshParts`) ersetzt Schweissnaehte durch Motor6D, Tag `EnemyAnim`, Attribut `AnimId`, `AnimAtk` (Serverzeit bei Auftakt-Zustaenden); Client `EnemyAnimController`. An: 20 Gegner nah ca. 8 FPS weniger am PC (63,6 auf 55,3); Handy unbekannt. Einschalten nur nach Handy-Messung; Test 38 verlangt "aus", beim Einschalten dort die Pruefung anpassen.

**AP-1 Nachtrag (24.12.2026):** walk, hit, death im Spiel gemessen (M-0785..0791). Mit Animation bleibt ein sterbendes Modell 1,6 s (Zerspringen nach 1,3 s) statt 0,4 s. Offen: Handy-Bildrate, hit kurz ueber dem Angriff, 10 Bilder je Sekunde verschlucken schnelle Stellen (M-0789).

**Studio-Test Schaden (24.12.2026):** ForceField, MaxHealth oder Health im Client-Skript (datamodel_type Client) wirken nur am Client; der Server schlaegt trotzdem zu. Schutz fuer Schadens-Tests im Server-Kontext setzen. Gegner aus enemy_spawn entstehen etwa 14 Stud vom Spieler; bloom-Gegner (BalloonBomber) treffen einen stillstehenden Spieler etwa alle 4,2 s mit 18 bis 20 Leben (M-0808). Aufnahmen: ist der Spieler K.o., zeigt screen_capture nur die Oberflaeche ohne Welt.
