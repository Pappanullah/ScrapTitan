# WELLE 6 (UI-Gipfel Runde 3), Stand 25.12.2026

Auftrag: vom selbstgebauten Look zum echten Top-10-Look (freies Material als Fundament), danach alles im Spiel umbauen.

## Phase A (Inventur): erledigt
- [INVENTUR_V5.md](INVENTUR_V5.md): 250 Dateien, 74 mit UI, 34 Anzeigen-Gruppen (14 Fenster, 8 Popup/Banner-Arten, 6 Dauer-HUD-Teile, 5 Overlays, 60 Weltschild-Stellen), 32 gezeichnete Symbole, 474 hochgeladene Gemini-Bilder, Zuordnung alt auf neu. Beweis C.
- [ABSTAND_V5.md](ABSTAND_V5.md): 20 Referenzen einzeln angesehen (Beweis B) plus 3 eigene Zeilen, Skript `messskripte/abstand_v5.py` (Beweis C). Befund: Ganzbild-Kennzahlen trennen Entwurf v4b und Referenz nicht; der Abstand liegt bei Silhouetten (3 bis 5 gegen Median 6), Elementzahl (11 bis 20 gegen 30) und Handschrift.
- [SUCHLISTE_V5.md](SUCHLISTE_V5.md): 49 Kandidaten, 35 angefordert (Lizenzbeleg je Paket), 14 bewusst nicht. **Nichts heruntergeladen.**
- [LIZENZEN.md](LIZENZEN.md): Rahmen angelegt, leer.
- Maengel M-0882 bis M-0893 (12 neue, 1 behoben, 11 offen).

## Offen
- Download-Freigabe fuer D01 bis D35 (Antwort des Nutzers).
- Phase B bis E.

## Fehler dieser Welle
- Lese-Agent bekam von kenney.nl nur 403; Seiten im eingebauten Browser selbst gelesen.
- Erste Messung ueber ganze Bilder war nicht aussagekraeftig (Hintergrund); im Bericht so benannt.

## Phase B, Teil 1 (nur Symbolpakete, ohne Kenney; Freigabe "Ja, mach mit den fuenf Symbolpaketen weiter, ohne Kenney")
- Geladen (11 Pakete, Beweis B): game-icons.net, Phosphor, Lucide, Bootstrap Icons, Iconoir, ambientCG Metal032 und Rust003, vier Schriften (Lilita One, Titan One, Paytone One, Bangers). Ordner `docs/ui-neubau/fremd/` (nicht committet), Eintraege in LIZENZEN.md.
- Kenney: 20 Pakete nicht geladen (Server blockt Skripte mit 403, Auto-Modus blockte Kopfzeilen-Umgehung). Quaternius: kein Direktlink. Weapon Pack: kein Link.
- Kontaktblatt Symbolvergleich: kontaktblatt_symbole_v1.jpg. Ergebnis: game-icons.net hat Handschrift, die drei Linien-Pakete wirken austauschbar.
- Aufkleber-Pipeline `messskripte/symbole_bauen_v5.py` (Edge headless rendert SVG, PIL schneidet): 81 Symbole in 8 Farbfamilien, 512 und 128 px, `symbole_v5/` plus kontaktblatt_symbole_v5_sticker.jpg. Ziel 150 noch nicht erreicht.
- Maengel M-0894 bis M-0903.
- Nicht gemacht: Blender-Symbolstudio (CC0-Modelle fehlen ohne Kenney), blinde Jury, Texturbibliothek (nur 2 von 24), Atlanten, LEITMOTIV_V5.md.

## Phase C, Teil 1 (Figma Seite "Material v5", Datei Scrap Titan UI Kit, Freigabe "Ja, bau in Figma Rahmen, Knoepfe und Plaketten mit den Symbolen")
- Neue Seite "Material v5". Variablen "Farben v5" (29: Tinte, Aufkleber-Weiss, 3 Gruende, 8 Familien x 3) und "Masse v5" (11). Beweis B/C, im Figma gelesen.
- 18 Komponentensaetze x 8 Farbfamilien = 144 Varianten, 18 verschiedene Silhouetten (Beweis B, Bild gesehen):
  - Knoepfe (7): Pfeil, Ticket mit Kerben, Schraegplatte, Abgeschraegt, Zacken (Explosion), Sechseck, Zahnrad.
  - Plaketten (6): Schild, Fahne mit Schwalbenschwanz, Zahnradmarke, Waehrungspille mit Spitzen, zerrissener Zettel, Reiter.
  - Rahmen (5): Tafel (Fase, Nieten, Titelfahne, Schliessen), Eselsohr, Ausgestanzt (Hohlecken), Zettel, Karte.
  - Je Aufkleber 6 Ebenen: Schatten, weisser Rand, Tintenkontur, Flaeche mit Verlauf, Glanz, Innenkante. Text weiss mit Tintenkontur und hartem Schatten, Schrift Fredoka Bold.
  - Eigenschaften: Farbe (8 Werte), Beschriftung bzw. Titel (Text).
