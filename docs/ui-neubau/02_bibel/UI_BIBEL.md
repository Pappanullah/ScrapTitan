# UI-BIBEL "SCRAP-TITAN-STYLE" (Version 0.1, 19.12.2026)
Einzige Quelle fuer die Gestaltung. Belege: `docs/ui-neubau/01_analyse/ZUSAMMENFASSUNG.md` und `docs/ui-referenzen/<Nr>/`. **Alle Pixelmasse sind Entwurfswerte (D/E), erst im Spiel auf Stufe B zu pruefen.** Keine Glyphen, keine Emojis, kein Robux-Logo-Nachbau, keine kopierten Grafiken.

## 1. Leitidee
**Ein Spielzeug-Schrottplatz.** Buntes Plastikspielzeug trifft Industrie-Schrott: dicke weiche Formen, glaenzende Kanten, Kupfer-/Messing-/Stahl-Akzente, Nieten, Zahnraeder, Warnstreifen, Neon-Funken. Hell, farbig, freundlich, nie grau-duester. Die Hauptaktion ist immer die groesste und hellste Flaeche (Beleg: 009/slide_01, grosser gruener Kaufknopf).
Was wir von den Referenzen lernen (Prinzip, nicht Kopie): Farbe je Fenster im Titelband (001, 009), dicke dunkle Kontur (001, 005), 3 Knopf-Zustaende (013/s01), Seltenheit mit Farbe plus Text (003/s03). Eigenes Merkmal: statt Noppen **Nieten und Zahnrad-Rapport**, Band mit Warnstreifen-Kante, Kupfer-Schrauben in den Ecken.

## 2. Farbsystem
Bestehendes Theme "Bright Scrapyard Neon" (`UiTheme.COLORS`, nicht aendern):
| Rolle | Schluessel | RGB | HEX |
|---|---|---|---|
| Text Haupt | TEXT_MAIN | 255,255,255 | #FFFFFF |
| Text gedaempft | TEXT_DIM | 196,206,232 | #C4CEE8 |
| Geld/Standard-Akzent, Warm | ACCENT_AMBER | 255,176,32 | #FFB020 |
| Gold/Belohnung/Geld | ACCENT_GOLD | 255,210,63 | #FFD23F |
| Info/Kampf/Technik | ACCENT_CYAN | 30,200,255 | #1EC8FF |
| Gefahr/Verlust | ACCENT_DANGER | 255,72,62 | #FF483E |
| Erfolg/Kaufen | ACCENT_SUCCESS | 67,217,89 | #43D959 |
| Premium/Selten | ACCENT_MAGENTA | 188,104,255 | #BC68FF |
| Hintergruende | BG_VOID/DARK/PANEL/ELEVATED/CARD/GLASS | 16,19,38 bis 44,54,95 | #101326 bis #2C365F |
| Kontur | OUTLINE | 14,17,30 | #0E111E |
**Regeln:** max. 3 Hauptfarben je Fenster plus 1 Akzent. Gefahr nur Rot, Erfolg nur Gruen, Geld nur Gold/Gelb, Premium nur Violett. Titelband-Farbe = Fensterthema (Shop Amber, Quests Gruen, Index Cyan, Skills Rot, Daily Violett, Pass Gold).
**Offener Punkt:** Das bestehende Theme hat sehr dunkle Hintergruende (BG_*). Die Referenzen mit den besten Noten (008, 009) haben HELLE Flaechen. Vorschlag: Innenflaechen auf BG_CARD anheben (heller) und helle Karten nutzen; Entscheidung braucht Vorher/Nachher im Spiel.
**Seltenheiten** (6 Stufen, Farbe + Text + Rahmenform, nie nur Farbe): Gewoehnlich, Selten, Episch, Legendaer, Mythisch, Geheim. Vorhandene Schluessel decken nur 4 sauber ab (Selten=ACCENT_CYAN, Episch=ACCENT_MAGENTA, Legendaer=ACCENT_GOLD, Mythisch=ACCENT_DANGER). **Fehlend:** Gewoehnlich (Stahlgrau) und Geheim (Regenbogen-Streifen). Siehe `VORSCHLAG_NEUE_FARBEN.md` (wartet auf Dein Ja; bis dahin nichts einbauen).

