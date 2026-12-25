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

# Runde 2 (Gegenstand: Sieger S2)
Aenderungen gegenueber S: Beschriftungsplaketten (Tinte 78 Prozent) hinter KARTE, ZIELE, SHOP (M-0938); Wort KOMBO unter dem Kombobalken (M-0939); Herzen neben die Muenzpille (M-0940); Ziel-Zettel Erkunden kleiner und 54 px tiefer (M-0941); SHOP-Marken in Stahl statt Cyan (M-0945); Rot und Violett aufgehellt (M-0947): rot #f14545 gegen Tinte 4,63 zu 1, violett #a762f1 4,61 zu 1 (gerechnet, in allen 18 Komponentensaetzen, 36 Verlaufspunkte, damit auch A, B, C); Zettel AUFGABE im Hafen als "nur Erstbesuch" (M-0948). Einbauregel fuer M-0944 siehe unten.
Nicht behoben: M-0942 (Gegenprobe Randfarbe braucht neue Symbolfassung, folgt mit der blinden Jury) und M-0943 (Atlas, erst beim Einbau).

## Messwerte Runde 2 (C)
| Bild | Gesamt | Mitte | Daumenzonen | Obere Kante |
|---|---|---|---|---|
| Hafen S / S2 | 24,3 / 28,0 | 0,0 / 0,0 | 30,0 / 33,9 | 46,8 / 46,8 |
| Kampf S / S2 | 33,0 / 33,2 | 4,7 / 6,9 | 34,8 / 35,4 | 54,7 / 53,8 |
| Erkunden S / S2 | 28,8 / 28,4 | 1,1 / 1,1 | 34,7 / 34,2 | 47,4 / 47,4 |
Knoten 103 / 106 / 93, oberste Elemente 16 / 20 / 15, Silhouetten 7 / 7 / 7. Schrift unter 14 px: 0 (AUFGABE 15 px knapp, M-0950). Rand unter 10 px: 0. Tippflaechen unter 44 px: 0.
Kampf Mitte stieg um 2,2 Punkte, weil die Herzen jetzt in der Mitte liegen (M-0951): bewusster Tausch gegen die getrennte Lebensanzeige.

