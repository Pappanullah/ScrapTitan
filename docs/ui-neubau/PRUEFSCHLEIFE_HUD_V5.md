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

# Runde 3 (Gegenstand: Sieger S3)
Aenderungen gegenueber S2: Zettel AUFGABE 66 px mit Schrift 17 px (M-0950); Herzen 28 px unter die Muenzpille, KOMBO mit Plakette rechts vom Balken (M-0951, M-0952); Plaketten AKKU, REPARATUR, SCHILD unter den Skillmarken (M-0953); Erfahrungsbalken unter der Fahne im Hafen und beim Erkunden (M-0954); Plakette ZUM SELL-SCHILD unter dem Ziel-Zettel (M-0955); Saegeblatt statt Hammer am Knopf SCHNITT, Hammer nur noch BAUEN (M-0956); Schlagschatten 4 px auf jedem Aufkleber (M-0957); Zustand Folgebesuch als eigener Entwurf ohne Zettel (M-0959). Nicht angefasst: M-0958 (Bewegung), M-0942, M-0943.

## Messwerte Runde 3 (C)
| Bild | Gesamt | Mitte | Daumenzonen | Obere Kante |
|---|---|---|---|---|
| Hafen S2 / S3 | 28,0 / 31,5 | 0,0 / 4,9 | 33,9 / 37,6 | 46,8 / 52,8 |
| Kampf S2 / S3 | 33,2 / 34,0 | 6,9 / 10,8 | 35,4 / 40,0 | 53,8 / 51,8 |
| Erkunden S2 / S3 | 28,4 / 31,7 | 1,1 / 6,3 | 34,2 / 35,3 | 47,4 / 53,4 |
Befund: Die Mitte wird in jedem Bild wieder voller (Hafen +4,9, Kampf +3,9, Erkunden +5,2 Punkte), Ursache Erfahrungsbalken, Skillmarken mit Plaketten und die weichen Schatten der Marken (die Messung zaehlt jede Abweichung ueber 40, Schatten inklusive). Immer noch weit unter A, B, C im Kampf (32 bis 41 Prozent), aber ueber dem Ziel hoechstens 8 im Kampf (M-0960). Elemente 17 / 27 / 18, Knoten 109 / 113 / 101, Silhouetten 8 / 7 / 8. Schrift unter 14 px: 0. Rand unter 10 px: 0. Tippflaechen unter 44 px: 0.
Das war der Preis fuer die Behebung: Jede Behebung hat Elemente zugefuegt. Gegenmassnahmen in M-0960, M-0961, M-0966.

