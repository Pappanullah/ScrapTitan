# ABSTAND_V5 (Phase A, 25.12.2026): 20 Referenzen einzeln, plus eigener Stand

Jede der 20 Referenzzeilen (R01 bis R20) gehoert zu einem einzeln angesehenen Bild aus `docs/ui-referenzen` (16 Pakete). Dazu 3 Zeilen eigener Stand (E01 heute im Spiel, E02/E03 Entwurf v4b). Die Referenzbilder sind Verkaufsbilder von builtbybit.com, **nur Ansicht** (nichts gekauft, nichts kopiert); sie dienen als Prinzipien-Inspiration, nicht als Material.

## Methode und Grenzen (ehrlich)

- **Gemessen (Beweis C, Skript `messskripte/abstand_v5.py`, Ergebnis `abstand_v5.json`):** Dunkelanteil (Helligkeit unter 60 von 255), Anteil satter Flaeche (Saettigung ueber 0,5 und Helligkeit ueber 0,4), mittlere Saettigung, Helligkeitsspreizung (95. minus 5. Perzentil), Kantendichte (Anteil Pixel mit Sobel-Staerke ueber 60), Farbfamilien (Anteil ueber 3 Prozent der Bildflaeche).
- **Am Bild geschaetzt (Beweis B, Toleranz etwa plus/minus 30 Prozent):** Elemente (am Bild abgezaehlt), Silhouetten (verschiedene Umrissformen), Konturstaerke relativ (Konturdicke durch Elementhoehe), Schrifthoehe relativ (Schrifthoehe durch Elementhoehe), Texturen, Symbolart, gezeichnet statt berechnet.
- **Grenze:** Die gemessenen Werte gelten fuers **ganze Bild** (schwarze Balken abgeschnitten), also mit Szenen-Hintergrund (Himmel, Boden). Das verfaelscht Saettigung und Dunkelanteil (R19: Saettigung 0,877 ist tiefblauer Himmel, R20: Dunkel 0,778 ist eine dunkle Folie). Die Ausschnitt-Messung der UI-Flaechen steht in `ABSTAND_V3.md` und `abstand_v3.json`. Ein Vergleich Ganzbild gegen Ganzbild ist nur bei Kantendichte und Spreizung aussagekraeftig.

## Messtabelle