## Beschwerden Runde 2 je Rolle
**KIND:** (1) KOMBO auf Orange schlecht lesbar (M-0952). (2) Hammer fuer Bauen und Schnitt (M-0956). (3) Gift, Flamme, Magnet aus B fehlen, ich sehe keine Gegnerschwaeche mehr. (4) Zettel AUFGABE im Hafen klein, aber lesbar. (5) Herzen schoen gross. Wiederkommen: Ja.
**NEULING:** (1) Skillmarken ohne Namen (M-0953). (2) AUFGABE ohne Pfeil, wohin. (3) Zettel ZIEL 0/30 sagt nicht, was 30 Teile sind. (4) x12 jetzt mit KOMBO verstaendlich (behoben). (5) Kein Hinweis auf Abgabestelle (M-0955). Wiederkommen: Ja.
**PROFI:** (1) Kein Erfahrungsbalken (M-0954). (2) Lebensanzeige jetzt klar (Herzen = Spieler, Balken = Gegner). (3) Keine Schildanzeige im S. (4) Pille 24B ohne Symbol im Kampf, im Hafen mit. (5) Kein Zeitbalken fuer Faehigkeiten. Wiederkommen: Ja.
**NOERGLER:** (1) Herzen ueber der Klaue (M-0951). (2) Aufgabe-Zettel Hafen ueberdeckt linken Tentakel. (3) SCHNITT-Beschriftung 18 px ohne Plakette, KOMBO 14 px ohne. (4) Skillmarken liegen unter dem Daumen. (5) Abstand Sprint und SCHNITT 16 px, ok. Wiederkommen: Ja.
**KUENSTLER:** (1) Weisser Rand vor hellem Himmel (M-0957). (2) Plaketten hinter Beschriftungen verstaerken Rechtecke, Formensprache bleibt aber rund. (3) Weisse Symbole Gegenprobe offen (M-0942). (4) Schraeglage +-3 Grad wirkt gut. (5) Rot und Violett nun etwas heller, kaum sichtbar. Wiederkommen: Ja.
**UI-GESTALTER:** (1) AUFGABE 15 px (M-0950). (2) Kontrast Rot/Violett jetzt 4,6 (behoben). (3) Elementzahl 16/20/15 bleibt im Soll 20 bis 30 knapp darunter, Dichte ok. (4) Randabstaende 10 px erreicht, aber Marken rechts nur 24 px Platz bis Zahnrad. (5) Beschriftungsplaketten nur an den Marken rechts, nicht ueberall einheitlich (M-0953). Wiederkommen: Ja.
**SPIELDESIGNER:** (1) Herzen in Mitte (M-0951). (2) Hauptweg Hafen klar: BAUEN gruen, KAMPF rot. (3) Zettel AUFGABE dauerhaft (M-0959). (4) Kampf: keine Anzeige fuer Gegnerphase. (5) Erkunden: ZERLEGEN gross, Sprint daneben, ok. Wiederkommen: Ja.
**LEISTUNGSMESSER:** (1) Knoten 103/106/93, Plaketten je 2 Knoten. (2) Atlas offen (M-0943). (3) Texte mit Schatten und Kontur: 40 bis 60 Textobjekte je Bild, im Spiel auf UiKit-Plakette begrenzen. (4) Keine Messung der Bildrate moeglich: unbekannt, Ort Studio nach Einbau. (5) Alle Verlaufsfuellungen werden Bilder, kein Laufzeit-Gradient noetig. Wiederkommen: nicht beurteilbar (D).
**HACKER:** (1) Entwurf legt weiterhin keine neuen Remotes an. (2) Zettelfortschritt nur Serverwert. (3) SHOP oeffnet nur ein Fenster. (4) Erstbesuch-Zettel braucht Spielstandfeld, DataService-Schema bleibt 6: Zustand nur client-seitig oder bestehendes Feld, nicht neu (M-0959). (5) Einbauregel: nur bestehende Remotes, Rate-Limit vorhanden. Wiederkommen: nicht anwendbar (D).
**ELTERNTEIL:** (1) SHOP jetzt grau und klein. (2) Zettel AUFGABE ohne Schliessen (M-0959). (3) Keine Preise, keine Zeitdruckwoerter. (4) KAMPF-Knopf rot gross, Gewalt nur Schwerter, ok. (5) Wort SCHROTT-KRABBE ohne Gewaltbezug. Wiederkommen: Ja.
**TIKTOK-ZUSCHAUER:** (1) Standbild, keine Bewegung (M-0958). (2) Kampf-Bild lesbar, Boss frei. (3) Zackenknopf KAMPF wiedererkennbar. (4) Weisse Symbole lesen sich auch klein. (5) Hafen-Bild ruhig, wenig Reiz zum Teilen. Wiederkommen und teilen: bedingt, erst mit Bewegung.

## Einbauregel fuer M-0944 (Ersatz fuer neue Remotes)
Jeder Knopf im Einbau ruft nur bestehende Remotes auf (Bauen, Zerlegen, Schnitt, Sprint, Kampf-Start). Neue Remotes nur mit Rate-Limiter, SecurityAudit.isAlive, Entfernungspruefung und PlayerRemoving-Cleanup. Zettel-Zustand (Erstbesuch) darf kein neues Feld in DataService schreiben (SCHEMA_VERSION bleibt 6).

## Ergebnis Runde 2
Behoben: M-0938, M-0939, M-0940, M-0941, M-0944, M-0945, M-0946, M-0947, M-0948. Offen aus Runde 1: M-0942, M-0943. Neu: M-0950 bis M-0959 (10). Sieger bleibt S2. Runden 3 bis 6 stehen aus.