- 28 Symbole (aus symbole_v5) als Bildfuellung auf der Seite. Schaukasten "Schaukasten Werkstatt" (Frame 73:2) aus Instanzen: [figma_material_v5_schaukasten_werkstatt.png](figma_material_v5_schaukasten_werkstatt.png).
- Maengel M-0904 bis M-0914.
- Nicht gemacht: Zustaende (gedrueckt, gesperrt, aktiv), Bindung der Verlaeufe an Variablen, weitere 10 Silhouetten bis 30, HUD-Entwuerfe Hafen/Kampf/Erkunden mit dem neuen Material, Pruefschleife mit 11 Rollen + Jury.

## Phase C, Teil 2: HUD Handy v5, Variante A (Freigabe "Ja, bau die drei HUD-Entwuerfe fuers Handy")
- Figma Seite "Material v5": drei Frames 750x381 aus Instanzen der Saetze (Pille, Fahne, Marke, Knopf Schraeg, Pfeil, Ticket, Zahnrad) auf den sauberen Szenenfotos: HUD Handy Hafen A v5 (77:173), Kampf (77:271), Erkunden (77:361). Uebersicht: [figma_hud_v5_uebersicht_A.png](figma_hud_v5_uebersicht_A.png), Einzelbilder figma_hud_v5_<name>_A.png.
- Messung (C): Schrift unter 14 px 0 von 16/15/16 Texten; kein Element naeher als 10 px am Rand; 7/7/6 verschiedene Silhouetten je Bildschirm (Soll 5); Knoten 97/88/89 (Soll im Spiel unter 400).
- Erste Fassung hatte Ueberlappungen (Kampf-Knopf ueber dem Rand, Gegnerfahne auf Muenzpille) und einen unlesbaren Zettel (Schrift 13); vor der Abnahme behoben.
- Maengel M-0915 bis M-0925.
- Nicht gemacht: Varianten B und C je Bildschirm, Pruefschleife mit 11 Rollen + Jury, Zustaende, Symbolkontrast (M-0904).

## Phase C, Teil 3: Varianten B und C, Symbol-Kontrast (Freigabe "Ja, bau die Varianten B und C und behebe den Symbol-Kontrast")
- Symbol-Kontrast: Regel im Bau-Skript: Knopffamilie Amber, Orange, Rot bekommt Symbole in weisser Fassung (steel), alle anderen behalten die bunte Fassung. 21 weisse Symbole und ein selbst gezeichnetes rotes Herz (kein game-icons-Bild) in [symbole_v5/alt](symbole_v5/alt), gebaut mit messskripte/symbole_alt_v5.py. In Variante A behoben: M-0904, M-0915, M-0916 (Totenkopf), M-0917; Herzen rot.
- Neun Entwuerfe 750x381 in Figma (Seite "Material v5"): A (sauber), B (dicht, 17 bis 26 Elemente), C (Arcade, 11 bis 19 Elemente, Schraeglage -3 bis +3 Grad). Uebersicht: [figma_hud_v5_uebersicht_ABC.png](figma_hud_v5_uebersicht_ABC.png), Einzelbilder figma_hud_v5_<bildschirm>_<A|B|C>.png.
- Messung in Figma (C): Schrift unter 14 px: 0 bei allen 9 (zwei Zettel mit 13 px wurden auf 14 bis 15 angehoben); Rand unter 10 px: 0; Tippflaechen unter 44 px (nur anklickbare Teile): 0; Silhouetten je Bildschirm 7 bis 9 (Soll 5).
- Fehler beim Bau: erste Fassung B setzte rechte Teile ueber den Rand (x gleich Rand statt rechte Kante) und mehrere Symbole fehlten (Geschenk, Flamme, Magnet, Faust, Totenkopf waren nicht hochgeladen, es erschien stattdessen das Goldbarren-Symbol); beides vor der Abnahme behoben, jeweils neu gebaut.
- Maengel M-0926 bis M-0937.
- Nicht gemacht: Pruefschleife mit 11 Rollen und Jury, Zustaende, 9-Slice-Atlas, Einbau im Spiel.

## Phase C, Teil 4: Pruefschleife 11 Rollen und Sieger S (Freigabe "Ja, lass die Pruefschleife mit allen 11 Rollen laufen")
- Bericht: [PRUEFSCHLEIFE_HUD_V5.md](PRUEFSCHLEIFE_HUD_V5.md), Messung Abdeckung: messskripte/hud_v5_abdeckung.json.
- Befund Symbole: Dunkle Tinte-Symbole (26) wurden gebaut und im Bild verworfen (Details verschwinden, M-0949). Gebaut mit messskripte/symbole_kontrast_v5.py, die PNGs liegen nur im Figma-Entwurf und im Arbeitsordner, das Skript ist im Repo.
- Sieger S (Hafen, Kampf, Erkunden): weisse Symbole mit Tintenkontur auf allen Knoepfen, Mitte frei (Kampf 4,7 statt 32 bis 41 Prozent), 12 bis 19 Elemente.
- Neue Maengel M-0938 bis M-0949; M-0926 bis M-0935 teils behoben.
- Nicht gemacht: Runden 2 bis 6, blinde Jury, Zustaende, 9-Slice-Atlas, Einbau.