## Beschwerden Runde 3 je Rolle
**KIND:** (1) REPARATUR-Plakette deckt den Fahrer (M-0963). (2) Fadenkreuz bei AUFGABE sieht nach Kampf aus (M-0969). (3) SCHNITT mit Saegeblatt ist jetzt klar (behoben M-0956). (4) Herzen jetzt klein, 28 px, aber lesbar. (5) KOMBO jetzt lesbar. Wiederkommen: Ja.
**NEULING:** (1) Folgebesuch: Aufgabe nicht wiederzufinden (M-0967). (2) AKKU, REPARATUR, SCHILD jetzt benannt (behoben). (3) ZUM SELL-SCHILD sagt, wohin (behoben). (4) Zettel im Hafen: unklar, ob antippbar. (5) Kein Erfahrungswert am Balken (M-0961). Wiederkommen: Ja.
**PROFI:** (1) Kein Schildbalken (M-0965). (2) Erfahrungsbalken da, ohne Zahl (M-0961). (3) Fahigkeiten ohne Abklingzeit. (4) Gegnerbalken ok. (5) Kein Kombo-Zeitfenster (Balken ohne Zahl). Wiederkommen: Ja.
**NOERGLER:** (1) ZUM SELL-SCHILD 4 px ueber dem Steuerring (M-0962). (2) Plaketten rechts im Hafen decken die Weltschilder am Rand nicht. (3) Mitte im Kampf 10,8 Prozent (M-0960). (4) Skillplaketten ragen in die Daumenzone. (5) Zettel AUFGABE im Hafen 66 px ueberdeckt den linken Tentakel nur am Rand. Wiederkommen: Ja.
**KUENSTLER:** (1) Schatten weich statt hart (M-0964). (2) Schatten 4 px stellt Marken frei (behoben M-0957). (3) Plaketten uneinheitlich breit (M-0970). (4) Weisse Symbole bleiben, Gegenprobe offen (M-0942). (5) Hammer und Saegeblatt jetzt klar getrennt. Wiederkommen: Ja.
**UI-GESTALTER:** (1) Plaketten ungleich breit (M-0970). (2) Erfahrungsbalken ohne Zahl (M-0961). (3) Abstaende 12 px eingehalten ausser ZUM SELL-SCHILD (M-0962). (4) Alle Schriften 14 px und mehr. (5) Mindestflaechen alle 44 px. Wiederkommen: Ja.
**SPIELDESIGNER:** (1) Mitte im Kampf 10,8 (M-0960). (2) Hauptweg Hafen klar. (3) Folgebesuch ohne Weg zur Aufgabe (M-0967). (4) Kampf-Anzeigen vollstaendig (Herzen, Gegner, Kombo, drei Faehigkeiten, Sprint, Schnitt). (5) Erkunden: Weg zur Abgabe benannt (behoben). Wiederkommen: Ja.
**LEISTUNGSMESSER:** (1) 27 oberste Elemente im Kampf (M-0966). (2) Schlagschatten je Aufkleber sind im Spiel kein Effekt, sondern im Bild einbacken. (3) Knoten 109/113/101. (4) Atlas offen (M-0943). (5) Bildrate im Spiel unbekannt, Ort Studio nach Einbau. Wiederkommen: nicht beurteilbar (D).
**HACKER:** (1) Erstbesuch braucht Speicherort (M-0968). (2) Plakette ZUM SELL-SCHILD nur Text, kein Server-Wert. (3) Kein neuer Remote im Entwurf. (4) Zettelfortschritt nur Anzeige. (5) Folgebesuch-Zustand darf nicht vom Client bestimmt werden. Wiederkommen: nicht anwendbar (D).
**ELTERNTEIL:** (1) SHOP klein und grau (behoben). (2) Zettel ohne Druckwoerter. (3) Kein Hinweis auf Kaeufe im Kampf. (4) Erstbesuch-Zettel verschwindet, kein Dauerdruck (behoben M-0959). (5) Kein Hinweis auf Alter oder Zeit. Wiederkommen: Ja.
**TIKTOK-ZUSCHAUER:** (1) Standbild, Bewegung fehlt (M-0958). (2) Kampfbild lesbar, Schnitt-Saegeblatt gut wiedererkennbar. (3) Mehr Plaketten, weniger Ruhe im Bild. (4) Hafen ruhiger, Erfahrungsbalken gibt Fortschrittsgefuehl. (5) Teilen nur mit Bewegung. Wiederkommen und teilen: bedingt.

## Ergebnis Runde 3
Behoben: M-0950 bis M-0957, M-0959 (9). Offen aus frueher: M-0942, M-0943, M-0958. Neu: M-0960 bis M-0970 (11). Sieger S3. Die Mitte wird je Runde voller, weil jede Behebung ein Element zufuegt: Gegenmassnahme in Runde 4 (M-0960, M-0961, M-0966).

# Runde 4 (Gegenstand: Sieger S4, Hauptziel: Mitte im Kampf frei)
Aenderungen gegenueber S3: Faehigkeiten-Marken ohne Plakette 24 px nach unten in die Daumenzone (M-0960); Plaketten AKKU, FLICKEN, SCHILD nur im Zustand "Erstnutzung" als eigener Entwurf (M-0963, M-0970, Plaketten gleich breit 72 px); KOMBO als Text im Balken (M-0960); Erfahrungsbalken mit Zahl 450/1000 unter die Rucksackpille links (M-0961); Plakette ZUM SELL-SCHILD 30 px ueber dem Steuerkreis (M-0962); Schlagschatten hart, Radius 0, Versatz 4 px (M-0964); Schildbalken SCHILD 42/60 unter den Herzen (M-0965); Gruppen Herzen, Kombo, Faehigkeiten, Aktionen, Steuerkreuz (M-0966); roter Punkt an ZIELE im Folgebesuch (M-0967); Symbol Kalender statt Fadenkreuz im Zettel AUFGABE (M-0969).
M-0968 (Speicherort Erstbesuch): im Code gefunden, DataService.luau Zeile 34 hat onboardingStep (Zahl), Zeile 47 tutorialRewardClaimed. Beweis D (Datei gelesen). Beim Einbau dieses Feld lesen, kein neues Feld, SCHEMA_VERSION bleibt 6.