| Nr | Szene | Elemente | Silhouetten | Kontur rel. | Schrift rel. | Dunkel | Satt | Saettigung | Spreizung | Kantendichte | Farbfamilien (ab 3 %) | Texturen | Symbolart | gezeichnet statt berechnet |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| R01 | Studs UI Pack 2: Shop-Fenster + HUD | 40 | 8 | 0,05 | 0,50 | 0.122 | 0.473 | 0.515 | 0.903 | 0.342 | gruen, orange, rot, rosa, lila | Noppen, Diagonalglanz, Regenbogenverlauf | 3D-Plastik/Lego-Symbole mit Glanz | Symbole und Verlaeufe gemalt/gerendert |
| R02 | Studs UI Pack 2: Index mit Seltenheitsliste | 30 | 5 | 0,04 | 0,45 | 0.142 | 0.379 | 0.463 | 0.905 | 0.364 | gruen, orange, blau, rot, gelb | Strahlen hinter Slot, Diagonalglanz | 3D-Kiste mit Fragezeichen | Strahlen und Glanz gemalt |
| R03 | Steal an Egg: 4 Fenster (Premium Shop, Markt, Trail, Fusion) | 45 | 6 | 0,03 | 0,35 | 0.201 | 0.214 | 0.362 | 0.811 | 0.319 | gruen | dunkle Glasflaeche, Verlauf | Flach-Verlauf, kleine Pet-Bilder | Titelbaender gemalt, Rest berechnet |
| R04 | Anime UI Pack: HUD mit 8 Menuekacheln, Faehigkeitsleiste | 32 | 10 | 0,03 | 0,40 | 0.297 | 0.223 | 0.434 | 0.79 | 0.191 | rot, rosa, orange | Halbton-Raster, Diagonalstreifen | Comic-Vektor mit Glanzpunkt | Kachelrahmen, Schweife, Schrift gezeichnet |
| R05 | Anime UI Pack: Shop mit Zackenband und Eck-Beschlaegen | 28 | 9 | 0,03 | 0,40 | 0.449 | 0.182 | 0.476 | 0.812 | 0.191 | orange, blau, rot | Halbton, Gitter unten | Symbole in farbigen Quadraten | Zackenband und Beschlaege gezeichnet |
| R06 | Simulator UI Frame Set: HUD mit Leisten, Kacheln, Boost-Plaketten | 22 | 6 | 0,05 | 0,35 | 0.063 | 0.358 | 0.444 | 0.749 | 0.181 | blau, cyan | Noppen leicht | Vektor-Cartoon, Verlauf | Plaketten gemalt |
| R07 | Simulator UI Frame Set: Store mit Limited-Karte | 18 | 5 | 0,05 | 0,45 | 0.109 | 0.346 | 0.464 | 0.795 | 0.176 | blau, lila, gelb, cyan | Noppen, Diagonalmuster | Vektor-Cartoon | Titelband gemalt |
| R08 | Pet Simulator Pack: Pets-Fenster mit Seitenpanel | 46 | 7 | 0,04 | 0,30 | 0.429 | 0.285 | 0.469 | 0.757 | 0.298 | gelb, lila, blau, gruen, rosa | Noppen, Glanzstreifen | Voxel-Pets 3D | Karten gerendert |
| R09 | Pet Simulator Pack: Craft-Fenster + Menuekacheln rechts | 40 | 6 | 0,04 | 0,30 | 0.268 | 0.247 | 0.406 | 0.769 | 0.217 | gelb, gruen, orange | Noppen | Voxel-Pets, flache Menue-Symbole | Kacheln gemalt |
| R10 | Anime RNG/TD Ultra UI: Upgrades + Quests dunkel-neon | 35 | 9 | 0,02 | 0,30 | 0.463 | 0.183 | 0.451 | 0.698 | 0.282 | blau | dunkles Glas, gezeichnete Zackenfahnen | Flach-Verlauf, Gold-Kontur | Zackenfahnen von Hand gezeichnet |
| R11 | Studs Simulator Kit: Beute-Enthuellung mit Strahlen | 9 | 4 | 0,02 | 0,50 | 0.097 | 0.1 | 0.381 | 0.628 | 0.097 | gruen | Noppen, Sonnenstrahlen | 3D-Gummi (Pfote, Herz) mit Glanz | Strahlen und Glanz gemalt |
| R12 | Retention Suite: 3 Themes Daily Rewards | 66 | 5 | 0,03 | 0,35 | 0.403 | 0.581 | 0.661 | 0.728 | 0.208 | blau | Diagonalstreifen | Muenzen, Edelstein, Truhe (3D/flach) | Kalender-Symbol und Truhe gemalt |
| R13 | Bright Simulator Kit: Shop mit Wertestaffel | 38 | 7 | 0,04 | 0,42 | 0.268 | 0.451 | 0.523 | 0.75 | 0.351 | gruen, lila, blau, orange, gelb, cyan | Noppen, Diagonalstreifen, Regenbogen | 3D-Edelsteine, Kisten, Glanz | Karten gerendert, Glanz gemalt |
| R14 | Essential UI Pack: Menuekacheln links | 8 | 3 | 0,04 | 0,20 | 0.042 | 0.275 | 0.452 | 0.519 | 0.085 | cyan | Regenbogenrand bei aktiver Kachel | 3D-Symbole auf Kachel | Symbole gerendert |
| R15 | Roblox Loading Screen: Fortschritt mit Raute-Enden | 7 | 3 | 0,00 | 0,12 | 0.635 | 0.072 | 0.374 | 0.413 | 0.063 | blau | gemalter Fantasie-Hintergrund | Logo als Zeichen | Hintergrund gemalt |
| R16 | Guesster Icon Pack: 1250+ Sticker-Symbole | 30 | 30 | 0,04 | - | 0.377 | 0.421 | 0.575 | 0.784 | 0.202 | rosa, rot, blau | Glanzflecken, Schraffur | Sticker: dunkle Aussenkontur + heller Rand, Glanzpunkte | alles Handzeichnung |
| R17 | Ultra UI Pack: Daily Rewards mit Tag-7-Regenbogenkarte | 14 | 5 | 0,04 | 0,20 | 0.133 | 0.443 | 0.491 | 0.803 | 0.212 | blau, orange, lila, cyan | Rautenmuster, Regenbogen | 3D-Kisten | Raster gemalt |
| R18 | Simulator GUI Pack: 6 Fenster, zerrissene Ränder, schraeg | 45 | 8 | 0,06 | 0,25 | 0.326 | 0.245 | 0.44 | 0.647 | 0.225 | lila, blau, gruen | Noppen, raue Kantenmaske, Schlagschatten | 3D-Geldbuendel | Kantenmaske von Hand |
| R19 | Stud GUI Packs: HUD-Kacheln, Reiter, Plakette mit Strahlen | 10 | 5 | 0,04 | 0,28 | 0.374 | 0.889 | 0.877 | 0.56 | 0.09 | blau | Diagonalstreifen, Strahlen | 3D-Gummi | Plakette gemalt |
| R20 | Timer Overlays: 12 Sanduhr-Kacheln mit Pfeilen | 23 | 2 | 0,04 | 0,20 | 0.778 | 0.024 | 0.43 | 0.95 | 0.189 | - | keine | weisses flaches Piktogramm | flach, Piktogramm |
| E01 | EIGEN heute: HUD Geld, Aufgabe, 3 Kacheln, 2 Knoepfe (PC) | 11 | 3 | 0,04 | 0,35 | 0.105 | 0.531 | 0.55 | 0.768 | 0.185 | gruen, cyan, orange, blau, gelb | Verlaufsflaeche, Nieten (Punkte) | Gemini-Bild + Frame-Zeichnung | berechnet: Rundrechteck + UIStroke |
| E02 | EIGEN v4b: HUD Hafen Handy (Entwurf) | 17 | 5 | 0,05 | 0,50 | 0.207 | 0.42 | 0.575 | 0.803 | 0.325 | cyan, gruen, gelb, orange, blau | Messing-/Stahl-Texturen aus Skript | eigene Python-Symbole, gleiche Konturstaerke | berechnet (Python-Formeln) |
| E03 | EIGEN v4b: HUD Kampf Handy (Entwurf) | 20 | 5 | 0,05 | 0,50 | 0.144 | 0.554 | 0.616 | 0.758 | 0.241 | orange, gelb, blau, cyan, rot | Messing-/Stahl-Texturen aus Skript | eigene Python-Symbole | berechnet (Python-Formeln) |