## 3. Typografie
Vorhanden im Spiel: `Enum.Font.FredokaOne` (Titel, Zahlen), `Enum.Font.GothamBlack/GothamBold` (Beschriftung, Fliesstext). Weiter verwenden, kein neuer Font.
| Stufe | Font | Desktop px | Handy px | Kontur | Farbe |
|---|---|---|---|---|---|
| Display (Bossname, Sieg) | FredokaOne | 48 | 36 | 3, OUTLINE | TEXT_MAIN/Gold |
| Titel (Fenster) | FredokaOne | 28 | 22 | 2, OUTLINE | TEXT_MAIN |
| Untertitel | GothamBlack | 20 | 16 | 1.5 | TEXT_MAIN |
| Fliesstext | GothamBold | 16 | 14 (Minimum) | keine | TEXT_DIM |
| Zahl gross | FredokaOne | 32 | 24 | 2 | Gold |
| Zahl klein | GothamBlack | 16 | 14 | 1.5 | TEXT_MAIN |
| Beschriftung/Knopf | GothamBlack | 18 | 14 | 1.5 | TEXT_MAIN |
Regeln: nie unter 14 px; Knopftext hoechstens 3 Woerter; Grossschreibung nur bei Knoepfen und Titeln; Deutsch im Spiel, Umlaute pruefen. **Zahlenformat:** 1.2K, 3.4M, 5.6B, T, Qa (wie bisher im Spiel pruefen). Zeit: `2:34`, ab 1 Std `1 Std 4 Min`.

## 4. Bauteil-Katalog (Auszug, vollstaendig in Arbeit)
Schichtaufbau Fenster von hinten nach vorn: (1) Aussenkontur 3 px OUTLINE, (2) Farbrand 4 px in Fensterfarbe, (3) Innenkante 1.5 px hell (35 % weiss, oben), (4) Innenflaeche, (5) Glanzstreifen diagonal 8 % weiss im Band. Bei LowVfxMode kein Glanz-Tween.
| Bauteil | Entwurf (Desktop) | Zustaende | Referenz |
|---|---|---|---|
| Fenster klein | 420x300 | normal | 009 |
| Fenster mittel | 640x420 | normal | 001 |
| Fenster gross | 860x540 (max 90 % Breite Handy-Hochformat NICHT erlaubt, siehe 5) | normal | 005 |
| Titelband | 56 hoch, Symbol 48 links ueberlappend | Farbe je Fenster | 001/s02 |
| Schliessen-Knopf | 56x56 (Handy min 48), rot, Block in Bandhoehe | normal/hover/gedrueckt | 013/s01 |
| Primaerknopf | 56 hoch, min 140 breit, gruen, Glanz oben, dunkle Lippe unten | normal, hover (+heller), gedrueckt (0.95 skaliert), gesperrt (grau, Schloss-Bild) | 009/s01 |
| Sekundaerknopf | wie Primaer, Cyan | wie oben | 009 |
| Gefahrknopf | rot | wie oben | 013 |
| Premium-Knopf | violett, Preis rechts (ohne Robux-Logo, eigenes Symbol) | wie oben | 001/s01 |
| Tab | Pille 44 hoch, aktiv groesser (1.15) und heller | aktiv/inaktiv | 015, 009 |
| Slot | 96x96 Desktop, 80x80 Handy | leer, gesperrt, neu, ausgewaehlt, Stueckzahl-Plakette | 007, 005 |
| Fortschrittsbalken | 28 hoch, Zahl IN der Leiste, segmentierbar | leer/voll/Glanz | 001/s01, 006/s02 |
| Waehrungs-Pille | 40 hoch, Symbol ueberlappt links | normal/aenderung | 003/s01 |
| Toast | 64 hoch, 5 Arten (Erfolg, Info, Warnung, Fehler, Belohnung) | einblenden 0.25 s | -- |
| Bestaetigungs-Dialog | klein, Abbrechen links (Sekundaer), Bestaetigen rechts, bei teuren Kaeufen Pflicht | -- | 002/s03 |
| Interaktions-Plakette [E] | 40x40 Quadrat mit Tastenbuchstabe | -- | 005/s02 |
Alle weiteren Bauteile (Tooltip, Banner, Eingabefeld, Schieberegler, Schalter, Dropdown, Scroll, Abzeichen, Timer, Sperr-Schild, Kompass, Fadenkreuz, Schadenszahlen, Ladebildschirm, Todes-/Sieg-Bildschirm) folgen in Version 0.2.

## 5. Layout
Raster 8 px, Fensterrand innen 16 px (Handy 12), Abstand zwischen Karten 12. **UIScale:** `scale = clamp(min(vx/1920, vy/1080), 0.52, 1.45)` (entspricht der bestehenden Logik in `UiTheme`, aus Code gelesen). Handy-Querformat 1920x477: Fenster hoechstens 90 % Hoehe NIE; Fenster max 80 % der Hoehe, 70 % der Breite. Joystick-Bereich (links unten, ca. 25 % Breite x 40 % Hoehe) und Sprung-Bereich (rechts unten) bleiben frei. **Ein Fenster zur Zeit**: neues Fenster schliesst das alte (Animation 0.15 s), Esc/Zurueck schliesst. HUD-Flaeche <= 20 bis 25 %: oben links Geld + Beutel, oben Mitte Boss/Event, oben rechts Einstellungen/Boni, links Menue (max 6 Kacheln), rechts Aktion, unten Mitte Kaufhinweis. **Referenz-Warnung:** 007/s02 hat 20+ Kacheln und ist zu voll.