## Messwerte Runde 4 (C)
| Bild | Gesamt | Mitte | Daumenzonen | Obere Kante |
|---|---|---|---|---|
| Hafen S3 / S4 Erstbesuch / S4 Folgebesuch | 31,5 / 31,6 / 27,7 | 4,9 / 0,7 / 0,7 | 37,6 / 40,8 / 33,3 | 52,8 / 48,9 / 48,9 |
| Kampf S3 / S4 / S4 Erstnutzung | 34,0 / 33,8 / 34,7 | 10,8 / 2,4 / 8,7 | 40,0 / 41,2 / 41,2 | 51,8 / 51,7 / 51,7 |
| Erkunden S3 / S4 | 31,7 / 30,7 | 6,3 / 1,7 | 35,3 / 32,6 | 53,4 / 49,2 |
Ziel erreicht: Mitte im Kampf 2,4 Prozent (Soll hoechstens 8). Mit den Plaketten (Erstnutzung) 8,7, knapp ueber Soll (M-0971). Oberste Elemente 14 / 10 / 14 (vorher 17 / 27 / 18), Knoten 113 / 118 / 106, Silhouetten 8 / 7 / 8. Schrift unter 14 px: 0. Rand unter 10 px: 0. Tippflaechen unter 44 px: 0. Die Daumenzonen blieben bei 41,2 Prozent, weil dort jetzt mehr liegt (Faehigkeiten, Sprint, Schnitt): richtig so, aber M-0972.

## Beschwerden Runde 4 je Rolle
**KIND:** (1) Alle drei Balken sehen gleich aus (M-0973). (2) FLICKEN statt REPARATUR kenne ich, ok. (3) Ohne Plaketten weiss ich nicht, was die drei Marken tun, erst beim zweiten Blick am Symbol. (4) Roter Punkt gefaellt, ich tippe sofort. (5) SCHNITT mit Saegeblatt klar. Wiederkommen: Ja.
**NEULING:** (1) Sprint hat zwei Symbole (M-0980). (2) Ohne Plaketten im Normalzustand unklar (Erstnutzung behebt). (3) Punkt an ZIELE sagt, wo die Aufgabe ist (behoben M-0967). (4) Zahl im Erfahrungsbalken (behoben M-0961). (5) Zettel AUFGABE mit Kalender passt. Wiederkommen: Ja.
**PROFI:** (1) Herzen ohne Zahl (M-0975). (2) Schildbalken da (behoben M-0965). (3) Gegnerbalken und eigene Werte klar getrennt, links gebuendelt. (4) Keine Abklingzeit an Faehigkeiten. (5) Kombo mit Wort im Balken gut. Wiederkommen: Ja.
**NOERGLER:** (1) Steuerkreis nur 90 px (M-0972). (2) Daumenzonen 41,2 Prozent. (3) Marken unten nah an der Kante, 24 px Rand ok. (4) Mitte frei, Boss voll sichtbar (behoben). (5) Plakette ZUM SELL-SCHILD jetzt 30 px frei (behoben M-0962). Wiederkommen: Ja.
**KUENSTLER:** (1) Plakette kantig (M-0978). (2) Harte Schatten stehen (behoben M-0964). (3) Gruppen im Bild nicht sichtbar, Anordnung ruhig. (4) Gegenprobe Randfarbe offen (M-0942). (5) Zwei Amber-Balken (M-0973). Wiederkommen: Ja.
**UI-GESTALTER:** (1) Balken zu niedrig fuer 14 px (M-0974). (2) Gruppen sauber. (3) Mindestmasse alle erfuellt (14 px, 44 px, 10 px Rand). (4) Abstand 12 px zwischen allen Elementen links geprueft im Bild, einmal knapp: Schildbalken zu Zacke. (5) Erfahrungsbalken links unter Pille, vorher unter Fahne: ruhiger. Wiederkommen: Ja.
**SPIELDESIGNER:** (1) Mitte im Kampf 2,4 Prozent: Ziel erreicht. (2) Erstnutzung 8,7 (M-0971). (3) Hafen Erstbesuch 0,7 Prozent. (4) Zustandsentwuerfe Erstbesuch, Folgebesuch, Erstnutzung vorhanden. (5) Keine Ereignisanzeige (Aufleveln, Beute). Wiederkommen: Ja.
**LEISTUNGSMESSER:** (1) Knoten 118 im Kampf, 127 mit Plaketten (M-0976). (2) Oberste Elemente jetzt 10 bis 14. (3) Harte Schatten sind billiger als weiche (Radius 0). (4) Atlas offen (M-0943). (5) Bildrate unbekannt, Ort Studio. Wiederkommen: nicht beurteilbar (D).
**HACKER:** (1) Roter Punkt muss serverseitig (M-0977). (2) onboardingStep vorhanden, kein neues Feld (D). (3) Kein neuer Remote. (4) Erstnutzung darf nicht client-seitig freigeschaltet werden. (5) SHOP oeffnet nur Fenster. Wiederkommen: nicht anwendbar (D).
**ELTERNTEIL:** (1) Dauerhafter Punkt (M-0979). (2) Keine Preise. (3) SHOP klein und grau. (4) AUFGABE-Zettel verschwindet. (5) Kein Zeitdruck, kein Aufforderungswort. Wiederkommen: Ja.
**TIKTOK-ZUSCHAUER:** (1) Hafen voller (M-0981). (2) Kampfbild: Boss frei, sehr filmbar. (3) Bewegung weiter fehlt (M-0958). (4) Saegeblatt-Knopf wiedererkennbar. (5) Harte Schatten wirken wie Aufkleber, gut. Wiederkommen und teilen: bedingt.

