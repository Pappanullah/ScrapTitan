# Werkzeuge für SCRAP TITAN

Stand: 14.12.2026 (Auftrag „Andere Liga“, Phase 2). Ersetzt die Liste vom 13.12.
„Beweis“ nennt, was wirklich ausgeführt wurde. „–“ heißt: nicht getestet, nicht darauf verlassen.
Spalten: Nutzen 1–10 · Kosten · Lizenz · Risiko · Entscheidung.

## a) Claude selbst

| Name | Quelle | Wofür hier | Genutzt | Nutzen | Kosten | Lizenz | Risiko | Entscheidung | Beweis |
|---|---|---|---|---|---|---|---|---|---|
| Datei-, Shell-, Suchwerkzeuge | Claude Code | bauen, prüfen, sichern | ja | 10 | Abo | Anthropic | Shell kann alles | nutzen | laufend |
| Unteragenten (max. 3) | Claude Code | Recherche, Prüfung, Gegenkritik | teilweise | 8 | viel Verbrauch | – | falsche Behauptungen | nutzen, immer nachrechnen | 3 Prüfberichte, 1 Befund nachgerechnet |
| Workflows (viele Agenten) | Claude Code | Massenprüfung | nein | 3 | sehr viel Verbrauch | – | Kosten | weglassen (nicht erlaubt ohne deinen Wunsch) | – |
| Skills endlos-ausbau, roblox-ui-polish, -combat-juice, -viral-loop | `.claude/skills` | wiederkehrende Arbeit | teilweise | 6 | 0 | eigen | teils veraltet | in Phase 4 erneuern, neue Skills bauen | Prüfbericht Phase 1 |
| Skills design-kritik, Barrierefreiheit, frontend-design | Plugins (an) | Oberfläche beurteilen | nein | 6 | 0 | Anthropic | keins | in Phase 5/6 nutzen | installiert |
| Plugin „figma“, „roblox-dev“ u. a. aus dem Katalog | Plugin-Katalog | zusätzliche Anleitungen | nein | 2 | 0 | fremd/Community | ungeprüfte Anweisungen | weglassen: Figma ist schon verbunden, eigene Skills genügen | Katalog durchsucht |
| Hooks (nach Änderung, beim Beenden) | `.claude/settings.json` | Format, Fehler, Tests | ja | 8 | 0 | eigen | – | nutzen | Haken 1 war wirkungslos, repariert: schlechte Datei → Code 2 |
| Berechtigungen | `.claude/settings.json` | was ohne Rückfrage läuft | ja | – | 0 | – | `Bash(powershell *)` erlaubt fast alles | **nur du** kannst das einschränken | gelesen |
| Gedächtnis | Claude | Stand über Sitzungen | ja | 8 | 0 | – | veraltet schnell | nutzen | 7 Einträge |
| Geplante Aufgaben | Desktop-App | Wiederholungen | nein | 2 | Verbrauch | – | läuft unbeaufsichtigt | weglassen | Liste leer |
| Artifacts, Claude Docs, Diagramme | Claude | Berichte | nein | 3 | 0 | – | – | weglassen: Berichte liegen im Projekt | – |
| Browser, Chrome, Bildschirmsteuerung | Claude | Roblox-Webseiten ansehen | teilweise | 5 | 0 | – | echtes Konto | nur lesen; Anmeldungen und Klicks mit Folgen bleiben bei dir | früher genutzt |

## b) Roblox Studio

