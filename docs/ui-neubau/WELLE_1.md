# WELLE 1: Referenzen analysiert, Prinzipien-Katalog (UI-Gipfel)

Stand 25.12.2026. Auftrag: "UI-GIPFEL" (Nutzer, 25.12.2026). Freigabe-Gesetz: ins Spiel (`src/`) kommt nichts vor dem ausdruecklichen "schoen" des Nutzers nach Vorher/Nachher-Bildern. Diese Welle ist reine Doku.

## Ergebnis
- `docs/ui-neubau/ANALYSE_REFERENZEN.md`: Gesamttabelle ueber 39 Slides (16 Produkte) und die 30 Fenster der eigenen Vorlage, die zehn Fragen quer beantwortet, Methode, Grenzen.
- `docs/ui-neubau/PRINZIPIEN.md`: 87 nummerierte Prinzipien in 15 Gruppen mit Aussage, Messwert, Quelle, Anwendung und Beweisstufe.
- `docs/ui-neubau/analyse_teil/TEIL_1.md` bis `TEIL_4.md`: Einzelanalysen je Bild (2358 Zeilen), von vier Agenten einzeln angesehen und mit Python gemessen.

## Beweisstufe und Grenzen
- Messwerte der Referenzen: Stufe B (im Bild gemessen). Stichprobe durch mich: 3 Farbwerte nachgemessen, 2 deckungsgleich, 1 im Verlaufsbereich passend. Keine vollstaendige Zweitmessung (Stufe D fuer die Gesamtheit).
- Animation, Ton, Haptik, Timing: aus Standbildern nicht messbar, "unbekannt, Quelle fehlt". 12 Prinzipien sind deshalb reiner Entwurf (Beweis E), keine Referenzaussage.
- Zwei Referenzwerte widersprechen unseren Gesetzen und werden nicht uebernommen: weisser Glanzpunkt (P-16) und Tonzahl je Icon (P-33). Das Stilgesetz gewinnt.

## Korrekturen an frueheren Dokumenten
- `docs/ui-referenzen/00_eigene-vorlagen/notizen.md`: Zellen sind 1200x600 (nicht 400x200); Fensterbreite 38 bis 46 Prozent; Titelband ca. 12 Prozent; Weiss auf Band 2,1 bis 2,8 zu 1; Innenflaeche Navy #0C1279 bis #0E1966. Die Notizdatei selbst ist unveraendert, die Korrektur steht in `ANALYSE_REFERENZEN.md`.
- `docs/ui-neubau/01_analyse/ZUSAMMENFASSUNG.md` (19.12.) arbeitete mit Augenmass; die neuen Zahlen sind gemessen und ersetzen sie dort, wo sie sich unterscheiden.

## Die fuenf wichtigsten Erkenntnisse fuer SCRAP TITAN
1. Ruhiger dunkler Koerper (43 bis 79 Prozent), Farbe nur als Information, pro Zustand ein gesaettigtes Element.
2. Lesbarkeit der Referenzen kommt aus der Kontur (Weiss zu Flaeche nur 1,0 bis 3,9); wir sollen zusaetzlich 4,5 zu 1 auf dem Navy-Grund erreichen.
3. Tiefe aus Verlauf, Boden (4 bis 7 px Lippe) und Lichtbalken, nicht aus weichen Schatten.
4. Zustand, Seltenheit und Fortschritt als feste mehrkanalige Codes; Seltenheit waechst in Schrift (+45 Prozent), Rahmen (2 auf 6 px) und Leuchten.
5. Referenzen sind zu klein (kleinste Schrift im Mittel ca. 1,3 Prozent der Bildhoehe, Tippziele rechnerisch ca. 24 px am Handy) und setzen auf Dauer-Kaufdruck: wir uebernehmen das nicht.

## Offen
- Welle 2: `SYSTEM_V3.md` mit Farb-, Material-, Typo-, Raster-, Symbol-, Bewegungs-, Ton-, UX-Spezifikation; Bewegungswerte werden dort als Entwurf mit Messplan festgelegt.
- Haptik auf dem Handy: ob Roblox sie erlaubt, ist unbekannt (Doku pruefen).
- Gemini-Ergebnisse wurden hier nicht neu analysiert.
