# STATUS Kernauftrag (24.12.2026)

Aktiver Bereich: 1 UI KOMPLETT. NEUER KURS 25.12.2026: Gestaltung ab jetzt in Figma (dann Canva), in Roblox nativ; KI-Bilder nur als Ideen. UI gilt erst als fertig, wenn der Nutzer das Vorher/Nachher-Bild als schoen bestaetigt hat. Paket 1 ist NICHT abgenommen (bisher nur Messen und Texte). Bestand: docs/ui-neubau/bestand/2026-12-25/INDEX.md.
Branch: andere-liga. Phase 0 erledigt (siehe unten).

## Abnahme Bereich 1 (Haken, wenn bewiesen)
[ ] Inventar aller UI-Elemente (Fenster, Leisten, Toasts, Billboards, Prompts, Ladezustaende)
[ ] Look-Bible in UiKit/UiTheme + Style-Tile-Foto
[ ] MainHud   [ ] Shop   [ ] Gear   [ ] Index/Buch   [ ] Karte   [ ] Einstellungen   [ ] Daily
[ ] Quests/Codes   [ ] Skill-Baum   [ ] Crafting   [ ] Begleiter   [ ] Customization   [ ] Trade
[ ] Season Pass   [ ] Fusion   [ ] Siegespanel   [ ] Ladebildschirm   [ ] Toasts   [ ] Kampfzahlen
[ ] Combo-Banner   [ ] Kontext-Angebote   [ ] Tutorial-Hinweise
[ ] Politur-Runde (Durchklick-Video), elf Pruefer-Rollen, Note mindestens 9
[ ] Gate gruen, Smoketest, Fotos PC und Handy

## Befund Paket 1 (Fotos docs/KERN/fotos/bereich1_vorher, Stufe B/D)
Gestalter-Note 5, Kind-Note 4. Selbst bestaetigt: DEV-Knopf ueber Chip, MAP/GEAR/BOOK Beschriftung angeschnitten, Collection-Schloss ueberlappt, Karte uneinheitlich (Reactor Core ohne Icon, kein Schloss), Werkstatt-Leiste ohne Namen, kleine Schrift. UI-Bibel und Bausteine existieren (docs/ui-neubau): Look-Bible nicht neu, nur durchsetzen.