## Ergebnis Runde 4
Behoben: M-0960 bis M-0965, M-0967 bis M-0970 (10), teilweise M-0966. Offen aus frueher: M-0942, M-0943, M-0958. Neu: M-0971 bis M-0981 (11). Hauptziel Mitte im Kampf erreicht (10,8 auf 2,4 Prozent).

# Runde 5 (Gegenstand: Sieger S5)
Aenderungen gegenueber S4: Steuerkreis 100 px (M-0972); Balken 22 px hoch (M-0974); Kombobalken Orange, Laengen 150 / 130 / 120 fuer Erfahrung, Kombo, Schild (M-0973); Plaketten als Pille mit Radius halbe Hoehe, 66 px breit (M-0971, M-0978); Faehigkeiten-Marken enger (Mittenabstand 72 px) und in der Erstnutzung 12 px tiefer (M-0971); Sprint-Symbol auch beim Erkunden (M-0980).
Als Regel (Beweis D, keine Zeichnung noetig): M-0975 Herzen mit Zahl nur ab mehr als 5; M-0977 der rote Punkt wird aus dem bestehenden Feld onboardingStep abgeleitet und ist nur Anzeige; M-0979 der Punkt erscheint einmal je Aufgabe und verschwindet nach dem Ansehen.
M-0976: Das Zaehlen von Figma-Knoten ist irrefuehrend. Neue Zaehlung "Spiel-Elemente" (gerechnet): jeder Aufkleber 2 (Bild und Text), jeder Balken 3 (Spur, Fuellung, Text), jede Plakette 2, Herzen je 1, Steuerkreuz 2, freie Texte 1.
M-0981 abgelehnt: Der Hafen-Erstbesuch ist absichtlich voller (Zettel), der Folgebesuch zeigt die ruhige Fassung (Spiel-Elemente 27).