| Name | Wofür hier | Genutzt | Nutzen | Kosten | Risiko | Entscheidung | Beweis |
|---|---|---|---|---|---|---|---|
| Studio-Verbindung (MCP) | bauen, spielen, Bilder, messen | ja | 10 | 0 | ändert die echte Datei | nutzen | Phase 1: 19 Bilder |
| Geräte-Simulator | Handy klein/groß, Tablet | ja | 9 | 0 | zeigt Aussehen, nicht Leistung | nutzen | iphone_7, s25_ultra, ipad_10 |
| Netzwerk-Simulator | langsames Netz | ja | 6 | 0 | – | nutzen (Phase 9) | früher gemessen |
| MicroProfiler (LibMP) | Ruckler finden | ja | 8 | 0 | Aufnahme und Auswertung in einem Schritt trennt den Client | nutzen | früher gemessen |
| Szenen-Analyse | Dreiecke, Speicher, Lecks | ja | 7 | 0 | – | nutzen | Titan 104.412 Dreiecke |
| StudioTestService | Zwei-Spieler-Test | ja | 6 | 0 | – | nutzen | `tools/studio/zweispieler.luau` |
| KI-Erzeuger (Mesh, Material, Textur, Animation, Szene) | schnelle Modelle und Texturen | nein | 5 | Roblox-Grenzen unbekannt | Stilbruch | erst ein Probestück in Phase 7 | – |
| Creator Store | fremde Modelle und Töne | nein | 3 | 0 | **versteckte Schadskripte** | nur Töne/Bilder; Modelle nur nach Prüfung | – |
| Plugins | Rojo | ja | 9 | 0 | fremde Plugins können Hintertüren haben | nur Rojo | Plugin-Ordner: nur Rojo |
| Open Cloud | Bilder und Modelle hochladen | ja | 8 | frei bis Kontingent | Schlüssel | nur nach deinem Ja je Ladung | 39 Uploads |
| UIShadow, Einzel-Ecken, bessere Verläufe, UI-Stile (voll veröffentlicht) | Oberfläche ohne Hochladen verschönern | nein | 9 | 0 | neu | **nutzen in Phase 5/6** | Ankündigungen (Quellen) |
| UI-Partikel (veröffentlicht) | Belohnungen funkeln | nein | 7 | 0 | Leistung am Handy | Probe in Phase 6 | Ankündigung |
| Neue Audio-Schnittstelle | Ton mit Schichten | nein (alt: `Sound`, 8 Stellen) | 6 | 0 | Umbau | Phase 7 prüfen | Roblox-Empfehlungsliste |
| ConfigService | Werte live ändern, A/B-Test | nein | 7 | 0 | – | Phase 9/10 | – |
| AnalyticsService | wo Spieler abspringen | ja | 8 | 0 | – | ergänzen (Trichter) | 22 Dateien |
| Input Action System | Controller und Handy-Eingaben | nein | 5 | 0 | Umbau | Phase 9 | – |
| Party-API, Freunde-Bestenliste | zusammen spielen | nein | 6 | 0 | – | Phase 8 | – |
| UIBlur, AnimatedImage, neue Figur-Steuerung | – | nein | 3 | 0 | noch Beta | weglassen | Ankündigungen |

## c) Design und Kunst

| Name | Wofür hier | Genutzt | Nutzen | Kosten | Lizenz | Risiko | Entscheidung | Beweis |
|---|---|---|---|---|---|---|---|---|
| Figma (verbunden) | Design-System und jedes Fenster zuerst entwerfen | nein → ja | 9 | 0 (Team „student“, Sitz „View“) | eigene Inhalte | Lesen laut Figma nur wenige Male im Monat; Schreiben und Bilder im Schreibschritt gingen | **nutzen (Phase 5)** | Datei „SCRAP TITAN - Design-System“ angelegt, Test-Knopf mit Schrift Fredoka gezeichnet |
| Canva (verbunden) | Spiel-Symbol, Vorschaubilder, Plakate | nein | 5 | frei mit Grenzen | Canva-Bedingungen: fertige Vorlagen-Elemente prüfen | fremde Elemente | Phase 10 | Verbindung antwortet |
| Blender 5.3 + Verbindung | eigene 3D-Modelle | ja | 9 | 0 | GPL (Programm), Modelle eigen | Skripte laufen in Blender | nutzen; Zusatz veraltet (2.3, neu 2.7) | Szene mit 134 Netzen gelesen |
| Poly Haven (in Blender) | Himmel, Texturen | nein | 4 | 0 | CC0 | – | optional, du müsstest ein Häkchen setzen | Status „off“ |
| Sketchfab, Poly Pizza | fremde Modelle | nein | 2 | 0 | je Modell verschieden | Lizenz-Fehler, Stilbruch | weglassen | – |
| KI-3D und Bild-Erzeuger in Blender | Modelle/Bilder aus Text | nein | 3 | **kostet Geld/Punkte** | unklar | Kosten | weglassen | Status „off“ |
| Kenney (4 Pakete) | Deko | ja | 7 | 0 | CC0 | keins | nutzen | eingebaut |

