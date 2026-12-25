# IDEEN V3 (UI-Gipfel, Welle 2, Abschnitt "Think outside the box")

Stand 25.12.2026. 28 Ideen bewertet, die besten 10 spezifiziert. Bewertung ist Schaetzung (Stufe E); Wirkung/Aufwand/Risiko 1 (niedrig) bis 5 (hoch). Keine fremden Spiele kopiert; alles aus den Prinzipien (PRINZIPIEN.md) und dem Titan-Thema abgeleitet. Entscheidung: JA (spezifiziert), SPAETER, NEIN. Alles ist Entwurf; ins Spiel erst nach "schoen".

## 1. Bewertungstabelle

| Nr | Idee | Wirkung | Aufwand | Risiko | Entscheidung |
|---|---|---|---|---|---|
| 1 | Titan-Maskottchen in der Geld-Pille (Auge schaut, blinzelt, freut sich bei Gewinn) | 5 | 3 | 2 | JA (I-1) |
| 2 | Karten-Album mit Silhouetten unbekannter Stufen und Fortschrittsring je Seite | 5 | 3 | 1 | JA (I-2) |
| 3 | Seltenheitsrituale: je Stufe eigene Oeffnungsanimation, wachsend | 5 | 4 | 2 | JA (I-3) |
| 4 | Naechstes-Ziel-Streifen (immer ein Ziel im HUD, mit Fortschritt) | 5 | 2 | 1 | JA (I-4) |
| 5 | Muenzen fliegen als Bogen in die Pille, Pille klopft | 4 | 2 | 1 | JA (I-5) |
| 6 | Zonen-Farbwelt: Fenster tragen 8 bis 12 Prozent Zonenfarbe | 4 | 2 | 2 | JA (I-6) |
| 7 | Handschuh-Hinweis: Handzeichen zeigt beim ersten Mal auf den naechsten Knopf | 4 | 2 | 1 | JA (I-7) |
| 8 | Knopf-Beschriftung wechselt Sprache, Symbole bleiben (kein Textzwang) | 4 | 3 | 2 | SPAETER |
| 9 | Hologramm-Streifen auf Mythisch (verschiebbarer Farbverlauf) | 4 | 2 | 2 | JA (I-8) |
| 10 | Secret: Navy-Karte mit Regenbogenrand, Rand dreht sich | 5 | 3 | 2 | JA (I-9) |
| 11 | "Fast geschafft"-Anzeige: Upgrade, das man bald leisten kann, glueht schwach | 4 | 2 | 2 | JA (I-10) |
| 12 | Haptik-Taktgeber: 3 Stufen (leicht/mittel/stark) mit Einstellung | 3 | 2 | 3 | SPAETER (Geraetetest fehlt) |
| 13 | Tag/Nacht-Modus der Fenster | 3 | 3 | 2 | SPAETER |
| 14 | Daumen-Layout-Spiegelung fuer Linkshaender | 3 | 4 | 3 | SPAETER |
| 15 | Rucksack-Leiste als gefuellter Beutel (Fuellstand sichtbar) | 4 | 3 | 1 | SPAETER (Teil der HUD-Runde) |
| 16 | Fenster hat eine kleine Titan-Figur, die zeigt, was man gerade kauft | 4 | 4 | 3 | SPAETER |
| 17 | Spiel-Fotos als Hintergrund hinter dem Fenster (echte Szene, Weichzeichner) | 4 | 3 | 2 | SPAETER (Szenen-Hintergruende Welle 4) |
| 18 | Preis-Vergleich vorher > nachher mit Pfeil-Bild in jeder Upgrade-Karte | 5 | 2 | 1 | SPAETER (ist Pflicht, kein Extra) |
| 19 | Tipp-Cursor, der beim ersten Kauf den Weg zeigt | 3 | 2 | 1 | NEIN (Handzeichen I-7 reicht) |
| 20 | Fenster-Wackeln beim Antippen der Abdunklung (zeigt: "tippe zum Schliessen") | 2 | 1 | 1 | NEIN (verwirrt) |
| 21 | Geld-Zahl pulsiert dauerhaft | 2 | 1 | 2 | NEIN (Dauerbewegung, Ablenkung) |
| 22 | Taeglich wechselnder Fensterrahmen | 2 | 3 | 2 | NEIN (Aufwand/Wirkung schlecht) |
| 23 | Ton-Leiter: je gekaufte Stufe hoeherer Ton | 3 | 2 | 1 | SPAETER (Ton ist Platzhalter) |
| 24 | Spar-Anzeige "Du sparst $X" bei Paketen | 3 | 1 | 4 | NEIN (Kaufdruck, Eltern-Sicht) |
| 25 | Countdown-Timer an Angeboten | 2 | 1 | 5 | NEIN (Kaufdruck, P-65) |
| 26 | Konfetti bei jedem Kauf | 2 | 1 | 3 | NEIN (Entwertet echte Belohnung) |
| 27 | Titan-Skins in Vorschau drehbar (Finger zieht) | 4 | 4 | 3 | SPAETER (Stil-Fenster) |
| 28 | Bildschirm-Rand-Glimmen bei seltenem Fund | 3 | 2 | 2 | SPAETER (nur ab Episch, bei Fund-Paket) |