## Messwerte Runde 5 (C)
| Bild | Gesamt | Mitte | Daumenzonen | Obere Kante | Spiel-Elemente | Knoten Figma |
|---|---|---|---|---|---|---|
| Hafen Erstbesuch | 31,5 | 0,7 | 40,8 | 48,9 | 29 | 113 |
| Hafen Folgebesuch | 27,5 | 0,7 | 32,9 | 48,9 | 27 | 104 |
| Kampf | 33,5 | 2,2 | 41,4 | 51,7 | 34 | 118 |
| Kampf Erstnutzung | 34,3 | 5,2 | 41,4 | 51,7 | 40 | 127 |
| Erkunden | 30,9 | 1,7 | 33,4 | 49,2 | 29 | 106 |
Mitte im Kampf mit Plaketten jetzt 5,2 (S4 8,7). Schrift unter 14 px: 0. Rand unter 10 px: 0. Tippflaechen unter 44 px: 0. Oberste Elemente 14 / 14 / 10 / 10 / 14. Silhouetten 8 / 7 / 7 / 7 / 8. Der Soll-Bereich 20 bis 30 Elemente wird nur im Kampf ueberschritten (34, mit Plaketten 40, M-0982).

## Beschwerden Runde 5 je Rolle
**KIND:** (1) x12-Zacke und Kombobalken fast gleiche Farbe (M-0984). (2) Marken unten kleben (M-0983). (3) Steuerkreis jetzt gross, gut. (4) Balken sind hoeher, Zahlen lesbarer (behoben). (5) Punkt an ZIELE klar. Wiederkommen: Ja.
**NEULING:** (1) Zahl ohne Wort EP (M-0992). (2) Sprint jetzt ueberall gleiches Symbol (behoben). (3) Zettel AUFGABE im Hafen klar. (4) Ohne Plaketten drei Marken unten ratlos, Erstnutzung loest das. (5) Hinweis ZUM SELL-SCHILD klar. Wiederkommen: Ja.
**PROFI:** (1) Schildbalken gruen, Schildmarke lila (M-0985). (2) Gegnerbalken ohne Phasen (M-0991). (3) Alle Werte links gebuendelt, gut. (4) Keine Abklingzeit. (5) Kombo orange verwirrt mit Zacke (M-0984). Wiederkommen: Ja.
**NOERGLER:** (1) Steuerkreis nah am unteren Rand (M-0986). (2) Mitte frei. (3) Daumenzonen 41,4 Prozent, aber es sind Bedienelemente. (4) Plakette ZUM SELL-SCHILD frei. (5) Marken 16 px auseinander (M-0983). Wiederkommen: Ja.
**KUENSTLER:** (1) Pillen und Balken gerade, Rest geneigt (M-0987). (2) Pillen-Plaketten passen jetzt zur Formensprache (behoben M-0978). (3) Farbwahl Orange und Amber zu nah (M-0984). (4) Gegenprobe Randfarbe offen (M-0942). (5) Schatten hart, stimmig. Wiederkommen: Ja.
**UI-GESTALTER:** (1) Zettel zu nah am Balken (M-0993). (2) Marken zu eng (M-0983). (3) Balken 22 px, Schrift atmet (behoben). (4) Alle Mindestmasse erfuellt. (5) Sicherer Bereich unten ungeklaert (M-0986). Wiederkommen: Ja.
**SPIELDESIGNER:** (1) Kampf 34 Elemente (M-0982). (2) Mitte 2,2 Prozent, Ziel klar erreicht. (3) Erstnutzung 5,2 Prozent, im Soll (behoben M-0971). (4) Drei Hafen-Zustaende sauber getrennt. (5) Keine Ereignisanzeigen. Wiederkommen: Ja.
**LEISTUNGSMESSER:** (1) Nur gerechnet, nicht gemessen (M-0988). (2) Kampf 34, Erstnutzung 40 Spiel-Elemente. (3) Atlas offen (M-0943). (4) Figma-Knoten 104 bis 127 spielen im Spiel keine Rolle mehr. (5) Bildrate unbekannt, Ort Studio. Wiederkommen: nicht beurteilbar (E).
**HACKER:** (1) Text der Abgabe-Plakette aus Konfiguration (M-0989). (2) Punkt nur Anzeige (Regel). (3) Kein neuer Remote. (4) onboardingStep vom Server. (5) Sprint und Schnitt rufen bestehende Remotes. Wiederkommen: nicht anwendbar (D).
**ELTERNTEIL:** (1) Punkt nie am SHOP (M-0990). (2) SHOP klein und grau. (3) Keine Preise. (4) Aufgabe verschwindet nach dem Erstbesuch. (5) Keine Aufforderungswoerter. Wiederkommen: Ja.
**TIKTOK-ZUSCHAUER:** (1) Gegnerbalken ohne Phasen (M-0991). (2) Kampfbild weiter frei und filmbar. (3) Bewegung fehlt (M-0958). (4) Saegeblatt-Knopf erkennbar. (5) Hafen ruhig. Wiederkommen und teilen: bedingt.

