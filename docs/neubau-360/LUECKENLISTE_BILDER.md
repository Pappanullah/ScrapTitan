# Lueckenliste der Referenzbilder (24.12.2026)

Quelle: Unteragent (nur Dateinamen und Ordner gelesen, **keine Bilder angesehen**); 14 von 14 Stichproben-Pfaden und 4 Zahlen vom Hauptagenten nachgeprueft. "vorhanden" heisst: Datei existiert, nicht: Inhalt ist gut (Stufe D). Kuerzel M = `docs\ui-neubau\04_ergebnisse\roh\musterspiel\` (313 Dateien). Zonen laut WorldConfig: 10 (Harbor, GearDesert, AcidSwamp, IceFactory, LavaForge, SkyArchipelago, AbyssWreck, NeonRuins, ReactorCore, SecretIsles).

Hinweis: `docs\neubau-360\LUECKENMATRIX.md` fuehrt 28 Auftraege als "offen", zu fast allen liegt schon eine Datei im Musterspiel-Ordner. Matrix veraltet oder Platzhalter: **unbekannt**, Ort zum Nachsehen: LUECKENMATRIX.md gegen den Ordner.

## Status A bis O
| Pkt | Bedarf | Status | Beleg |
|---|---|---|---|
| A | Himmel je Zone | teilweise: nur Stimmungsbilder | M REF_ART_035, 045, 313_Himmel_je_Insel |
| B | Boden/Wand je Zone | teilweise: ein Blatt fuer alle | M REF_ART_068_Bodenmaterialien; assets\asphalt\pbr_* (6 Ordner) |
| C | Zonen-Draufsicht | teilweise: nur Weltkarte | M REF_ART_007_Weltkarte_Luft |
| D | Titan Pose und Groesse | teilweise: Groessenbild 1, Posen nur Idle | M REF_BOSS_102, 103 |
| E | 12 Boss-Arenen | vorhanden | M REF_BOSS_113 bis 146 |
| F | Begleiter in Spielgroesse | teilweise: Blaetter, keine Szene neben Spieler | M REF_CHAR_161, 176 |
| G | Effekte, Auftakt-Warnungen | vorhanden (45 Bilder) | M REF_VFX_279, 297, 304 |
| H | UI-Fenster | vorhanden (ca. 80) | M REF_UI_231, 238; docs\ui-referenzen\INDEX.md |
| I | Icons | vorhanden (255), Luecke: ReactorCore und SecretIsles | assets\asphalt\ui\UI_Icon_16_ZoneHimmel_128.png |
| J | Schaden- und Beutezahlen | fehlt als Referenzblatt | nur UI_Leiste_SchadenszahlHintergrund_01_256x128.png |
| K | Thumbnail, Spielicon | Icon da, Thumbnail nur Vorlagen | docs\referenzen\ICON_spiel_512.png; docs\marketing\thumbnail_vorlagen\ |
| L | Gamepass- und Produktbilder | fehlt (Monetization.luau: 18 Eintraege mit id = 0) | nur UI_Karte_GamepassKarte_01_512x160.png |
| M | Ladebildschirm | vorhanden | assets\asphalt\ui\UI_Hintergrund_Ladebildschirm1_01_1024x576.png |
| N | Begleiter-Skins | teilweise | M REF_CHAR_173, REF_UI_172 |
| O | Schiffe, Hafen, Geheiminseln | Schiffe/Hafen da, Geheiminseln teilweise | M REF_ART_051, 052, 031, 065 |

## Die 12 wichtigsten Luecken mit fertigem Prompt
Stil-Block (jedem Prompt voranstellen): "Heller, bunter, spielzeughafter Stil, weiche abgerundete Formen, dicke Umrisse, satte Farben, saubere Beleuchtung, Top-10-Roblox-Niveau, fuer ein zehnjaehriges Kind. KEINE Texte, Buchstaben oder Zahlen im Bild. Keine fremden Figuren, Marken oder Logos. Eigene Figur: kleine Schrott-Retter-Figur mit orangem Helm und Rucksack."
DN = `docs\neubau-360`.

| Rang | Luecke | wozu | Prompt (nach Stil-Block) | Groesse | Dateiname | Zielordner |
|---|---|---|---|---|---|---|
| 1 | Fertiges Thumbnail (K) | Spieleseite | Die kleine Figur springt mit Schneidwerkzeug auf einen riesigen bunten Rost-Titan zu, Funken und Schrottteile fliegen. Hintergrund sonniger Schrotthafen, Figur gross links, Titan rechts, Platz oben leer. | 1920x1080 | thumb_haupt_aktion_1920x1080.png | docs\marketing\thumbnail_final |
| 2 | Gamepass-Symbole (L) | Kaufanreiz | Acht quadratische Symbole als Raster: Muenzbeutel mit Plus, Rucksack, Turbo-Stiefel, Magnet, Goldkrone, Doppelschere, Stern, Schluessel. Jedes auf runder Farbplakette, einfarbiger Hintergrund. | 2048x1024 (8 mal 512) | gamepass_symbole_blatt.png | docs\marketing\gamepass_symbole |
| 3 | Schrotthafen-Himmel (A) | erste 60 Sekunden | Panorama-Himmel eines sonnigen Hafentags: blauer Verlauf, dicke weiche Spielzeug-Wolken, tiefe Sonne, am Horizont ein Hauch Meer. Nahtlos links-rechts, keine Gebaeude. | 4096x2048 | himmel_hafen_tag_4096x2048.png | DN\himmel |
| 4 | Hafen-Boden und Wand (B) | Boden unter den Fuessen | Sechs nahtlose Kacheln als Raster: Holzplanken, Metallplatte mit Nieten, Beton mit Warnstreifen, Sand, Pfuetze mit Rostrand, Kopfsteinpflaster. Draufsicht, ohne Perspektive, ohne Schatten. | 2048x1024 (6 mal 512) | material_hafen_kacheln.png | DN\material |
| 5 | Titan gegen Spieler (D) | Wow, Groessenverhaeltnis | Seitenansicht: der Rost-Titan ragt gewaltig auf, davor winzig die Figur mit Werkzeug. Daneben Silhouetten in drei Posen: stehen, Schlag, Zusammenbruch. Hellgrauer Studiohintergrund. | 2048x1024 | titan_groesse_posen_blatt.png | DN\titan |
| 6 | Schaden- und Beutezahlen (J) | Rueckmeldung bei jedem Schnitt | Raster gemalter Kampfzahlen-Blasen: kleine weisse, grosse gelbe, kritische rote mit Zackenrand, Gold-Muenzen-Plus, Schrott-Plus, Heilung gruen. Nur Formen und Farben, statt Ziffern Platzhalter-Striche. | 2048x1024 | zahlen_blasen_blatt.png | DN\ui |
| 7 | Begleiter in Spielgroesse (F) | Sammelreiz | Die Figur in der Mitte, die acht Begleiter (Zahni, Packo, Flitz, Schnippi, Herzi, Jaeger, Schildi, Goldi) in Spielgroesse im Halbkreis, Hoehe etwa Kniehoehe der Figur. Sonniger Hafenboden. | 2048x1152 | begleiter_spielgroesse_szene.png | DN\begleiter |
| 8 | Hafen-Draufsicht (C) | Orientierung | Schraeg von oben: der Schrotthafen als bunte Spielzeuginsel mit Steg, Kran, Werkstatt, Verkaufsstand, Schiffsanleger, Bruecke zur Sumpfinsel, Pfeile als Wege. Klare getrennte Bereiche. | 2048x2048 | hafen_draufsicht.png | DN\karten |
| 9 | Zone-Symbole Reaktor und Geheiminseln (I) | Weltkarte | Zwei runde Symbole im Stil der anderen Zonen: leuchtender Reaktorkern mit Stahlring, und eine winzige Insel mit Palme und Schatztruhe. Zentriert, ohne Hintergrund. | 1024x512 (2 mal 512) | zone_symbole_reaktor_geheim.png | DN\ui |
| 10 | Geheiminseln Hauptbild (O) | Entdeckerreiz | Mehrere kleine Schwebeinseln versteckt hinter bunten Wolken, Glitzerpfad dorthin, eine Truhe leuchtet. Ruhige, geheimnisvolle, aber helle Stimmung. | 2048x1152 | geheiminseln_haupt.png | DN\welt |
| 11 | Begleiter-Skins (N) | Sammeln, Monetarisierung | Vier Begleiter je in vier Farbvarianten: Standard, Gold, Neon-Gruen, Eis-Blau. Gleiche Form, nur Farbe und Glanz anders, einfarbiger Hintergrund. | 2048x1024 | begleiter_skins_blatt.png | DN\begleiter |
| 12 | Produktbilder Geld-Pakete (L) | Spieleseite, Shop | Fuenf Haufen Muenzen und Schrottteile in steigender Groesse: Hand voll, Beutel, Kiste, Karren, Berg. Gleicher Blickwinkel, runde Plakette dahinter. | 2048x512 (5 mal) | produkt_geld_pakete.png | docs\marketing\produktbilder |

Reihenfolge nach Spielwirkung in den ersten 60 Sekunden: 3, 4, 5, 6, 7 (Welle A); fuer die Spieleseite: 1, 2, 12 (Welle B, erst nach dem Handy-Test).
Vor dem Erzeugen klaeren, ob REF_ART_313 und REF_ART_068 schon reichen (Inhalt nicht angesehen).
