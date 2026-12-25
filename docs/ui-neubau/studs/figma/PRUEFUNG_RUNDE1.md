# Pruefung Runde 1 - Figma-Seite "Studs Stil" (25.12.2026)

Gepruefte Bildschirme: Haupt-HUD, Kampf, Shop, Taeglich, Index, Pass, Optionen, je PC 1920x1080 und Handy 750x381.
Beweisstufe: B (Bilder angesehen, Messwerte aus Figma gelesen). Messung Runde 1 und Runde 2 siehe Mangel M-1005 bis M-1026 in `docs/qualitaet/maengelliste.md`.

Messwerte Runde 2 (Figma, alle 14 Bildschirme):
- Kleinste Schrift: PC 18 px (Erledigt), Handy 14 px. Soll 14: erfuellt.
- Tippflaechen Handy: keine unter 44 px (Toleranz 0,6 px, siehe M-1007). PC: keine unter 48 px ausser vorher Optionen (M-1011, behoben).
- Kleinster Abstand zwischen Tippflaechen: 12,0 px (Soll 12): erfuellt.
- Nichts ausserhalb des Bildes.

## Die elf Rollen

**KIND (10 J., Handy, 30 s Geduld)**
1. Shop Handy: Kaufknopf klebt an der Karte (6 px) - M-1005.
2. Kampf Handy: Text PANZER ragt ueber die Leiste - M-1019.
3. Optionen Handy: Zeilen kleben aneinander - M-1012.
4. Pass: ich sehe nicht, was ich bekomme, wenn "Erledigt" drueber steht - M-1016.
5. Index: wozu sind die Fragezeichen? (gewollt, Sammelziel; kein Mangel)
Wiederkommen? Ja, wenn der Kampf-Bildschirm am Handy lesbar ist; sonst Nein.

**NEULING**
1. Menue-Symbole links sind kaum vom Knopf zu unterscheiden - M-1008.
2. Pass: Stufentext liegt ueber der Leiste - M-1015.
3. Ausdauer-Symbol ist nicht erkennbar - M-1021.
4. Woher weiss ich, welche Karte gesperrt ist? Schloss und Wort "Stufe 15" reichen (kein Mangel).
5. Taeglich: Wort "Fertig" auf dem Symbol verdeckt die Belohnung - M-1016.
Wiederkommen? Ja.

**PROFI**
1. Handy-Menueplatte 43,56 px hoch - M-1007.
2. Boss-Leiste zeigt 55 % statt 64 % - M-1017.
3. Zwei Haupt-HUD-Fassungen haben gleiche Knopfgrosse, aber verschiedene Abstaende (12 px Handy, 12 px PC; kein Mangel).
4. Keine Anzeige fuer Kombo-Ablauf im Entwurf (Kampf PC: KOMBO x12 ohne Zeitbalken) - Folge-Aufgabe in Studio, kein Figma-Mangel.
5. Skill-Slots zeigen nur eine Zahl bei Abklingzeit, kein Kreisbogen - Einbauregel, in Studio per Sektor.
Wiederkommen? Ja.

**NOERGLER**
1. Gesperrt-Knopf grau auf grau 2,92:1 - M-1014.
2. Tab Kupfer weisser Text 3,41:1 - M-1013.
3. Saegeblatt-Zacken uneinheitlich - M-1022.
4. Die Ladebild-Maschine passt nicht zum Titan - M-1020.
5. Die Breite von Tabs und Karten ist je Bildschirm leicht verschieden (PC 190 gegen Handy 108 durch Skalierung; kein Mangel).
Wiederkommen? Ja, kleine Fehler.

**KUENSTLER**
1. Warnplatte "Ausweichen!" verdeckt den Gegner - M-1018.
2. Saegeblatt nicht regelmaessig - M-1022.
3. Ladebild passt farblich zu den Fenstern (Orange, Stahl, Dunkelblau): Stil erkennbar einheitlich (kein Mangel).
4. Zahnrad-Plaketten an den Titelbaendern: alle gleiche Form, Farbe wechselt nach Fenster: gewollt.
5. Kontur der Schrift gleichmaessig 2 bis 3 px: einheitlich (kein Mangel).
Wiederkommen? Ja.

**UI-GESTALTER**
1. Shop PC Leere unten und rechts - M-1009.
2. Tab Kupfer Kontrast - M-1013.
3. Pass: Overlays zu gross - M-1016.
4. Raster: alle Fenster 4:3 oder 3:4, Titelband ueber der Kante: einheitlich.
5. Schriftgroessen PC 20 bis 40, Handy 14 bis 20: drei Stufen, passt zu SCHRIFT.md.
Wiederkommen? Ja.

**SPIELDESIGNER**
1. Index nur 18 Eintraege sichtbar, Rest leer - M-1010.
2. Pass: Premium-Reihe zeigt nur gesperrte Dunkel-Felder, zu wenig Lust auf Kauf - M-1016.
3. Taeglich: Serie und Heute klar - kein Mangel.
4. Shop: 4 Karten, Magnet mit Rotpunkt als Empfehlung: Wirkung gut.
5. Kampf: Boss-Phase "2 von 3" sichtbar: gut.
Wiederkommen? Ja.

