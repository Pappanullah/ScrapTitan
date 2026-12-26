# ERGEBNIS PAKET B (26.12.2026)

Bilder: `eingang/spielzeug_fenster_a.png`, `spielzeug_popup_a.png`, `spielzeug_flaechen_a.png` (je 1344x756, lokal, nicht im Commit, Lizenz M-1026). Messskript: `messen_paket_b.py` (Beweis C), Sichtpruefung und 9-Slice-Test (Beweis B, `slice_test.png` im Scratchpad).

| Bild | Gemessen | Urteil |
|---|---|---|
| Fenster (6) | Feldzahl 6, gleich gross (0,5 %), Seitenverhaeltnis 1,25 (Soll 1,33 +-20 %), Ring links/rechts/unten 22/22/25 px, Aussenkante gerade (max 0,26 %), Koerper flach (Streuung 0,5), Koerperfarbe Abstand 1,1 zu #2A3170, Rahmenfarbe Abstand 4 bis 11; Band 27 % der Hoehe statt 14 bis 22 % | bestanden bis auf Band (zu hoch). 9-Slice-Test (Ecken 34 px, Band 84 px): Fenster in 520x300, 300x420, 700x200, 420x160 ohne Verzerrung der Ecken, Band bleibt gleich hoch. |
| Pop-ups (6) | Feldzahl 6, Seitenverhaeltnis 1,02, Ring 23/23/26 px, Kanten gerade, Koerper flach, Abstand 3,1 zu #FFF3D6, Rahmenfarbe Abstand 5; Band 31 % statt 18 bis 27 % | bestanden bis auf Band und Ringdicke |
| Flaechen (12) | Feldzahl 12, Seitenverhaeltnisse 1,30 / 1,00 / 2,87 / 0,55, Brunnen Helligkeit 0,14, Karten 0,95, Gold-Rahmen Abstand 13 bis 37 | bestanden |

Folgerung: Gemini trifft Farben und Flaechenform gut, Rahmen und Band sind zu dick. Im Spiel schneide ich die Teile selbst (Ecken 34 px, Band 84 px, Rest gestreckt) und passe Fensterhoehe und Titelhoehe im Code an.

## Pruefer-Rollen (je 5 Beschwerden, Beleg Bild oder Messwert)

**KIND**: Rahmen ist so dick, dass der Inhalt klein wird; Titelband ist riesig, ich sehe mehr Farbe als Spiel; Cremefarbenes Fenster sieht aus wie ein Zettel, nicht wie Spiel; Kein Schliessen-Knopf, ich weiss nicht wie raus; Farben sind gut, ich wuerde es anfassen wollen. Wuerde ich morgen wiederkommen? Ja, wenn der Rahmen duenner ist.

**NEULING**: Welches Fenster ist wichtig? Alle sehen gleich aus bis auf die Farbe; Gold-Rahmen heisst gewaehlt, das steht nirgends; Cremefarben und Indigo wirken wie zwei Spiele; Leeres Band, ich weiss nicht wo der Titel steht; Brunnen sehen nach Loch aus, nicht nach Slot. Wuerde ich morgen wiederkommen? Ja.

**PROFI**: Auflösung 1344 px reicht nicht fuer 4K-Fenster; Rahmenprofil nicht an Raster gebunden; Innenlinie dicker als Aussenlinie; Gold-Rahmen schmale Flaechen zu duenn; Slices pixelgenau nur mit Handschnitt. Wuerde ich morgen wiederkommen? Nein, bis Aufloesung geklaert.

**NOERGLER**: Seitenverhaeltnis Fenster 1,25 statt 1,33; Band 27 statt 17,6 Prozent; Pop-up Band 31 statt 22 Prozent; Ring 22 statt 15 px Soll; Innenkante nicht exakt gerade (0,26 Prozent). Wuerde ich morgen wiederkommen? Nein, bis Masse im Code stimmen.

**KUENSTLER**: Glanzfleck links oben im Ring wirkt wie Fleck, nicht wie Licht; Verlauf im Band zu schwach gegenueber Knopf; Innenlinie zu hart; Cremefarbe sitzt kalt neben Gold; Ecken innen rund, aussen anders gerundet. Wuerde ich morgen wiederkommen? Ja.

**UI-GESTALTER**: Band zu hoch fuer Handy 477 px Hoehe; Kein Platz fuer X-Knopf im Band ohne Ueberlappung; Koerper-Innenabstand nicht definiert; Fensterfarben ohne Bedeutung; 9-Slice-Raender noch nicht an echtem Shop getestet. Wuerde ich morgen wiederkommen? Nein, bis 477-px-Test besteht.

**SPIELDESIGNER**: Gold fuer gewaehlt und fuer Belohnung doppelt belegt; Rot als Fensterfarbe sagt Gefahr, Shop will aber Rot nicht; Keine Fensterfarbe fuer Seltenheit; Pop-up Zweck unklar (Info oder Belohnung); Karten und Brunnen ohne Zustandsfarbe. Wuerde ich morgen wiederkommen? Ja.

**LEISTUNGSMESSER**: Grosse Bilder pro Fenster kosten Speicher: 6 Farben x 1 Bild; 9-Slice spart Speicher, gut; Ein Bild pro Farbe waere sauberer als sechs Farben in einem Blatt; Alpha-Kanal der Ecken noch nicht gemessen; Upscaling bringt Weichzeichnung (Bildrate egal, Optik nicht). Wuerde ich morgen wiederkommen? Ja.

**HACKER**: Kein neuer Remote, kein Rate-Limit noetig; Bilder aus Gemini nicht signiert, Lizenz offen (M-1026); Hochladen nur nach Freigabe; Keine Client-Entscheidung in Rahmenbildern; Dateinamen aus Gemini ohne Pfadzeichen, ok. Wuerde ich morgen wiederkommen? Ja.

**ELTERNTEIL**: Kein Schliessen-Knopf auf Pop-ups, Kind bleibt haengen; Gold wirkt nach Kaufdruck, Rahmen nicht fuer Kauf nutzen; Text noch nicht sichtbar, Altersangemessenheit offen; Farben ruhig, kein Flackern, gut; Pop-up ohne klaren Zurueck-Weg. Wuerde ich morgen wiederkommen? Nein, bis X-Knopf da ist.

**TIKTOK-ZUSCHAUER**: Sieht nach Standardvorlage aus; Kein Wiedererkennungsmerkmal; Farben stark, Spielzeug-Look stimmt; Teilen: nein, noch nicht eigenstaendig; Mit Symbolen und Schrift wird es besser (Paket G). Wuerde ich morgen wiederkommen? Nein, noch nicht teilenswert.

Neue Maengel: M-1087 bis M-1098 in `docs/qualitaet/maengelliste.md` (12 Stueck).
