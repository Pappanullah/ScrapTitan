# Pruefschleife HUD Handy v5 (11 Rollen)
Stand 2026-12-25. Gegenstand: 9 Entwuerfe (A, B, C je Hafen, Kampf, Erkunden) in Figma, Seite "Material v5". Ergebnis: Sieger S (Hafen, Kampf, Erkunden) als vierte Fassung aus dem Besten von A, B, C.
Beweisstufen: B = im Bild gesehen, C = gemessen/gerechnet, D = nur gelesen.

## Messwerte (C)
Abdeckung durch HUD-Pixel gegen sauberes Szenenfoto (Abweichung > 40 je Kanal), in Prozent, Messskript messskripte/hud_v5_abdeckung.json. Mitte = 30 bis 70 Prozent Breite, 20 bis 80 Prozent Hoehe (dort steht Titan bzw. Gegner).
| Bild | Gesamt | Mitte | Daumenzonen unten | Obere Kante |
|---|---|---|---|---|
| Hafen A / B / C / S | 31,0 / 40,9 / 39,6 / 24,3 | 1,7 / 4,6 / 18,7 / 0,0 | 37,9 / 54,8 / 40,4 / 30,0 | 46,6 / 49,0 / 58,8 / 46,8 |
| Kampf A / B / C / S | 28,3 / 42,4 / 34,6 / 33,0 | 38,8 / 40,5 / 32,2 / 4,7 | 18,7 / 31,3 / 28,9 / 34,8 | 55,3 / 54,7 / 54,2 / 54,7 |
| Erkunden A / B / C / S | 27,7 / 37,0 / 30,6 / 28,8 | 0,9 / 8,2 / 4,7 / 1,1 | 25,9 / 41,9 / 31,5 / 34,7 | 47,2 / 50,5 / 49,6 / 47,4 |
Lesart: Die Mitte bleibt in S frei (Kampf 4,7 statt 32 bis 41 Prozent), die Gegner-Kombo-Anzeige zog in A, B und C die Mitte zu.
Kontrast Tinte (#2a170d) gegen Flaeche, gerechnet nach WCAG: amber 9,76; orange 7,26; gruen 7,43; cyan 8,28; blau 4,86; rot 4,45; violett 4,33 (rot und violett knapp unter 4,5, M-0947). Weiss gegen Tinte 17,12. Symbolfarbe selbst (Stahl) gegen Flaeche wurde gemessen: 1,08 bis 3,84, nicht tragfaehig; die Lesbarkeit kommt aus dem Tintenrand, deshalb weisses Symbol mit Tintenkontur.
Silhouetten je Bild: S 6, 7, 7 (Soll 5). Schrift unter 14 px: 0. Rand unter 10 px: 0. Tippflaechen unter 44 px: 0.

## Beschwerden je Rolle (je mindestens 5) und Antwort "Wuerde ich morgen wiederkommen?"
**KIND (10 J., Handy, 30 s):** (1) A: Knoepfe sehen alle gleich aus, Symbole grau auf orange. (2) B: zu viele Knoepfe, ich weiss nicht, wo ich druecken soll. (3) B Kampf: kleine Symbole in der Mitte (Gift, Flamme) kann ich nicht erkennen, 36 px. (4) C Hafen: KAMPF-Zacke riesig, gefaellt mir, aber Titan halb weg. (5) S: Beschriftung KARTE/SHOP winzig (M-0938). Wiederkommen: Ja, mit S, weil KAMPF und BAUEN sofort klar sind.
**NEULING:** (1) B Hafen: zwei Zettel plus drei Reiter plus vier Marken, keine Reihenfolge. (2) B Kampf: Aufgabe KRABBE 1/3 und Kombo gleichzeitig. (3) A Kampf: "x12 KOMBO" ohne Erklaerung. (4) S Kampf: x12 ohne Wort (M-0939). (5) S Hafen: keine Aufgabe sichtbar (M-0948). Wiederkommen: Ja, wenn die erste Aufgabe beim ersten Besuch erscheint.
**PROFI:** (1) Lebensanzeige doppelt (Herzen + Gegnerbalken, M-0940). (2) B: Debuff-Marken ohne Zeitanzeige. (3) A: Erfahrungsbalken fehlt. (4) C: Fahne ueber Pille ueberlagert Rucksackbalken. (5) Tinte-Symbole verlieren Details (M-0949). Wiederkommen: Ja.
**NOERGLER:** (1) B Erkunden: Zettel verdeckt Weltschild SELL. (2) S Erkunden: Zettel klebt am FORGE-Schild (M-0941). (3) B Hafen: Aufgabe-Zettel 84 px, zieht Blick weg von KAMPF. (4) C Kampf: drei Skillmarken auf einer Linie, Daumen deckt Mitte. (5) Rand 10 px knapp an Notch/Kamera. Wiederkommen: Ja, beim Rand und Zettel nachbessern.
**KUENSTLER:** (1) B starr, alles gerade. (2) A: Symbole grau neben bunten Knoepfen. (3) C: zu viele verschiedene Neigungen, wirkt unruhig, S nimmt -3 bis +3 sparsam. (4) Weiss auf Cyan und Gruen weniger Farbwirkung (M-0942). (5) Aufkleberrand weiss vs. Szene hell (Hafen) ist ok, Schatten traegt. Wiederkommen: Ja.
**UI-GESTALTER:** (1) Rot und Violett knapp unter 4,5 (M-0947). (2) B: 26 oberste Elemente im Kampf, Obergrenze erreicht. (3) A: Ausrichtung ok, aber monoton. (4) S: Abstand 12 px zwischen Marken ok. (5) Beschriftung ohne Unterlage (M-0938). Wiederkommen: Ja.
**SPIELDESIGNER:** (1) B/C Kampf: Mitte zu 32 bis 41 Prozent zu, Gegner nicht sichtbar. (2) C Hafen: Zacke in der Mitte stoert Boss-Blick. (3) S Hafen: Aufgabe fehlt (M-0948). (4) B: BAUEN/ZERLEGEN/TITAN als Reiter gleichwertig, kein Hauptweg. (5) S: BAUEN gruen links, KAMPF rot rechts, klarer Hauptweg. Wiederkommen: Ja.
**LEISTUNGSMESSER:** (1) Knoten 157/166/141 in B. (2) S 99/105/91. (3) Jede Plakette 6 Ebenen, im Spiel ein Bild je Plakette noetig (Atlas, M-0943). (4) Texte mit Kontur und Schatten kosten, nur sichtbare Texte erzeugen. (5) Keine Messung im Spiel moeglich, da nichts eingebaut: unbekannt, Ort: nach Welle 6 in Studio. Wiederkommen: nicht beurteilbar (D).
**HACKER:** (1) Entwurf hat nur Bilder, keine neuen Remotes. (2) Kampf-Knopf SCHNITT, Sprint und ZERLEGEN nutzen bestehende Remotes (M-0944). (3) Zettel-Fortschritt kommt vom Server, Client darf ihn nicht setzen. (4) Gegnerbalken nur Anzeige. (5) Kauf-Marke SHOP darf keinen Kauf ausloesen, nur Fenster oeffnen. Wiederkommen: nicht anwendbar, keine Funktion (D).
**ELTERNTEIL:** (1) B/C Hafen: SHOP-Knopf gross und mehrfach (M-0935, M-0945). (2) A: SHOP als Knopf gleichwertig mit BAUEN. (3) S: eine Marke SHOP, klein, sonst kein Kaufhinweis. (4) Texte kurz und ohne Druckwoerter. (5) Keine Preise im HUD. Wiederkommen: Ja.
**TIKTOK-ZUSCHAUER:** (1) C Hafen und Kampf wirken am staerksten (grosse Zacken). (2) S Kampf: Boss frei, gut filmbar. (3) Orange Arena schluckt orange Knoepfe (M-0946). (4) Weisse Symbole und dicke Raender lesen sich auch auf kleinem Bild. (5) KAMPF-Zacke als Wiedererkennung. Wiederkommen und teilen: Ja, mit S, wenn die Zacke aus C als Marke bleibt.

## Ergebnis
S gewinnt bei Mitte frei (0,0 / 4,7 / 1,1 Prozent), Silhouetten 6 bis 7 und Elementen 12 bis 19. Aus C uebernommen: Zackenform KAMPF/x12 und Schraeglage. Aus A: Rangfolge und Ruhe. Aus B: Beschriftete Marken.
Gemacht: eine Runde, 11 Rollen. Nicht gemacht: weitere Runden (Soll bis 6), blinde Jury Blender gegen Vektor, Zustaende, Einbau im Spiel.