## Naechste drei Schritte
1. Handy-Simulation (iphone_17_pro quer) fotografiert: Ladebild, HUD, Shop, Mehr, Aufgaben, Talente, Stil, Geschenk, Einstellungen, Sammlung, Karte, Werkstatt (docs/KERN/fotos/bereich1_nachher/*_handy_nachher.jpg). Daumen-Test HUD (8 Knoepfe) und Shop (15): kein Knopf unter 44 px, kleinste Schrift 14 (Stufe B). Zwei Maengel behoben: Karte "Du bist hier" abgeschnitten (am Handy "Hier"), Geschenk-Karten ueberlappten den Knopf (Karten 100 hoch).
2. Per Skript ausgeloest und fotografiert (PC und Handy): Drohnen-Fenster (QAOpenModal), Siegestafel (Workspace-Attribut BossRushState), Meldung, Seltener-Fund-Banner. Mangel behoben: Banner zeigte "RAREER FUND" (Teil-Ersetzung SELTEN), jetzt "RARE FIND". Kampfzahlen: im Spiel gemessen (Text, Farbe, voll sichtbar), aber nicht im Foto eingefangen (Aufnahme zu langsam). Combo-Banner nicht fotografiert: ein Teil-StateSync (nur comboCount) warf Fehler im HUD, braucht echten Spielstand. Drohnen-Fenster neu (Zustandsmarken aktiv/erledigt/gesperrt, Fenster 320 hoch) und Seltener-Fund-Banner am Handy schmaler rechts von der Mitte: im Spiel gesehen (PC und Handy, Stufe B).
3. Daumen-Test aller Fenster gemessen und behoben (docs/KERN/daumentest.md, Stufe B). Pruefer-Rollen gespielt (24.12.): 11 Berichte, 33 neue Maengel M-0814 bis M-0846 (Stand nach Runde 4: 12 behoben, 12 widerlegt, 1 Nutzer-gewollt, 8 offen). Wichtigster Fund: Titel waren nie anlegbar (behoben, Stufe B). Runde 2 behoben: Preis im Kaufknopf, Titan-Leiste auf Englisch, Drohnen 'after Laser', Aufgaben-Knopf. Offen: Farben/Breiten der Fenster (Nutzer-Entscheid), Kaufdruck-Hinweis, Ladebild-Tipp, kleine Leistungs-Punkte.

## Phase 0 (24.12.)
Verschoben nach _archiv/2026-12-24/phase0_aufraeumen: 64 Markdown-Dateien (abgeschlossene Auftraege, altes Archiv, O76/O77-Staende, Welt-Staende, Qualitaets-Runden, Abnahmen, Research). Nicht angefasst: Obsidian-Vault, docs/neubau-360 (zweite Sitzung arbeitet dort), docs/ui-neubau.

## Widersprueche in Skills/Regeln (nur gelistet, nicht geaendert)
- endlos-ausbau: Gnadenlos-Haltung und Maengelliste/Runden-Protokolle widersprechen R4 (eine Statusdatei).
- modell-pipeline: beschreibt Meshy-Ablauf; aktuell gilt Claude Design plus Stapel (memory und docs/WERKZEUGE.md).
- CLAUDE.md Abschnitt 1: nennt Andere Liga als aktuellen Stand; aktuell gilt der Kernauftrag (CLAUDE.md nicht von Hand aendern).
- CLAUDE.md und AGENT_HANDOFF: verlangen Lektuere mehrerer langer Dateien; der Kernauftrag verlangt zielgenaues Lesen.
- bild-katalog: 7er-Agenten-Teilung fuer Musterspiel-Bilder; fuer Bereich 1 nicht noetig.

## Offene Fragen an den User
- keine.

## Nebenauftrag Zweites Gehirn (Obsidian), seit 24.12.
Phase 0 bis 2 fertig (Geruest: Einstieg, Dashboard mit Bases, 13 Vorlagen). Welle 1 (12 Gesetze, Fallstricke, Beleg, 26 von 26 Stichproben) fertig; Welle 2 (209 Systeme, 94 Remotes, alte Notizen 01-03 archiviert) fertig; Befund OpenContractBoard fehlt in REMOTE_NAMES. Welle 3 (39 Konfig-Dateien, 19 Schalter, 874 Werte gegen Code geprueft) fertig. Welle 4 (155 Inhalts-Notizen aus geladenen Modulen, 1192 Zeilen geprueft) fertig. Welle 5 (Fehler-Museum mit 809 Maengeln und 12 Vorfaellen, 9 Entscheidungen) fertig. Welle 6 (17 Roblox-Funktionen mit Quelle, Befund Motor6D 18.02.2027) fertig. Welle 7 (17 Rezepte, 37 Glossar-Begriffe) fertig. Welle 8 (5 Canvas-Karten) fertig. Welle 9 (Einstiegs-Seite, Suchkarte, Zeitleiste, Journal) fertig. Phase 4: 19 von 20 Blindfragen richtig, Luecke geschlossen; Pruefskript wartet auf Ja. Phase 5: drei Pruefer, 28 Beschwerden, 21 berechtigt behoben (Beleg_Phase5_Pruefer). Pruefskript tools/vault/pruefen.luau (Gate-Schritt 9, Warnung) gebaut, workspace.json aus Git. OpenContractBoard in REMOTE_NAMES nachgetragen (95 Remotes, im Studio gemessen). Offen: zweite Pruefer-Runde. Ja-Punkte offen: workspace.json aus Git, Pruefskript tools/vault, Alt-Notizen archivieren. UI Paket 1 committet (955f5a5), Fotos in docs/KERN/fotos.