## 6. Animation (Entwurf, "Empfehlung, nicht belegt")
| Muster | Dauer | Easing | Weite | LowVfx |
|---|---|---|---|---|
| Fenster oeffnen | 0.22 s | Back Out | Skala 0.85 zu 1.0 | 0.08 s ohne Skala |
| Fenster schliessen | 0.15 s | Quad In | 1.0 zu 0.9, Alpha 0 | sofort |
| Knopf druecken | 0.06 s runter, 0.12 s zurueck | Quad | Skala 0.95 | gleich |
| Atmen/Schweben | 2 s Schleife | Sine | +-3 px | AUS |
| Glanz-Durchlauf | 0.6 s alle 4 s | Linear | quer | AUS |
| Zahl hochzaehlen | 0.6 s | Quad Out | -- | sofort |
| Toast | 0.25 s ein, 2.5 s stehen, 0.2 s aus | Back Out | von oben 24 px | 0.1 s |
Alle Tweens ueber Trove aufraeumen, PlayerRemoving-Cleanup, keine Endlosschleifen ohne Not, keine Tween-Neuanlage pro Frame.

## 7. Ton der Oberflaeche (nur Beschreibung, keine IDs)
Klick kurz-hell (50 ms), Oeffnen aufsteigend (150 ms), Schliessen absteigend, Kaufen "Kassenklingel" (300 ms), Fehler dumpf-kurz, Belohnung funkelnd 600 ms, je Seltenheit eigene Jingle-Laenge (Gewoehnlich 0.3 s bis Geheim 1.5 s), Hover-Tick 20 ms nur Desktop. `MuteAudio` respektieren. Hochladen/Audio-IDs nur nach Deinem Ja, nur in `AsphaltAudioAssets`.

## 8. Barrierefreiheit
Text-Kontrast >= 4.5:1 (weiss auf Band mindestens dunkel genug: der Vorlagen-Wert 2.9:1 ist **nicht** erlaubt). Seltenheit nie nur Farbe: Text-Pille + Rahmenform (Gewoehnlich rund, Selten Eck-Nieten, Episch Zackenrand, Legendaer Krone-Kante, Mythisch Flamme, Geheim Regenbogen-Streifen). Touch >= 48x48, Option "weniger Bewegung" schaltet Atmen/Glanz/Wackeln ab (Anbindung an LowVfxMode).

## 9. Verbote
Keine Emojis/Glyphen (auch nicht die frueheren Whitelist-Zeichen), keine Farben ausserhalb Theme, kein Fenster ueber 80 % Handy-Hoehe, kein Text unter 14 px, kein Fake-Zeitdruck/Fake-Knappheit (siehe 003, 009 als Negativbeispiel), kein verstecktes X, keine fremden Marken, kein Robux-Symbol-Nachbau, keine Kopien der Referenzbilder, Kaufknopf nie ohne sichtbaren Preis und Bestaetigung bei Echtgeld.

## 10. Bildspezifikation
PNG, sRGB, transparent, 2 bis 4 px Reserve, keine weissen Raender. Rahmen <= 512x512 als 9-Slice (Slice-Werte je Rahmen in `04_ergebnisse/<bereich>/slices.md`), Icons 128 oder 256, Hintergruende <= 1024x1024. Dateiname `UI_<Bereich>_<Name>_<Variante>_<Groesse>.png`. Budget Handy: Texturspeicher fuer UI <= 24 MB, Ziel <= 60 Bilder in 3 Atlanten (Entwurf).
**Stilziel Icons:** dunkle, zur Fuellfarbe passende Kontur ca. 6 bis 8 % der Symbolgroesse, ein Glanz oben links, 2 bis 3 Toene, leicht von oben (Beleg 012/slide_02). Motive eigen zeichnen.

## 11. Offene Punkte
1. HEX-Werte der Referenzen per Python messen (Pipette).
2. Seltenheits-Neufarben und Glanz-Farbe bestaetigen lassen.
3. Hell vs. dunkel: Vorher/Nachher im Spiel.
4. Bauteile Tooltip bis Sieg-Bildschirm vervollstaendigen.
5. Handy-Hochformat-Regeln im Spiel testen.
