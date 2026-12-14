# Runde 15 (2026-12-14, Fehlerrunde) – Zwischenstand

**NICHT ERFÜLLT** (läuft noch).

| Vorgabe | Soll | Ist |
|---|---|---|
| Neue Mängel | 60 | 126 |
| Behoben (Stufe B) | 30 | 73 |
| Davon schwer/Blocker | 10 | 19 |
| Wow oder Neubau | Neubau | 1 (Optionen-Fenster) |
| Bereiche | 5 | 5 (Spielgefühl, Verständlichkeit, Oberfläche, Wirtschaft, Modelle) |
| Kataloge | 6 | 1 (05); 21 zu 85 % beantwortet, noch Punkte offen |
| Eigene Ideen | 5 | 5 |
| Neue Aufgaben/Mängel | 50 | 126 |

## Neuling gespielt
Frischer Test-Speicher, Handy-Simulation iPhone 13 (teils PC, weil die Simulation beim Neustart wegfiel), gelaufen und gedrückt wie ein Spieler.
Geschafft: schneiden (C), verkaufen +103 (C), Stärke Stufe 2 gekauft (C).
Zeiten: nicht belastbar gemessen, weil zwischen den Schritten Werkzeug-Wartezeit liegt.

## Noch offen in dieser Runde
Alter Spieler, alle Standpunkte und Fenster, Angriffs-Liste, sechs Kataloge, zehn Prüfer, 43 weitere Mängel, 24 Behebungen, ein Neubau.

## Messlauf Knöpfe und Fenster (667×375, Messskript)

| Knopf | vorher | nachher |
|---|---|---|
| Fenster schließen (X) | 45×45 | 51×51 (Optionen) |
| Sprache | 138×34 | 146×48 |
| Schalter-Zeile | 252×46 | 266×48 |
| Regler | 89×46 | 94×48 |
| Kauf-Feld unten | 330×44 | 330×48 |
| Sammlung-Reiter | 176×43 | im Bild größer, nicht nachgemessen |

## Katalog 05 Fenster (vollständig: 32 Ja/Nein, 1 trifft nicht zu, 3 in nutzer-tests.md)

- Ja (B): FE-01 (offen nach 0,19 s), FE-02 (zu nach 0,20 s), FE-03, FE-04, FE-10, FE-15, FE-16, FE-17, FE-18, FE-19 (passt, aber klein: M-0230), FE-21, FE-22, FE-24, FE-28, FE-30, FE-31, FE-35, FE-36
- Ja (C): FE-05 (Gamepad B per Testeingabe), FE-08, FE-09
- Ja (B): FE-11 (Kerne sagt, was zu tun ist), FE-12 (Shop MAX), FE-13 (Mehr zeigt Schloss und Bedingung)
- Nein: FE-06, FE-07 (M-0162), FE-23 (M-0172), FE-29 (M-0213)
- Ja (C): FE-25 (Geld und Boss-Zeit laufen bei offenem Fenster weiter), FE-26 (nach Kauf neu geöffnet, neue Stufe)
- Ja (B): FE-27 (Reiter gewechselt, neu geöffnet: wieder „Teile“) · Ja (C): FE-32 (Tod und Titan-Meldung bei offenem Fenster stören nicht)
- Trifft nicht zu: FE-14 (kein Ladezustand, Daten sind vor dem Öffnen da)
- ungeprüft, liegt beim Nutzer: FE-20 (N-08) · FE-33 (N-09) · FE-34 (N-10)

## Katalog 21 Stabilität, Speichern, Sicherheit (teilweise: 53 von 62 beantwortet, noch nicht vollständig)

- Konsole: ST-01 Ja (B) · ST-02 Ja (B) · ST-03 Ja (B) · ST-04 Ja (B) · ST-06 Ja (B) · ST-07 Ja (B) · ST-05 Nein (M-0181)
- Prüfungen: ST-08 Ja (Prüflauf, 25 von 25) · ST-09 Ja (Prüflauf, 25 von 25) · ST-10 Ja (Prüflauf, 25 von 25) · ST-12 Ja (Prüflauf, 25 von 25) · ST-13 Ja (Prüflauf, 25 von 25) · ST-11 ungeprüft (Kampftest nicht gelaufen)
- Speichern: ST-14 Ja (C) · ST-18 Ja (B, Test-Speicher) · ST-20 Ja (B, Test-Speicher) · ST-17 Ja (D, DataService `_flush`) · ST-24 Ja (D, DataService) · ST-25 Ja (D, DataService) · ST-26 Ja (D, DataService) · ST-27 Ja (D, DataService) · ST-28 Ja (D, DataService) · ST-15, ST-16 ungeprüft (nur Code) · ST-19, ST-21, ST-22, ST-23 ungeprüft (Neustart nicht gezielt geprüft)
- Mitten drin: ST-29, ST-30, ST-32, ST-33, ST-34, ST-36, ST-37, ST-38 Ja (C) · ST-31 ungeprüft (Katapult hier gesperrt) · ST-35 ungeprüft (Robux-Kauf nicht testbar)
- Sicherheit: ST-41, ST-42, ST-47, ST-49, ST-50, ST-51, ST-52 Ja (D) · ST-44 Nein (M-0177) · ST-46 Nein (M-0176) · ST-45 Nein (M-0176) · ST-39, ST-40 Ja (D, SalvageService prüft Abstand, Takt und Teil) · ST-43 Ja (D, SecurityAudit.isValidFiniteNumber, SettingsConfig.clean) · ST-48 Ja (C, Geschenk und Aufgabe mehrfach gedrückt)
- Technik: ST-53 Ja (B, Server startet ohne Ring-Fehler) · ST-55 Nein (M-0180) · ST-58 Ja (C, Rojo verbunden) · ST-59, ST-60, ST-62 Ja (B) · ST-54 Nein (M-0241, behoben) · ST-56 Ja (C, Modell-Ordner entfernt, Server läuft) · ST-57, ST-61 ungeprüft · nach Neustart gesehen: ST-19 Ja (B, Shop-Stufen), ST-21 Ja (B, Geschenk schon geholt)