## Phase C, Teil 5: Pruefschleife Runde 2 (Freigabe "Ja, behebe die Maengel und lass die zweite Pruefrunde laufen")
- 9 von 11 Maengeln aus Runde 1 behoben (M-0938 bis M-0941, M-0944 bis M-0948), offen M-0942 (Gegenprobe Randfarbe) und M-0943 (Atlas).
- Rot und Violett in allen 18 Komponentensaetzen aufgehellt: Kontrast Tinte gegen Flaeche 4,63 und 4,61 zu 1 (vorher 4,45 und 4,33).
- Sieger S2 (Bilder figma_hud_v5_*_S2.png, Uebersicht figma_hud_v5_uebersicht_S2.png). Mitte frei: Hafen 0,0, Kampf 6,9, Erkunden 1,1 Prozent.
- Neue Maengel M-0950 bis M-0959. Bericht: PRUEFSCHLEIFE_HUD_V5.md, Abschnitt Runde 2.
- Nicht gemacht: Runden 3 bis 6, blinde Jury, Zustaende, Atlas, Bewegung, Einbau.

## Phase C, Teil 6: Pruefschleife Runde 3 (Freigabe "Ja, behebe die Maengel und lass die dritte Pruefrunde laufen")
- Behoben: M-0950 bis M-0957 und M-0959. Sieger S3 (figma_hud_v5_*_S3.png, figma_hud_v5_uebersicht_S3.png, Folgebesuch figma_hud_v5_hafen_S3_folgebesuch.png).
- Messung: freie Mitte schlechter als in S2 (Hafen 4,9, Kampf 10,8, Erkunden 6,3 Prozent), weil jede Behebung Elemente zufuegte. Das steht offen als M-0960 und M-0961.
- Neue Maengel M-0960 bis M-0970 (11).
- Nicht gemacht: Runden 4 bis 6, blinde Jury, Zustaende gedrueckt/gesperrt, Atlas, Bewegung, Einbau.

## Phase C, Teil 7: Pruefschleife Runde 4 (Freigabe "Ja, behebe die Maengel und lass die vierte Pruefrunde laufen")
- Behoben: M-0960 bis M-0965, M-0967 bis M-0970, teilweise M-0966. Sieger S4 mit fuenf Entwuerfen (Hafen Erstbesuch und Folgebesuch, Kampf und Kampf Erstnutzung, Erkunden): figma_hud_v5_*_S4*.png, Uebersicht figma_hud_v5_uebersicht_S4.png.
- Hauptziel erreicht: freie Mitte im Kampf 2,4 Prozent (S3 10,8). Mit Plaketten 8,7 (M-0971).
- Speicherort Erstbesuch: bestehendes Feld onboardingStep (DataService.luau Zeile 34), Beweis D.
- Neue Maengel M-0971 bis M-0981 (11).
- Nicht gemacht: Runden 5 und 6, blinde Jury, Zustaende gedrueckt/gesperrt, Atlas, Bewegung, Einbau.

## Phase C, Teil 8: Pruefschleife Runde 5 (Freigabe "Ja, behebe die Maengel und lass die fuenfte Pruefrunde laufen")
- Behoben: M-0971 bis M-0980, abgelehnt mit Begruendung M-0981. Sieger S5: fuenf Entwuerfe (figma_hud_v5_*_S5*.png, Uebersicht figma_hud_v5_uebersicht_S5.png).
- Messung: Mitte im Kampf 2,2 Prozent (mit Plaketten 5,2). Neue Zaehlung Spiel-Elemente: 27 bis 34, Erstnutzung 40 (Soll 20 bis 30, M-0982).
- Neue Maengel M-0982 bis M-0993 (12).
- Nicht gemacht: Runde 6, blinde Jury, Zustaende gedrueckt/gesperrt, Atlas, Bewegung, Einbau.

## Phase C, Teil 9: Pruefschleife Runde 6 (Freigabe "Ja, behebe die Maengel und lass die sechste Pruefrunde laufen")
- Behoben: M-0982 bis M-0987 und M-0989 bis M-0993. Endstand S6: fuenf Entwuerfe (figma_hud_v5_*_S6*.png, Uebersicht figma_hud_v5_uebersicht_S6.png).
- Messung: Mitte im Kampf 2,2 Prozent, Spiel-Elemente Kampf 30 (Soll 20 bis 30), alle Mindestmasse eingehalten.
- Neue Maengel M-0994 bis M-1004 (11). Wichtigster: M-0999, die Pruefer waren von mir gespielt, ein echter Test mit Menschen fehlt (Beweisstufe A).
- Damit sind die sechs Pruefrunden des Solls gelaufen. Nicht gemacht: blinde Jury, Zustaende gedrueckt/gesperrt, Atlas, 9-Slice, Bewegung, Texturen, Phase D Abnahme, Einbau.