## d) Entwicklung

| Name | Version | Wofür | Genutzt | Nutzen | Entscheidung | Beweis |
|---|---|---|---|---|---|---|
| Git / GitHub | 2.56.1 | Sicherung, Rückweg | ja | 10 | nutzen | Zweig und Markierung gesetzt |
| GitHub Actions | `ci.yml` | prüft jeden Stand | ja | 7 | nutzen | früher repariert |
| GitHub-Befehlszeile `gh` | fehlt | CI-Ergebnis lesen | nein | 3 | weglassen (Browser reicht) | `command -v` |
| Rojo | 7.6.1 | Code ↔ Studio | ja | 10 | nutzen | läuft |
| Rokit | 1.2.0 | Versionen | ja | 7 | nutzen | läuft |
| Selene / StyLua | 0.30.1 / 2.4.1 | Fehler, Format | ja | 8 | nutzen | Haken-Test |
| luau-lsp | 1.70.1 | **Typ-Prüfung** | **nein** | 8 | nutzen: in Phase 9 aufarbeiten und ins Gate | erster Lauf: 6 s, **1611 Meldungen**, Anteil echter Fehler ungeprüft |
| Lune | 0.11.2 | 26 Prüfungen | ja | 8 | nutzen; prüft meist nur Texte, echte Verhaltens-Tests fehlen | 26/26 |
| Wally | 0.3.2 | Fremdpakete | schlecht | 2 | 5 Pakete ungenutzt → Löschliste Phase 3 | Suche in src |
| Darklua, wally-package-types | 0.19 / 1.7 | verdichten, Paket-Typen | nein | 1 | weglassen → Löschliste | – |
| Asphalt | 2.0.2 | Bilder/Töne hochladen | selten | 5 | nur nach deinem Ja | 37 Kennungen in src |
| rbxcloud | 0.17.0 | Staging-Stand | selten | 3 | behalten, nie veröffentlichen | Version |
| ffmpeg, Python, Node | 9.1 / 3.12 / 24 | Video, Skripte | ja | 6 | nutzen | Version |

## e) Wissen

| Name | Wofür | Genutzt | Nutzen | Entscheidung | Beweis |
|---|---|---|---|---|---|
| Roblox-Doku (über Studio), Roblox-Skills, Empfehlungsliste | aktueller Stand statt Erinnerung | ja | 10 | vor jeder API-Arbeit nutzen | Liste vom 10.12.2026 und Kids-Seite gelesen |
| Obsidian-Vault + Generator | Übersicht | teilweise | 4 | Phase 4: neu erzeugen oder entfernen (Generator überschreibt Handnotizen) | Prüfbericht |
| Netz-Suche | Neuigkeiten | ja | 7 | nutzen | diese Liste |

## f) Was es gibt und wir noch nicht haben
- Keine neuen Programme nötig. Die größten Hebel sind **schon da und ungenutzt**: Figma, die neuen
  UI-Funktionen von Roblox (Schatten, Verläufe, Stile, UI-Partikel), die Typ-Prüfung, ConfigService.
- Netzwerk- und UI-Bibliotheken (Blink, ByteNet, Fusion, React-Lua): weggelassen. Großer Umbau,
  für den Spieler unsichtbar, kein gemessenes Problem.

## Was Claude nicht kann oder nur du darfst
Veröffentlichen, Verkaufsartikel anlegen, bezahlen, Konto- und Ausweis-Prüfung, Passwörter,
Creator-Dashboard-Schalter, echtes Handy testen, Ton hören.