## Kennzahlen der 20 Referenzen (Median, Spanne) gegen eigenen Stand

| Groesse | Referenzen Median | Spanne | E01 heute | E02 v4b Hafen | E03 v4b Kampf |
|---|---|---|---|---|---|
| Dunkelanteil | 0,282 | 0,042 bis 0,778 | 0,105 | 0,207 | 0,144 |
| Anteil satt | 0,28 | 0,024 bis 0,889 | 0,531 | 0,42 | 0,554 |
| Saettigung mittel | 0,458 | 0,362 bis 0,877 | 0,55 | 0,575 | 0,616 |
| Spreizung | 0,763 | 0,413 bis 0,95 | 0,768 | 0,803 | 0,758 |
| Kantendichte | 0,205 | 0,063 bis 0,364 | 0,185 | 0,325 | 0,241 |
| Elemente (Bild) | 30 | 7 bis 66 (je Fenstergruppe) | 11 | 17 | 20 |
| Silhouetten (Bild) | 6 | 2 bis 30 | 3 | 5 | 5 |

## Befund (was die Zahlen sagen und was nicht)

1. **Die Ganzbild-Kennzahlen trennen unseren Entwurf nicht von den Referenzen.** E02 liegt bei Spreizung, Saettigung und Kantendichte innerhalb oder oberhalb der Referenzspanne. Wer den Entwurf v4b ueber Dunkelanteil, Saettigung oder Kantendichte "verbessern" will, jagt eine Zahl, die schon stimmt. Das erklaert, warum Runde 2 nach Messung "naeher dran" war und trotzdem als AI-Slop abgelehnt wurde.
2. **Wo der Unterschied tatsaechlich liegt (Beweis B, am Bild):**
   - **Silhouetten:** Referenzen im Median 6, die starken (R04 Anime, R05, R10, R18) 8 bis 10, nie zwei Tafeln gleich. Eigener Stand 3 bis 5. R18 kippt Fenster um etwa -8 bis +8 Grad und hat zerrissene Raender, R04/R05 haben Zackenschweife, abgeschraegte Ecken, Eck-Beschlaege.
   - **Elementzahl:** Referenzen 22 bis 66 je Fenstergruppe, eigener Stand 11 bis 20 im HUD. Heutiges Spiel-HUD (E01) hat weniger als die Haelfte.
   - **Handschrift:** R16 (Icon-Pack) hat 30 verschiedene Umrisse, jedes Symbol mit eigener Kontur, Glanzflecken und Lichtkante; R18 hat eine von Hand gemachte Kantenmaske. Unsere Symbole kommen aus einer Formelbibliothek (`icon_lib.py`): gleiche Konturdicke, gleiche Glanzboegen. Das sieht man, aber es laesst sich mit diesen Kennzahlen nicht messen.
   - **Symbolart:** Fast alle Referenzen nutzen **3D-gerenderte oder von Illustratoren gemalte Symbole** (Lego-Plastik, Gummi, Sticker). Eigene sind berechnete Vektor-Formen.