## Eigene Ideen (nicht gebaut)

1. Die Boss-Leiste zeigt ein kleines Krakenbild, das beim Treffen wackelt und Arme verliert.
2. „Rekord von heute“: das schwerste Teil des Tages auf einer Tafel am Verkaufsstand.
3. Gemeinsamer Konfetti-Regen, wenn jeder auf dem Server den Titan einmal getroffen hat.
4. Sammlung: Teil antippen, es dreht sich in 3D und nennt seinen Titan.
5. Der Verkaufsstand wiegt sichtbar: ein Waage-Zeiger schlägt je nach Gewicht aus.

## Angriffe (Stufe C, Figur und Tod per Testskript)

| Angriff | Ergebnis |
|---|---|
| Zweimal nacheinander sterben | lebt wieder, keine doppelten Anzeigen |
| Tod bei offenem Shop | Fenster bleibt offen, kein Fehler |
| Tod beim Schneiden | kein Fehler; Beutel-Inhalt liegt am Todesort (M-0183) |
| Gegen den Pfosten am Verkaufsstand | bleibt stehen |
| Verkaufen nach Tod | Stand betreten, keine Fehlermeldung |

Damit: ST-29 Ja (C), ST-32 Ja (C), ST-38 Ja (C).

## Eigene Fehler
- Ein Lade-Ring (FeedbackController → PopupQueue → UiTheme → FeedbackController) ließ im Test die ganze Anzeige verschwinden. Sofort behoben. Die Projekt-Prüfung findet so etwas nicht.

## Angriffe (Runde 15, Handy-Simulation)
- Geschenk 3× schnell getippt: nur einmal gebucht (+150) – C
- Aufgabe 2× schnell getippt: nur einmal gebucht, Knopf zeigt „Fertig“ – C
- Gesperrten Knopf angetippt: Erklärung erscheint – C

## Katalog 06 Texte (vollständig: jede Nummer beantwortet, TX-33 beim Nutzer)
- Ja (B): TX-06, TX-08, TX-09, TX-10, TX-15, TX-16, TX-22, TX-25, TX-31, TX-34
- Ja (C): TX-12 (längste Meldung 4 s), TX-13 (halbe Sekunde je Wort), TX-14 (260 Texte per Skript, keiner über 8 Wörter), TX-17 (20×W als Name auf 7 Schildern), TX-18 (10 Mio. in Anzeige und Shop), TX-32 (30 s Schneiden, keine Wiederholung)
- Nein: TX-01 (M-0189, M-0207) · TX-02 (M-0218) · TX-03 (M-0217, M-0266) · TX-04 (M-0223) · TX-05 (M-0222) · TX-07 (M-0224) · TX-11 (M-0195) · TX-19 (M-0267, M-0269) · TX-20 (M-0226) · TX-21 (M-0270) · TX-23 (M-0227) · TX-24 (M-0228) · TX-26 (M-0214) · TX-27 (M-0252) · TX-28 (M-0268) · TX-29 (M-0229)
- Trifft nicht zu: TX-30 (kein freier Spielertext sichtbar)
- Beim Nutzer: TX-33 (N-11)

## Neuer Spieler, zweiter Durchgang (Handy-Simulation, Profil per Testbefehl zurückgesetzt: C)
Gesehen: erstes Ziel sofort sichtbar, erster Schnitt nach Hinlaufen, Verkauf, „HIER!“ am Shop, Schild-Phase mit Bodenpfeilen zu allen drei Kristallen.
Gefunden: M-0244 bis M-0253. Zeiten nicht gestoppt (Werkzeug-Wartezeit).

## Katalog 04 Knöpfe (Handy 667×375 und PC, teilweise)
Gemessen: HUD, Mehr, Sammlung, Aufgaben, Shop, Stil, Optionen. Kleinster Knopf nach der Korrektur: 48 Pixel.
- Ja (B): KN-02, KN-06, KN-07, KN-08, KN-10, KN-11, KN-13, KN-14, KN-15, KN-20, KN-21, KN-22, KN-25, KN-31, KN-33, KN-36, KN-38, KN-39, KN-41, KN-50, KN-51, KN-53, KN-57, KN-58
- Ja (C): KN-01 (im kleineren Format gemessen), KN-04, KN-12, KN-23, KN-27, KN-29, KN-37, KN-43, KN-44, KN-54, KN-59
- Nein: KN-03 (M-0261), KN-17 (M-0262), KN-18 (M-0263), KN-30 (M-0264), KN-32 (M-0265)
- trifft nicht zu: KN-09 (kein gefährlicher Knopf in den Fenstern)
- ungeprüft: KN-05, KN-28, KN-45, KN-46, KN-48, KN-60, KN-61, KN-62 (noch nicht versucht) · KN-16, KN-40, KN-42, KN-47, KN-49, KN-52 (Zustand nicht hergestellt) · KN-19 (Abklingzeit nicht gesehen) · KN-24 (Ton, Nutzer) · KN-26 (Freunde-Fenster erscheint in Studio nicht) · KN-34, KN-35 (Sprache nicht umgestellt) · KN-55, KN-56 (echter Finger und Gamepad, Nutzer)