## Wichtig für die Veröffentlichung (Roblox-Regel, gelesen am 14.12.2026)
Kinder unter 16 sehen ein Spiel erst, wenn: Konto ausweisgeprüft, 2-Faktor an, Fragebogen
ausgefüllt (höchstens „Moderate“; für 5–8 Jahre „Mild“), dazu **Roblox Plus/Premium seit 2 Monaten
oder eine einmalige, erstattbare Gebühr**, und **100 aktive Spieler ab 16 in 60 Tagen**.
Quelle: https://create.roblox.com/docs/production/publishing/kids-and-select

## Sammelliste: braucht dein Ja oder deinen Klick

| Nr. | Was | Quelle | Größe | Kosten | Rechte | Nutzen |
|---|---|---|---|---|---|---|
| 1 | Blender einmal schließen und neu öffnen (Zusatz liegt schon neu auf der Platte, Blender nutzt noch den alten) | dein Klick | 0 | 0 | keine | beendet die Versions-Warnung |
| 2 | (optional) Häkchen „Poly Haven“ in Blender | Blender-Seitenleiste | 0 bis Nutzung | 0 | lädt dann CC0-Dateien | Himmel und Texturen |

## Fristen von Roblox
- 12.01.2027: `Workspace.RejectCharacterDeletions` Stufe 3 (kein Code bei uns löscht Figurteile; Textsuche)
- 21.01.2027: `GetProductInfoAsync` ohne `ProductId` bei Spielpässen (benutzen wir nicht)

## Quellen
- https://devforum.roblox.com/t/weekly-recap-december-7-december-11-2026/5027988
- https://devforum.roblox.com/t/full-release-new-ui-capabilities-shadows-individual-corners/4636263
- https://devforum.roblox.com/t/full-release-upgraded-ui-gradients/4846594
- https://devforum.roblox.com/t/full-release-ui-styling-is-officially-released/4275082
- https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/
- https://create.roblox.com/docs/production/publishing/kids-and-select