## Ergebnis Runde 5
Behoben: M-0971 bis M-0980 (10), abgelehnt mit Grund: M-0981. Offen aus frueher: M-0942, M-0943, M-0958. Neu: M-0982 bis M-0993 (12). Mitte im Kampf 2,2 Prozent, mit Plaketten 5,2.

# Runde 6 (Gegenstand: Sieger S6, letzte Runde des Solls)
Aenderungen gegenueber S5: Kombobalken Cyan, Schildbalken Lila (M-0984, M-0985); Wort EP im Erfahrungsbalken (M-0992); Phasenstriche bei 33 und 66 Prozent im Gegnerbalken (M-0991); Zettel Hafen 8 px tiefer (M-0993); Faehigkeiten-Marken Mittenabstand 80 px, in der Erstnutzung 52 px (M-0983); Pillen 1 Grad geneigt, Balken gerade (M-0987); linke Kampfspalte hochgeschoben, Steuerkreis bleibt 100 px mit Unterkante 357 (M-0986); Herzen als ein Bild gezaehlt (M-0982).
Als Regel (Beweis D): M-0986 sicherer Bereich unten 24 px; M-0987 Pillen +-1 Grad, Balken 0 Grad, Marken und Zettel +-3 Grad; M-0989 Text der Abgabe-Plakette aus bestehender Konfiguration; M-0990 roter Punkt nie an SHOP.
Nachbesserung im Lauf: Zacke x12 war auf 44 px zu klein geraten, auf 48 px erhoeht, Phasenstriche von 3 auf 5 px verbreitert (Ablesen im Bild).

## Messwerte Runde 6 (C)
| Bild | Gesamt | Mitte | Daumenzonen | Obere Kante | Spiel-Elemente | Unterkante |
|---|---|---|---|---|---|---|
| Hafen Erstbesuch | 31,7 | 0,7 | 42,1 | 48,9 | 29 | 360 |
| Hafen Folgebesuch | 27,5 | 0,7 | 32,9 | 48,9 | 27 | 360 |
| Kampf | 33,2 | 2,2 | 40,3 | 51,7 | 30 | 357 |
| Kampf Erstnutzung | 33,6 | 4,9 | 40,3 | 51,7 | 36 | 357 |
| Erkunden | 31,2 | 1,7 | 34,8 | 49,3 | 29 | 359 |
Kampf im Soll 20 bis 30 (30); mit Plaketten 36 (M-1004). Schrift unter 14 px: 0. Rand unter 10 px: 0. Tippflaechen unter 44 px: 0. Oberste Elemente 14 / 14 / 10 / 10 / 14.
Verlauf der freien Mitte im Kampf: A 38,8, B 40,5, C 32,2, S 4,7, S2 6,9, S3 10,8, S4 2,4, S5 2,2, S6 2,2 Prozent.