**LEISTUNGSMESSER**
1. 9 Rechtecke je Fenster in Figma, in Studio muessen es 1 ImageLabel mit SliceCenter sein - M-1024.
2. Ladebild als Hintergrund ist ein grosses Bild: Speicher pruefen in Welle 1.
3. Leisten 3-Slice: ebenfalls 1 Bild je Leiste.
4. Haupt-HUD hat ca. 45 Elemente in Figma; Studio-Ziel 20 bis 30 sichtbare ImageLabels (Messung in Welle 1).
5. Keine Dauerschleifen im Entwurf vorgesehen.
Wiederkommen? Unbekannt bis Studio-Messung (Bildrate).

**HACKER**
1. Kaufen/Abholen nur Server-Entscheid - M-1025.
2. Pass-Premium-Kauf nur ueber Roblox-Bestaetigung - M-1023.
3. Index-Fortschritt und Zahlen darf der Client nie berechnen (Regel M-1025).
4. Jeder neue Knopf mit Remote: Rate-Limit und Lebend-Pruefung (Regel M-1025).
5. Optionen: nur lokale Einstellungen, keine Schreibzugriffe auf Spielstand.
Wiederkommen? Ja.

**ELTERNTEIL**
1. Premium-Knopf mit R$ ohne Hinweis - M-1023.
2. Gemini-Bedingungen unklar - M-1026.
3. Keine Zufallskisten, kein Zeitdruck-Text: gut.
4. "Taeglich"-Serie droht nicht mit Verlust: gut.
5. Text ohne Fachwoerter: Werkzeug, Panzer, Spezial: gut.
Wiederkommen? Ja.

**TIKTOK-ZUSCHAUER**
1. Ladebild zeigt nicht den Titan - M-1020.
2. Kampf-Handy: Warnplatte verdeckt das Beste - M-1018.
3. Das Zahnrad-Medaillon als Markenzeichen ist wiedererkennbar: gut.
4. Farbwechsel je Fenster (Orange, Cyan, Violett) fuehlt sich wie eine Marke an: gut.
5. Teilen? Noch nicht: Bildschirme sind sauber, aber ohne Wow-Moment ausserhalb der Bilder (Effekte kommen in Studio).
Wiederkommen? Vielleicht.

## Ergebnis Runde 1
22 neue Maengel (M-1005 bis M-1026): 7 behoben (M-1005, 1006, 1008, 1009, 1010, 1011, 1012), 1 gebaut-ungeprueft (M-1014), 14 offen. Stufe M oder hoeher offen: M-1013 bis M-1019, M-1021, M-1023 bis M-1026. Naechste Runde: M-1013 bis M-1019 beheben und neu pruefen.

## Runde 2 (nach Behebung)
Neu gefunden: M-1027 (K), M-1028 (M, behoben). Das sind 2 neue Maengel, nicht 10: mehr belegbare Fehler fand ich in den Bildern nicht. Widerlegt nach Nachmessung: M-1017 (Boss-Fuellung ist 64,1 %), M-1019.
Offen Stufe M oder hoeher: M-1021 (Ausdauer-Symbol), M-1023 bis M-1026 (Einbauregeln und Lizenz, gehoeren in Studio-Welle 1 und LIZENZEN.md).
Abbruchkriterium (keine neue Runde mit Stufe M oder hoeher): Runde 2 fand 1 Mangel Stufe M, daher noch eine Runde, sobald Ersatzsymbol Ausdauer da ist.
Blinde Jury, Familienaehnlichkeit und Abstand zu den Referenzen: noch nicht gelaufen (offen).

## Blinde Jury (25.12.2026)
Aufbau: 10 Bilder mit zufaelligen Buchstaben ohne Herkunft: 4 eigene Figma-Bildschirme (Shop, Pass, Haupt-HUD, Kampf Handy), 3 Bilder aus Referenzpaket 001 und 007, 3 fremde Referenzbilder (Pakete 002, 005, 009). Zwei Juroren (Subagenten) bekamen nur die Bilder. Schluessel lag ausserhalb des Ordners.
- **Juror 1 (Zuordnung passt zum Schluessel):** bildet zwei Gruppen: eigene vier Bilder (dunkel, Schrottplatz, Metallrahmen, Nieten, gezeichnete Symbole) gegen alle sechs Referenzbilder (hell, bunt, Kacheln). Gleiche-Spielszene-Paare nur innerhalb der eigenen Bilder (Kampf/HUD, HUD/Shop), kein Paar zwischen eigenem und Referenzbild. **Nicht verwechselbar: bestanden.**
- **Juror 2:** seine Buchstabenbeschreibungen passen nicht zum Schluessel (er nennt einen Season Pass und ein Rostkoloss-Bild unter falschen Buchstaben). Ergebnis nicht verwertbar, nicht gezaehlt.
- **Erkennbar verwandt: nicht bestaetigt.** Juror 1 trennt uns von den Referenzen vor allem ueber Farbwelt und Thema (dunkel gegen hell); eine gemeinsame Formfamilie (Fasen, Nieten, Kontur) nannte er nicht. Das ist ein Mangel am Test und moeglicherweise am Stil: siehe M-1029.
Beweisstufe: B/C (ein verwertbares Urteil, kleine Stichprobe).