Zusammenfassung: 10 JA, 12 SPAETER, 6 NEIN.

## 2. Die zehn besten, spezifiziert

Jede Idee: Beschreibung, Aussehen/Ablauf, Baustein/Ort, Wirkung/Aufwand/Risiko, Pruefung, Entscheidung. Alle in Figma (Welle 3) zeigen; Code erst nach "schoen".

### I-1 Titan-Maskottchen in der Geld-Pille (Zustaende)
- Aussehen: kleines gezeichnetes Titan-Auge als Bullauge links der Geld-Zahl (Navy-Kontur, 3 Toene). Zustaende: Ruhe (offen, Blick wandert alle 4 s leicht), Blinzeln (alle 6 bis 8 s, 120 ms), Freude (nach Gewinn: Auge gross, Wimpernbogen, 400 ms), Sorge (nicht leistbar: Brauen schraeg, Warnen), Schlaf (nach 20 s ohne Tippen: halb zu). Keine Glyphe, nur gezeichnete Bilder (Gesetz 8).
- Ort: HUD Geld-Pille (Handy und PC); Variante gross im Fund-Fenster.
- Wirkung 5, Aufwand 3, Risiko 2 (Ablenkung; darum Ruhezustand nur 1 Bewegung alle 4 s, ReducedMotion = still).
- Pruefung: Lesbarkeit Auge bei 24 px, Kontrast, Aufmerksamkeitstest (blickt man hin?).

### I-2 Karten-Album mit Silhouetten und Fortschrittsring
- Aussehen: Sammlung als Seiten (Album); unbekannte Karten als dunkle Silhouette mit Fragezeichen-Zeichnung und Stufenform in der Ecke (Form ist sichtbar, Farbe fehlt); gefundene Karten voll; oben je Seite ein Fortschrittsring (Zaehler "12 von 20", Ring in Seitenfarbe, schliesst sich mit Aufblitzen).
- Ort: Fenster Sammlung (Lila). Sortierung nach Zone, nicht nach Stufe.
- Wirkung 5, Aufwand 3, Risiko 1. Sammeltrieb ohne Druck (P-62, P-86).
- Pruefung: ELTERNTEIL (kein Kaufdruck), KIND (versteht ohne Text).

### I-3 Seltenheitsrituale
- Je Stufe eigene Oeffnung (Tabelle in BEWEGUNG_V3 5.4): Dauer 500 bis 2600 ms, Strahlen 0 bis 12, Partikel 0 bis 24, Ton RARITY_1 bis 7, Haptik. Eine gemeinsame Bausteinfamilie, nur Parameter aendern sich (Aufwand).
- Ort: Fund-Fenster, Kisten, Gacha-aehnliche Zufallskaeufe (mit Wahrscheinlichkeitsanzeige, P-64, PolicyService).
- Wirkung 5, Aufwand 4, Risiko 2 (Laenge; darum Ueberspringen ab 600 ms).
- Pruefung: Dauer bis Collect gemessen, Leistung (Partikel-Pool <= 24).

