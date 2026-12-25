# ASSETS (Stand 25.12.2026)

Upload-Status fuer alle: **nicht hochgeladen** (Bild-IDs bleiben Platzhalter bis "Upload jetzt <Dateiname>"). Lizenz Gemini-Ausgaben: **unbekannt, Nutzungsbedingungen noch nicht geprueft** (Ort: Google Gemini-Apps-Bedingungen). Vor dem Einbau pruefen und in LIZENZEN.md eintragen.

| Datei | Groesse px | Herkunft | Paket | Status |
|---|---|---|---|---|
| eingang/studs_material_proben_a.png | 1024x1024 | Gemini | 01 | Rohbild, angenommen mit Nachbesserung |
| material/studs_material_feld_01 bis 09.png | je 305x305 (RGBA) | abgeleitet (freigestellt) | 01 | Zwischenstand |
| material/studs_material_feld_01 bis 09_v.png | je 317x317 (RGBA) | abgeleitet (Saum entfernt, Kontur 4 px Tinte) | 01 | fertig, nicht hochgeladen |
| eingang/studs_material_nieten_a.png | 1152x864 | Gemini | 01 | Rohbild, angenommen |
| material/studs_nieten_teil_01 bis 08_v.png | ca. 224x224 plus Kontur (RGBA) | abgeleitet | 01 | fertig, nicht hochgeladen (01 Stahlniete, 02 Messingniete, 03 Mutter, 04 Kupferschraube, 05 Kreuzschraube, 06 Scheibe, 07 Zahnrad, 08 Kupferstern) |
| eingang/studs_palette_chips_a.png | 2304x1728 | Gemini | 01 | Rohbild, angenommen |
| material/studs_palette_chip_01 bis 12_v.png | ca. 480x480 (RGBA) | abgeleitet | 01 | fertig, nicht hochgeladen (Reihenfolge wie in PAKET_01) |

Feld-Zuordnung: 01 Stahl, 02 Kupfer, 03 Messing, 04 Rautenblech dunkel, 05 Lochblech, 06 Zahnradband, 07 Rost, 08 Nietnaht, 09 Stahl gebuerstet.
Fehlende Toene: noch nicht geprueft (kommt mit Welle 1).

## Paket 02 (25.12.2026)
| Datei | Groesse px | Herkunft | Status |
|---|---|---|---|
| eingang/studs_rahmen_baender_a.png | 864x1152 | Gemini | Rohbild, angenommen |
| material/studs_band_01 bis 08_v.png | je ca. 796x131 (RGBA, Kerbe links transparent) | abgeleitet | fertig, nicht hochgeladen (01 Kupfer, 02 Cyan, 03 Stahlblau, 04 Messing, 05 Rot, 06 Violett, 07 Gruen, 08 Stahl) |
| eingang/studs_rahmen_fenster_a.png | 1152x864 | Gemini | Rohbild, angenommen mit Nachbesserung |
| material/studs_fenster_01 bis 04_v.png | 524x380, 256x255, 231x378, 255x207 | abgeleitet | fertig, nicht hochgeladen (01 Hauptfenster mit Band, 02 Pop-up mit Band, 03 Seitenpanel, 04 Kartenrahmen) |
| eingang/studs_rahmen_x_knopf_a.png | 1728x576 | Gemini | Rohbild, angenommen |
| material/studs_xknopf_01 bis 03_v.png | je ca. 433x430 | abgeleitet | fertig, nicht hochgeladen (01 normal, 02 gedrueckt, 03 gesperrt) |

9-Slice (SliceCenter in Pixeln der _v-Datei, Kontur-Rand 6 px eingerechnet; Rahmendicke gemessen 26 px absolut, unabhaengig von der Fenstergroesse):
- studs_fenster_01_v (524x380, Band oben 45 px): Rect(32, 51, 492, 348)
- studs_fenster_02_v (256x255, Band oben 45 px): Rect(32, 51, 224, 228)
- studs_fenster_03_v (231x378): Rect(32, 28, 199, 350)
- studs_fenster_04_v (255x207): Rect(32, 29, 223, 179)
Noch nicht im Spiel getestet (Beweis D, Pruefung kommt in Welle 1).

## Paket 03 (25.12.2026)
| Datei | Groesse px | Herkunft | Status |
|---|---|---|---|
| eingang/studs_knopf_grid_a.png | 1344x756 | Gemini | Rohbild, angenommen mit Nachbesserung |
| material/studs_knopf_01 bis 20_v.png | je ca. 250x147 (RGBA) | abgeleitet | fertig, nicht hochgeladen. Reihenfolge Zeile fuer Zeile: Zeilen Gruen, Violett, Gold, Rot, Stahl; Spalten normal, gedrueckt, gesperrt, erledigt (also 01 = Gruen normal, 02 = Gruen gedrueckt, 05 = Violett normal usw.) |
| eingang/studs_plakette_grid_a.png | 1152x864 | Gemini | Rohbild, angenommen |
| material/studs_plakette_01 bis 12_v.png | ca. 250x145, 250x135, 250x250 (RGBA) | abgeleitet | fertig, nicht hochgeladen (01-04 Zahlen-Pillen Gold/Gruen/Cyan/Violett, 05-08 Fahnen Kupfer/Messing/Rot/Stahl mit Loch transparent, 09-12 Zahnrad-Medaillons Kupfer/Messing/Stahl/Violett) |
