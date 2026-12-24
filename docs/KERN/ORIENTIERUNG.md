# Wo liegt was (Stand 24.12.2026)

Eine Seite. Gilt fuer den Kernauftrag (docs/PROMPT_KERNAUFTRAG.md). Zahlen: docs/ZAHLEN.md.

## Spiel (Code)
- src/client/ui: 23 Fenster- und Anzeige-Module (MainHud, Shop, Index, Settings, Daily, Quest, Skill, Trade, Season, Fusion, Customization, Victory, Loading, Toast, Minimap, Combo, ContextOffer, ActionFeed). UiKit.luau und UiTheme.luau sind das Design-System (Farben nur aus UiTheme.COLORS).
- src/client/ui/hud: 16 Fenster-Bausteine (WindowKit, ShopWindow, SkillWindow, StartHud, ShopIcons mit gezeichneten Symbolen ...).
- src/client/controllers: 55 Steuerungen (Kamera, Schnitt, Kampf-Effekte, Licht, Gegner-Animation, Audio ...). LightingController = Licht der Welt.
- src/server/services: Spiellogik (EnemyService, WorldBuilderService, SalvageService, DataService mit SCHEMA_VERSION 6 ...). src/shared: Konfiguration (config), Hilfen (utils), EnemyClips.
- tests/run_all.luau: 38 Lune-Pruefungen. tools/release_gate.ps1: Gate (11 s).

## Bilder und Material
- docs/ui-neubau/05_fertig: fertige UI-Bausteine (Rahmen, Knoepfe, Karten, Leisten, rund 255 Icons, Hintergruende, Logo, Effekte). 06_im_spiel: Fotos aus dem Spiel. 02_bibel/UI_BIBEL.md: Regeln. BILD_ZU_FENSTER.md: welches Bild fuer welches Fenster.
- docs/ui-referenzen: 16 gekaufte/gesammelte Fensterpacks als Stimmung (nur Vorbild, nie kopieren). docs/referenzen: Gegner- und Weltbogen, STILBIBEL.md, REGISTER.md.
- docs/neubau-360/fotos: Vorher/Nachher-Fotos aus Studio. docs/neubau-360/LUECKENLISTE_BILDER.md: fehlende Bilder mit fertigen Prompts. 00_BILDKATALOG.md: Katalog der Musterspiel-Bilder.
- docs/neubau-360/modelle/claude_design: 3D-Modelle aus Claude Design (pakete = Prompts, ausgabe = GLB, bericht, fassungen). assets/blender, assets/asphalt, assets/kenney: Quellen der Modelle, Texturen, Toene.

## Steuer- und Wissensdateien
- CLAUDE.md und .claude/rules: Gesetze. docs/AGENT_HANDOFF.md: Ordner, Fallstricke, Pruefbefehle. docs/FRONTPAGE_DESIGN_BIBLE.md: Top-10-Vision. docs/LAUNCH_LANDKARTE.md: Ampel. docs/WARTESCHLANGE_USER.md: was nur der User tun kann.
- docs/KERN/STATUS.md: einzige lebende Statusdatei. docs/qualitaet/maengelliste.md: alt, nur lesen.
- tools: Gate, Zahlen, vorab.py (Schnellpruefung), ui_* (UI-Bild-Pipeline), referenzen/* (Modell-Pipeline), studio (Studio-Skripte).
- .claude/skills: 15 Skills (Liste in STATUS.md unter Widersprueche). .claude/agents: bauer, berater, pruefer, sucher.

## Archiv
- _archiv/<Datum>/<Grund>/INHALT.md: verschobene Dateien (nicht in Git, lokal). Phase 0 vom 24.12.: _archiv/2026-12-24/phase0_aufraeumen.