## Beschwerden Runde 6 je Rolle
**KIND:** (1) Zacke x12 klein (M-0994). (2) Kombobalken Cyan, klar anders als die Zacke (behoben). (3) Schildbalken Lila passt zur Marke (behoben). (4) Alles lesbar. (5) Verlorenes Herz schlecht sichtbar (M-0997). Wiederkommen: Ja.
**NEULING:** (1) Keine Richtung zum Sell-Schild (M-1000). (2) EP sagt, was die Zahl ist (behoben). (3) Ich weiss nicht, dass ich selbst nie getestet habe: Rollen sind gespielt (M-0999). (4) Zettel Aufgabe klar. (5) Marken ohne Namen im Normalzustand, Erstnutzung erklaert. Wiederkommen: Ja.
**PROFI:** (1) Herz verloren kaum sichtbar (M-0997). (2) Phasen im Gegnerbalken gut. (3) Keine Abklingzeit der Faehigkeiten. (4) Werte links gebuendelt. (5) Kein Schadensanzeiger. Wiederkommen: Ja.
**NOERGLER:** (1) Plakette ohne Pfeil (M-1000). (2) Mitte frei, Boss voll sichtbar. (3) Steuerkreis 100 px, Unterkante 357. (4) Marken Abstand 80 px, kein Tippfehler mehr. (5) Daumenzone Hafen 42,1 (M-0998). Wiederkommen: Ja.
**KUENSTLER:** (1) Flaechen ohne Material (M-1003). (2) Neigungsregel einheitlich (behoben). (3) Farbfamilien Cyan, Lila, Orange sauber verteilt. (4) Gegenprobe Randfarbe offen (M-0942). (5) Phasenstriche passen zu den Aufklebern. Wiederkommen: Ja.
**UI-GESTALTER:** (1) Hafen Unterkante 360 (M-0995). (2) Striche am Text (M-0996). (3) Mindestmasse ueberall erfuellt. (4) Gruppen sauber benannt. (5) Abstand Zacke zu Kombobalken 4 px, bewusst gruppiert. Wiederkommen: Ja.
**SPIELDESIGNER:** (1) Hafen Daumenzone (M-0998). (2) Kampf 30 Elemente, im Soll. (3) Erstnutzung 36 (M-1004). (4) Zustaende Erstbesuch, Folgebesuch, Erstnutzung vollstaendig. (5) Keine Anzeige fuer Beute/Aufleveln, kommt in eigenem Entwurf. Wiederkommen: Ja.
**LEISTUNGSMESSER:** (1) Spiel-Elemente nur gerechnet, im Spiel unbekannt, Ort Studio (M-0988). (2) Erstnutzung 36 (M-1004). (3) Atlas offen (M-0943). (4) Texturen werden zusaetzliche Bilder (M-1003). (5) Figma-Knoten 104 bis 129 irrelevant. Wiederkommen: nicht beurteilbar (E).
**HACKER:** (1) Phasen nur vom Server (M-1002). (2) Zaehler Erstnutzung braucht onboardingStep (M-1001). (3) Kein neuer Remote. (4) Punkt nur Anzeige. (5) Plakettentext aus Konfiguration. Wiederkommen: nicht anwendbar (D).
**ELTERNTEIL:** (1) Zaehler fuer Plaketten (M-1001). (2) Punkt nur an Aufgaben. (3) SHOP klein, grau, ohne Punkt. (4) Keine Aufforderungswoerter. (5) Keine Preise im HUD. Wiederkommen: Ja.
**TIKTOK-ZUSCHAUER:** (1) Striche am Text (M-0996). (2) Kampfbild frei, Boss voll. (3) Bewegung fehlt weiter (M-0958). (4) Saegeblatt-Knopf gross. (5) Cyan-Kombobalken setzt einen Farbakzent. Wiederkommen und teilen: bedingt.

## Ergebnis nach sechs Runden
Behoben in Runde 6: M-0982 bis M-0987, M-0989 bis M-0993 (11). Offen: M-0942, M-0943, M-0958, M-0988; neu M-0994 bis M-1004 (11). Sieger S6 ist der Endstand der HUD-Entwuerfe fuer Hafen, Kampf und Erkunden in Figma.
Freie Mitte im Kampf von 38,8 Prozent (A) auf 2,2 Prozent. Spiel-Elemente im Kampf von 34 auf 30. Kontrast Rot und Violett auf 4,6 zu 1. Schrift, Rand und Tippflaechen in allen Entwuerfen ohne Verstoss.
Grenzen: Alle Pruefer sind von mir gespielt (Beweis B, nicht A). Keine blinde Jury, keine Zustaende gedrueckt und gesperrt, keine Bewegung, kein Atlas, nichts im Spiel (M-0999).