## Neu am 23.12.2026 (Teil 3)
| Name | Art | Zweck | Beweis |
|---|---|---|---|
| bild-katalog | Skill | Referenzbilder einzeln katalogisieren | einmal benutzt: 201 Zeilen im Bildkatalog |
| aufraeumen | Skill | Inventar, Hash, _archiv, Gate | einmal benutzt: 202 Dateien verschoben, Gate gruen |
| vorher-nachher-foto | Skill | feste Fotos PC/Handy | nur geschrieben; Kamera-Schleife-Regel aus echtem Fehler |
| angriff-bauen | Skill | Vorlage Gegner/Boss-Angriffe | benutzt: Nahkampf und Spucker, im Spiel gemessen |
| wow-erster-blick | Skill | erste 60 Sekunden | nur geschrieben |
| pruefer-rollen | Skill | elf Rollen | nur geschrieben |
| opus-berater | Skill + Agent berater | Opus-Rat, max 3 je Paket | einmal benutzt: fand 3 echte Fehler |
| datei_inventar.py | Werkzeug | Groesse, Hash, Verweise | einmal benutzt (Aufraeum-Inventar) |
| kontaktbogen.py | Werkzeug | Mini-Sammelbloecke je Kategorie mit Dateiname unter jedem Bild | benutzt: 16 Boegen aus 270 Bildern, einer von mir angesehen |
| gesamtsammlung.py | Werkzeug | erzeugt GESAMTSAMMLUNG.md, LUECKENMATRIX.md (mit Stand erledigt/offen und empfohlener Reihenfolge), 43 Gemini-Auftraege, liest Nachbesserungen; Zahlen (Megabyte, doppelte Hashes, Nummernluecken) werden gemessen | benutzt am 23.12.2026: 285 Bilder, 43 Auftraege (15 erledigt), 9 Nachbesserungen; Bereichs-Zuordnung von mir von Hand gesetzt (Stufe D) |
| Studio generate_mesh (hintImage + partNames) | Studio-Werkzeug | Gegner-Modell aus Referenzbild in vier Teilen, 2500 Flaechen, Textur | benutzt: 3 Gegner, LavaSlug im Spiel gesehen (B), Standard laut ANLEITUNG_GRATIS_3D |
| Studio generate_procedural_model | Studio-Werkzeug | Modell aus Primitiven per Skript | benutzt: unbrauchbar (72 Teile, schwarz), nicht verwenden |
| Studio store_image | Studio-Werkzeug | lokales Bild als IMAGEID fuer andere Werkzeuge | benutzt: 3 Hint-Bilder |
| Blender-MCP search_assets/import_asset | Werkzeug | Poly Haven, Sketchfab, Poly Pizza | geprueft: Addon zu alt, Bibliotheken aus; braucht Update mit Ja des Nutzers |
| nvidia-smi | Messung | Grafikspeicher | benutzt: RTX 4060 Laptop, 8188 MiB |
| rezepte.json (gratis3d) | Datei | Namen, Mesh-IDs, Groessen, Lage erzeugter Modelle zum Wiederaufbau | angelegt fuer 3 Testmodelle |
| Claude Design (Master-Prompt, HTML + GLB) | Claude-Funktion | Modell mit exakten Teilnamen, Dreiecksbudget, Varianten, Showcase-Seite | benutzt: Lava Snail Bot, GLB zurueckgelesen (C), ohne Referenzbild schwach in der Aehnlichkeit |
| Blender import_scene.gltf | Messung | GLB aus Claude Design in Blender pruefen | benutzt: 10 Meshes, 2463 Dreiecke, Vertexfarben |
| tools/referenzen/glb_messen.py | Werkzeug | liest eine GLB zurueck: Knoten, Hierarchie, Clips, extras, Dreiecke, Box, Boden | benutzt: Lauf 1 und Lauf 2 der Lava-Schnecke (C) |
| tests/run_all.luau Check 37 | Pruefung | GLB-Ordner `claude_design`: Namen eindeutig, Dreiecke im Budget, v2 mit 8 Clips und extras | gruen mit 4 GLB (C) |
| Claude-Design-Seite `__snail.runCheck()` | Seiten-Haken | Selbsttest der Seite als PASS/FAIL-Liste | benutzt: stimmt mit eigener Messung ueberein (C) |
| Mini-Server mit PUT (Scratchpad) | Hilfsmittel | Seite ausliefern, Bilder und GLB aus der Seite abholen | benutzt, nach Gebrauch gestoppt |
| tools/referenzen/studio_bb_aus_import.luau | Werkzeug (Studio, Edit) | baut aus einem importierten GLB die Vorlage `BB_<Id>`: Ursprung, 180 Grad, Color weiss, Glow-Attribut | geschrieben, selene 0/0/0, Lauf am Import folgt (D) |
| Studio `CreateEditableMeshAsync` | Messweg | Dreiecke je MeshPart eines importierten Modells lesen | benutzt: 2463, gleich der GLB (B) |
| claude_design/MASTER_PROMPT_v2.md | Vorlage | Master-Prompt mit Regeln A bis K aus allen Messungen | geschrieben (D), Lauf mit v2 folgt |
| tools/referenzen/studio_bb_aus_import.luau (Lauf) | Brueckenskript, gelaufen | v2-Import zu `BB_LavaSlug`, im Spiel gespawnt und fotografiert, danach Testreste entfernt | benutzt (B), Foto `claude_design_v2_lavaslug_im_spiel_pc.jpg` |
| Studio-Importer: Clips | Befund | wandelt GLB-Clips in KeyframeSequences um (ServerStorage.RBX_ANIMSAVES) | gemessen (B), 8 Sequenzen |
| tools/referenzen/pakete_bauen.py | Werkzeug | baut aus Tabelle, EnemyConfig und Modellbogen 80 Claude-Design-Pakete (40 Gegner, 12 Bosse, 20 Titanen, 8 Begleiter: PROMPT.md, Ausschnitte, ANLEITUNG.md) | gelaufen, Kontaktbogen der Vorderansichten geprueft (B) |
| tools/referenzen/bild_pruefen.py | Werkzeug | liest einen Bildordner: Pixel, Verhaeltnis, Anteil einfarbiger Flaeche, Randfarbe und Neutral, Text-Verdacht, drei Hauptfarben, Dubletten (Hash und 8x8-Hash); Tabelle und CSV | gelaufen ueber 313 Bilder in 20 s, Text-Verdacht nur Heuristik (C) |
| tools/referenzen/glb_zu_fbx.py | Werkzeug | GLB nach FBX in Blender (Hintergrund, kein Addon-Update): Hex-Namen aus extras, Boden und Blick messen, nur Meshes mit Vertexfarben | gelaufen mit LavaSlug.glb, Rueckeinlesen ok (C), Studio-Import ungemessen |
| tests/run_all.luau Test 37 | Pruefung | prueft jetzt auch `claude_design/ausgabe`: Clips mindestens 8, extras, COLOR_0, Blick -Z, Budget nach Manifest-Typ | gruen mit 6 GLB (C) |
| tools/referenzen/vollstaendigkeit.py | Werkzeug | vergleicht IDs aus EnemyConfig, BossConfig, PetConfig gegen die 80 Pakete; Pflichtinhalte je Paket (Teileliste, Hex, Budget, Widersprueche 5 gegen 2 Prozent, attack1); v2-Prompts gegen die 206 Kandidaten | gelaufen: keine Waisen, 77 v2 fehlen, 0 von 80 mit konkreter Teileliste (C) |
| tools/referenzen/lauf_messen.py | Werkzeug | misst eine gelieferte GLB: Dreiecke gegen Budget, eindeutige und sprechende Namen, 10 Clips, extras, COLOR_0, Glow, Blick, Box gegen Ziel, Unterkante, Dateilaenge; Tabellenzeile fuer MODELLVERGLEICH | SnowGolem und CamoStalker GRUEN, LavaSlug ROT (2 generische Namen), abgeschnittene Datei erkannt (C) |
| tools/referenzen/schlank_bauen.py | Werkzeug | baut aus einem Paket-PROMPT.md die schlanke Fassung PROMPT_schlank.md (ohne Audio, Effekte, Oberflaeche; mit Teiletabelle und festen Clipnamen); Original bleibt | 4 Testpakete gebaut, 12 Prozent kuerzer, Wirkung auf das Limit ungemessen |
| tools/referenzen/annehmen.py | Werkzeug | Annahme-Automat: eingang\ lesen, Dateien nach Inhalt erkennen (GLB-Kopf, HTML, Manifest), Id pruefen, Dubletten per Hash, Versionen, Ablage in fassungen/seiten/ausgabe, lauf_messen, Bericht mit Fix-Nachrichten, INDEX.md; --suche und --kopiere fuer Downloads (nur lesend/kopierend) | gelaufen mit 3 Lieferungen; Angriffe (abgeschnittene GLB, falsche Id, drei Lieferungen derselben Id, kaputte HTML, Muelldatei) bestanden nach Korrektur (C) |
| tools/referenzen/wache.py | Werkzeug | beobachtet eingang\ im Vordergrund und startet annehmen.py bei neuen Dateien; Beenden mit Strg+C | Syntax geprueft (C), nicht dauergelaufen |
| tools/referenzen/glb_render.py | Werkzeug | Blender im Hintergrund rendert eine GLB (vorne, Seite, hinten, schraeg, zwei Silhouetten, Workbench mit Vertexfarben) | 3 Modelle gerendert (C) |
| tools/referenzen/sil_iou.py | Werkzeug | Umriss-Deckung Referenzbild gegen Render, Seitenverhaeltnis beider | LavaSlug 0,68/0,70, SnowGolem 0,75/0,74, CamoStalker 0,54/0,43 (C, Naeherung) |
| tools/referenzen/bb_bauen.luau | Werkzeug | allgemeine Studio-Bruecke fuer `_spielnamen.glb`: baut BB_<Id> aus dem Import, Hex aus dem Namen, Glow, Box gegen Ziel; alte Fassung bleibt als _alt | stylua und selene sauber, noch nicht in Studio gelaufen (D) |
| tools/referenzen/glb_vertexfarben_weiss.py | Werkzeug | schreibt eine Kopie einer GLB mit weissen Vertexfarben (COLOR_0 = 1), Eingabe bleibt unveraendert | LavaSlug: 21 Teile, alle weiss, Dreiecke/Box/Clips unveraendert (C) |
| tools/durchsatz.py | Werkzeug | Durchsatz aus Git-Log und Maengelliste: aktive Stunden, Commits mit src/, neue und erledigte Maengel je Tag, --tagesbericht schreibt docs\qualitaet\tagesbericht.md | gelaufen, zweites Verfahren gleiche Zahlen (274 von 733) (C) |
| tools/vorab.py | Werkzeug | Dateiebene-Vorpruefung in unter 1 s: strict Zeile 1, rbxassetid-Whitelist, Trove-Pfad, string.format-Prozentzeichen, Glyphen, SCHEMA_VERSION, && in ps1; --geaendert prueft nur Geaendertes | 0 Fehlalarme auf 265 Dateien, 4 Angriffe erkannt (C) |
| tools/referenzen/stapel.py | Werkzeug | Stapel 5 bis 10 Modelle: Trockenlauf-Tabelle, --vorbereiten (weisse GLB), --kopieren, --luau (Studio-Skript), druckt den Upload-Satz fuer den User | 3 Angriffe (falsche Id, 11 Modelle, fehlende GLB) nach Korrektur bestanden (C) |
| tools/referenzen/bb_stapel.luau | Werkzeug | Studio-Bruecke fuer einen Stapel BB_<Id> (Liste zwischen STAPEL-ANFANG und -ENDE) | stylua und selene sauber; Logik in Studio bestaetigt (B), Datei selbst noch nicht ausgefuehrt |
| tools/referenzen/glb_clips.py | Werkzeug | liest Animationen aus der GLB: --messen (Dauer, Schleifennaht, Schlagmoment gegen Auftakt) und --luau (Tabelle fuer das Spiel, konstante Kanaele komprimiert) | LavaSlug und SnowGolem gemessen, zweites Verfahren stimmt (C); Abspieler nicht gebaut |
| tools/vorab.py (Regel 9) | Werkzeug | Fremdnamen-Naeherung (bekannte Figuren und Spiele) in src | Wegwerf-Datei erkannt, 0 Fehlalarme auf 266 Dateien (C) |
| tools/referenzen/glb_clips.py --rig | Werkzeug | schreibt src/shared/config/EnemyClips/<Id>.luau (Rig, Pivot, Transform je Bild) aus der GLB | SnowGolem und LavaSlug, Test 38 gruen, im Spiel abgespielt (B) |
| src/shared/utils/EnemyAnimRig.luau | Spielcode | Server haengt Motor6D-Kette an; Client wandelt Daten in CFrames und liest Posen | Schalter aus: Smoketest 40/0; an: 35 und 21 Gelenke im Spiel (B) |
| src/client/controllers/EnemyAnimController.luau | Spielcode | spielt idle, walk, attack (nach Serverzeit), hit, death am Client ab, begrenzt auf 14 (5 bei wenig Effekte) nahe Gegner | idle, walk, attack, hit, death im Spiel gemessen (B; Treffer teils lokal ausgeloest); Handy unbekannt |
| tools/referenzen/pakete_bauen.py --korrekturen | Werkzeug | haengt KORREKTUR.md eines Pakets als letzten Abschnitt an dessen PROMPT.md (ohne Neuschneiden der Bilder, nie doppelt) | SnowGolem und LavaSlug, zweiter Lauf 0 Aenderungen (C) |