### I-4 Naechstes-Ziel-Streifen
- Aussehen: schmaler Streifen unter der Geld-Pille (Handy: oben Mitte): Symbol des Ziels (z. B. Saege Stufe 3), Fortschrittsleiste mit Teilstrichen, "Noch $1.200". Antippen springt zum Shop (Kauf-Karte hervorgehoben).
- Ort: HUD in allen drei Kontext-Zustaenden (Hafen gross, Kampf klein, Erkunden mittel). Existiert als Basis: `NextGoalPill.luau`.
- Wirkung 5, Aufwand 2, Risiko 1.
- Pruefung: wow-erster-blick (Ziel in 5 s sichtbar), Fairness (kein Druck: kein Timer).

### I-5 Muenzen im Bogen in die Pille
- Siehe BEWEGUNG_V3 5.3 (Muenzregen). Ausloeser: Verkauf, Aufgabe, Fund. LowVfxMode: 4 statt 12 Muenzen.
- Wirkung 4, Aufwand 2, Risiko 1. Pruefung: Tween-Zaehler, Bildrate.

### I-6 Zonen-Farbwelt
- Fenster-Flaeche mischt 8 bis 12 Prozent Zonenfarbe (SYSTEM_V3 1.6). Beim Wechsel der Zone 1,2 s Tween. Zonenfarben: Hafen warm, Wasser kalt, Gift gruen, Tiefe lila, Boss rot.
- Wirkung 4, Aufwand 2, Risiko 2 (zu viel Farbe; darum Obergrenze 12 Prozent, gemessener Kontrast >= 5,35).
- Pruefung: Kontrast am gerenderten Bild je Zone.

### I-7 Handzeichen-Hinweis
- Gezeichnete Hand (Handschuh) zeigt beim ersten Mal auf den naechsten Knopf (Nutzer tippt ihn: Hand verschwindet fuer immer). Max. 3 Hinweise in den ersten 60 s; nie im Kampf.
- Ort: Erste-60-Sekunden-Ablauf (SYSTEM_V3 8.1). Basis: `FtueGuideController`.
- Wirkung 4, Aufwand 2, Risiko 1. Pruefung: Neuling findet Kauf ohne Text (Rolle NEULING).

### I-8 Holo-Streifen (Mythisch)
- Diagonaler Streifen (UIGradient mit drei Rosa-Lila-Cyan-Haltepunkten), wandert alle 3 s einmal ueber die Karte (800 ms), 30 Prozent Deckkraft. LowVfxMode/ReducedMotion: statischer Streifen.
- Wirkung 4, Aufwand 2, Risiko 2. Pruefung: Name bleibt lesbar (Platte, Regel 4).

### I-9 Secret-Karte (Navy mit Regenbogenrand)
- Koerper Navy #0E111E (oben #1B274F), Rand 4 px mit UIGradient aus 7 Farben (Regenbogen), dreht sich 6 s je Umlauf; Eckmarke Navy-Raute mit Regenbogenrand; Name auf Silberplatte. Kein Rosa mehr. Ruhepunkt: Regenbogen nie schneller, nie breiter als 4 px (kein "Dauerfeuer", Schwaeche der Referenzen).
- Ort: Karte, Fund, Album-Silhouette (Raute mit Regenbogenstrich).
- Wirkung 5, Aufwand 3, Risiko 2. Pruefung: CVD-Pruefung (Form traegt), Kontrast Name auf Platte.

### I-10 "Fast geschafft"-Glimmen
- Upgrade-Karte, deren Preis innerhalb von 15 Prozent des Kontostands liegt, bekommt schwaches Atmen-Halo (30 bis 50 Prozent) und Banner "Gleich genug". Sonst ruhig. Nie rot, kein Timer. Hoechstens 1 Karte gleichzeitig.
- Wirkung 4, Aufwand 2, Risiko 2 (muss fair bleiben; Eltern-Sicht pruefen).
- Pruefung: ELTERNTEIL, Messung: lenkt es vom Spielen ab?

## 3. Aufwand und Reihenfolge (Entwurf)

1. Welle 3 (Figma): I-1 Zustaende, I-2 Album, I-3 Rituale (Storyboard), I-8 Holo, I-9 Secret-Karte, I-5 Storyboard.
2. Welle 4 (Bildschirme): I-4 im HUD, I-6 in allen Fenstern, I-7 im Tutorial, I-10 in Shop.
3. Phase D (nach "schoen"): Bausteine als Module (SYSTEM_V3 9.3); Rest nach Fenster-Freigabe.