3. **Folgerung fuer Phase B:** Ein weiterer Parameter-Durchlauf bringt nichts. Der Hebel sind (a) **echte, von Menschen gezeichnete Vorlagen** (freie Icon- und UI-Pakete), (b) **gerenderte 3D-Symbole** aus freien Modellen und den eigenen Spielmodellen (Blender), (c) **Silhouetten-Vielfalt** (mindestens 40 Formen) und (d) **Dichte** (20 bis 30 Elemente im HUD bei klarer Hauptaktion). Messbar machen wir das ueber die Spalten Silhouetten, Elemente und die Jury, nicht ueber Saettigung.

## Pro Referenz kurz: was uebertragbar ist (Prinzip, kein Abpausen)

- **R01/R02 Studs Pack 2:** Fensterband in Funktionsfarbe, Symbol ueberlappt das Band, Seltenheit als Pille mit Muster, Strahlen hinter dem Slot.
- **R03 Steal an Egg:** Bestaetigungs- und Marktfenster, Zeitleiste als Etikett am Angebot.
- **R04/R05 Anime Pack:** Kacheln mit abgeschraegter Ecke, Zackenschweif am Titel, Eck-Beschlaege, Halbton-Raster als Flaechenmuster, Kursivschrift fuer Aktion.
- **R06/R07 Simulator Frame Set:** 3 Leisten oben mit Symbol links, Boost-Plaketten rechts, Limited-Karte mit grossem Preisknopf und Geschenk-Knopf daneben.
- **R08/R09 Pet Simulator:** dichte Raster mit Plakette je Slot, Seitenpanel mit Werten, Aktionsleiste aus drei Pillen.
- **R10 Ultra Neon:** Karten mit Goldrand und Zahl-Pfeil `50 > 100`, Quest-Reiter mit Zaehler, Fortschrittsleiste je Zeile.
- **R11 Enthuellung:** drei Karten, die mittlere gruen (Seltenheit), Strahlenkranz, `1 in 4`-Zeile, ein einziger Weiter-Knopf.
- **R12/R17 Daily:** Tagesraster 3x2 plus grosse Tag-7-Karte, vier Zustaende am Knopf, Streak-Zeile.
- **R13 Bright Shop:** Wertestaffel der Karten (Farbe steigt mit Wert), "POPULAR"/"BEST"-Aufkleber, Starter-Paket links gross.
- **R14/R19 Menuekacheln:** Taste in Klammer, aktiver Reiter groesser, Regenbogenrand fuer Neues.
- **R15 Ladebild:** schmale Leiste mit Raute-Enden, Skip unten rechts.
- **R16 Icon-Pack:** Sticker-Look (dunkle Aussenkontur plus heller Innenrand), Glanzpunkte, jedes Symbol mit eigenem Umriss.
- **R18 Kantenmaske:** zerrissene Raender und Schraeglage geben Handschrift.
- **R20 Timer:** Zeitstufen als Piktogramm-Reihe mit Pfeilen.

## Ergebnis fuer LEITMOTIV_V5 (Phase B)

Referenzen mit der meisten Handschrift und Silhouettenvielfalt: **R16 (Sticker), R18 (zerrissen/schraeg), R04/R05 (Zacken/Halbton), R10 (Neon-Fahnen)**. Das spricht fuer die Leitmotiv-Kandidaten (b) Spielzeug-Aufkleber, (d) Papier-Cutout und (f) Comic-Heft zusaetzlich zu (a) Schrottplatz-Werkbank. Die Jury entscheidet in Phase B per Mustersatz.
