# Runde 15 (2026-12-14, Fehlerrunde)

**ERFÜLLT** (alle acht Mengen). Nur teilweise gemacht: nicht alle Standpunkte neu abgelaufen, Vorher-Bilder nur bei einem Teil der Änderungen, alter Spieler nur mit per Testbefehl gesetztem Profil (C).

| Vorgabe | Soll | Ist |
|---|---|---|
| Neue Mängel | 60 | 157 |
| Behoben (Stufe B) | 30 | 86 |
| Davon schwer/Blocker | 10 | 21 |
| Wow oder Neubau | Neubau | 1 (Optionen-Fenster) |
| Bereiche | 5 | 5 (Spielgefühl, Verständlichkeit, Oberfläche, Wirtschaft, Modelle) |
| Kataloge | 6 | 6 (02, 03, 04, 05, 06, 21) |
| Eigene Ideen | 5 | 5 |
| Neue Aufgaben/Mängel | 50 | 157 |

## Neuling gespielt
Frischer Test-Speicher, Handy-Simulation iPhone 13 (teils PC, weil die Simulation beim Neustart wegfiel), gelaufen und gedrückt wie ein Spieler.
Geschafft: schneiden (C), verkaufen +103 (C), Stärke Stufe 2 gekauft (C).
Zeiten: nicht belastbar gemessen, weil zwischen den Schritten Werkzeug-Wartezeit liegt.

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

## Katalog 21 Stabilität, Speichern, Sicherheit (vollständig: jede Nummer beantwortet, ST-35 beim Nutzer)
- Konsole: ST-01 Ja (B) · ST-02 Ja (B) · ST-03 Ja (B) · ST-04 Ja (B) · ST-05 Nein (M-0181) · ST-06 Ja (B) · ST-07 Ja (B)
- Prüfungen: ST-08 Ja (Prüflauf) · ST-09 Ja (Prüflauf) · ST-10 Ja (Prüflauf) · ST-11 Ja (C, /smoketest: 36× PASS) · ST-12 Ja (Prüflauf) · ST-13 Ja (Prüflauf)
- Speichern: ST-14 Ja (C) · ST-15 Ja (C, Lade-Funktion mit altem Stand) · ST-16 Nein (M-0273) · ST-17 Ja (D, DataService `_flush`) · ST-18 Ja (B, Test-Speicher) · ST-19 Ja (B) · ST-20 Ja (B) · ST-21 Ja (B) · ST-22 Ja (C, Goldschraube nach Neustart 1 von 10) · ST-23 Ja (B, Effekte 25 % nach Neustart) · ST-24 bis ST-28 Ja (D, DataService)
- Mitten drin: ST-29 Nein (M-0278) · ST-30 Ja (C) · ST-31 Ja (C, Tod beim Abschuss und im Flug) · ST-32 bis ST-34 Ja (C) · ST-35 beim Nutzer (N-12) · ST-36 Ja (C) · ST-37 Ja (C) · ST-38 Ja (C)
- Sicherheit: ST-39, ST-40 Ja (D) · ST-41 bis ST-43 Ja (D) · ST-44 Nein (M-0177) · ST-45 Nein (M-0176) · ST-46 Nein (M-0176) · ST-47 Ja (D) · ST-48 Ja (C) · ST-49 bis ST-52 Ja (D)
- Technik: ST-53 Ja (B) · ST-54 Nein (M-0241, behoben) · ST-55 Nein (M-0180) · ST-56 Ja (C) · ST-57 Ja (C, Speicher absichtlich ausfallen lassen: Spiel läuft weiter) · ST-58 Ja (C) · ST-59 Ja (B) · ST-60 Ja (B) · ST-61 Ja (C) · ST-62 Ja (B)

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
- M-0274 und M-0275 falsch gemeldet (Pfeil übersehen, Countdown missverstanden); beide widerlegt.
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

## Katalog 04 Knöpfe (vollständig: jede Nummer beantwortet, sechs beim Nutzer)
Gemessen: HUD, Mehr, Sammlung, Aufgaben, Shop, Stil, Talente, Geschenk, Optionen. 47 Knöpfe, beide Sprachen.
- KN-01 Ja (C) · KN-02 Ja (B) · KN-03 Ja (B) · KN-04 Ja (C) · KN-05 Ja (C, Skript: keine unsichtbare Fläche) · KN-06 bis KN-08 Ja (B) · KN-09 trifft nicht zu · KN-10, KN-11 Ja (B)
- KN-12 Ja (C) · KN-13 bis KN-15 Ja (B) · KN-16 Ja (C, „Nehmen“ und „✓ Aktiv“) · KN-17 Nein (M-0262) · KN-18 Nein (M-0263) · KN-19 Ja (B, Bonus-Uhr) · KN-20 bis KN-22 Ja (B)
- KN-23 Ja (C) · KN-24 beim Nutzer (N-13) · KN-25 Ja (B) · KN-26 beim Nutzer (N-16) · KN-27 bis KN-29 Ja (C) · KN-30, KN-31 Ja (B) · KN-32 Ja (C, Messskript) · KN-33 Ja (B) · KN-34, KN-35 Ja (C, beide Sprachen gemessen)
- KN-36 Ja (B) · KN-37 Ja (C) · KN-38, KN-39 Ja (B) · KN-40 Ja (C, „noch $50“) · KN-41 Ja (B) · KN-42 Ja (C) · KN-43 bis KN-48 Ja (C) · KN-49 Ja (C) · KN-50, KN-51 Ja (B) · KN-52 Ja (C, „Sicher? Nochmal“) · KN-53 Ja (B)
- KN-54 Ja (C) · KN-55, KN-56 beim Nutzer (N-15, N-14) · KN-57, KN-58 Ja (B) · KN-59, KN-60 Ja (C) · KN-61, KN-62 beim Nutzer (N-15: Nähe-Knöpfe fehlen auf meinen Bildern)

## Katalog 03 Symbole (vollständig)
- SY-01 Nein (M-0031) · SY-02 Ja (C) · SY-03 Nein (M-0282) · SY-04 bis SY-13 Ja (C, Prüftafel mit 26 Symbolen in 48 und 24 Pixeln, hell und dunkel) · SY-14 Ja (C) · SY-15 Nein (M-0283) · SY-16 Nein (M-0284)
- SY-17 Nein (M-0033) · SY-18 Ja (B) · SY-19 Nein (M-0286) · SY-20 Nein (M-0289) · SY-21 Nein (M-0285) · SY-22 Nein (M-0033) · SY-23, SY-24 Ja (C) · SY-25 Ja (B, Schloss) · SY-26 Nein (M-0262)
- SY-27 Ja (B) · SY-28 Nein (M-0284) · SY-29 Ja (C) · SY-30 Nein (M-0031) · SY-31 Ja (B) · SY-32 Nein (M-0181) · SY-33 trifft nicht zu (Symbole werden gezeichnet, nichts lädt) · SY-34 Ja (D, im Code gezeichnet)

## Katalog 02 Anzeigen (vollständig: jede Nummer beantwortet, drei beim Nutzer)
Gemessen an iphone_7 (667×375), iphone_13 (844×390), ipad_9th_generation und hd_1080, mit Ereignis, Ansage, Kampf und voller Tasche.
- HUD-01 Nein (M-0300) · HUD-02 Nein (M-0300) · HUD-03 Ja (B) · HUD-04 Nein (M-0299, 31 %) · HUD-05 Ja (C) · HUD-06 Ja (C, nach M-0290) · HUD-07 Nein (M-0296, behoben nur im Code) · HUD-08 bis HUD-10 Ja (C)
- HUD-11, HUD-12 Ja (B) · HUD-13 bis HUD-18 Ja (C) · HUD-19 Ja (C) · HUD-20, HUD-21 beim Nutzer (N-17) · HUD-22 Ja (C)
- HUD-23 Nein (M-0301) · HUD-24 bis HUD-28 Nein (M-0302) · HUD-29 Ja (B) · HUD-30 Nein (M-0302, AnnounceBanner.luau mit eigener Farbe) · HUD-31, HUD-32 Ja (C)
- HUD-33 Ja (C, nach M-0291) · HUD-34, HUD-35 Ja (B) · HUD-36 bis HUD-38 Ja (B) · HUD-39, HUD-40 Ja (C)
- HUD-41 Ja (B, vier Zwischenwerte beim Kauf) · HUD-42 Nein (M-0292, behoben nur im Code) · HUD-43 Nein (M-0303) · HUD-44 bis HUD-46 Ja (C) · HUD-47 Ja (B) · HUD-48 Ja (B, nach M-0293) · HUD-49, HUD-50 Ja (C)
- HUD-51 Ja (C) · HUD-52 Ja (C, Kartentext „VOLL!“, Ziel „Ab zum Verkauf!“) · HUD-53, HUD-54 Ja (B) · HUD-55 Nein (M-0304) · HUD-56 bis HUD-58 Ja (B) · HUD-59 Nein (M-0305) · HUD-60 beim Nutzer (N-18) · HUD-61, HUD-62 Ja (B)

## Zehn Prüfer (selbst gespielt, keine echten Personen; Bezug auf Bilder und Messungen der Runde)
- KIND: „Was soll ich mit so vielen Kästen?“ (M-0300) · „Die Säge ist ein grauer Knödel“ (M-0282) · „Alle Arme sehen gleich aus“ (M-0286) · „Warum ist der Schneide-Knopf am Haus?“ (M-0304) · „Große Klötze versperren die Sicht“ (M-0279). Morgen wieder? Ja: Titan zerlegen macht neugierig.
- NEULING: „Talente sind neu, aber nichts zeigt es“ (M-0262) · „Was ist Hitze?“ · „Was bringt die Serie ×4?“ · „Wo ist die Gießerei?“ (M-0289) · „Zwei Hinweise sagen Kaufen und Verkaufen“ (behoben, M-0294). Morgen wieder? Unsicher: zu viele Begriffe.
- PROFI: „Nach Stufe 2 derselbe Ablauf“ · „Kombo ohne Ziel“ · „Beute hat keine eigenen Zeichen“ (M-0285) · „Stil kostet viel und ändert nur Farbe“ · „Schild-Phase immer gleich“. Morgen wieder? Nein: nach einer Stunde fehlt ein neues Ziel.
- NÖRGLER: „Vier Randstärken“ (M-0302) · „Ränder 10, 12, 14“ (M-0301) · „Leisten ploppen auf“ (M-0303) · „Zwei Krabben, nur andere Farbe“ (M-0284) · „Ein Fehler in der Konsole“ (M-0306). Morgen wieder? Nein: wirkt zusammengesetzt.
- KÜNSTLER: „Böden einfarbig“ · „Modelle aus Klötzen“ · „Ereignis-Leiste sieht anders aus als alles andere“ (M-0305) · „Gebiets-Schilder nur Schrift“ (M-0289) · „Himmel und Boden konkurrieren mit den Knöpfen“. Morgen wieder? Ja: bunt und freundlich.
- UI-GESTALTER: „31 % Fläche verdeckt“ (M-0299) · „Fünf Schriftgrößen“ (M-0302) · „Geld-Feld sieht aus wie ein Knopf“ · „Ansage, Ereignis und Titan-Balken stapeln sich in der Mitte“ · „Magnet-Bild doppelt belegt“ (M-0283). Morgen wieder? Ja, mit Vorbehalt.
- SPIELDESIGNER: „Volle Tasche zeigte Kaufen“ (behoben, M-0294) · „Kein Ziel nach dem letzten Upgrade sichtbar“ · „Neustart schwer zu finden“ · „Freischaltungen ohne Feier“ (M-0262) · „Zweiter Titan unterscheidet sich im Ablauf kaum“. Morgen wieder? Unsicher.
- LEISTUNGSMESSER: „Am Handy ungemessen“ (N-01) · „6903 Teile in der Welt“ (Attribut PerfAuditTotalParts) · „2557 Teile allein im Hafen“ · „2530 auf der Insel“ · „Studio nur 44 Bilder je Sekunde“. Morgen wieder? Nein, falls das Handy ruckelt wie auf dem S24 gemeldet.
- HACKER: „Admin-Befehle nur in Studio prüfen“ · „Doppeltipp-Schutz nur bei Geschenk und Aufgabe angegriffen“ · „Zweiter Spieler nie getestet“ · „Handel nie zu zweit probiert“ · „Gleichzeitiges Verkaufen und Verlassen nie probiert“. Morgen wieder? Trifft nicht zu: nur Angriffe.
- ELTERNTEIL: „Zufallskisten mit Chancen auf Englisch: Common“ (M-0207) · „Countdown-Angebote drängen“ · „Robux-Käufe erst nach Veröffentlichen prüfbar“ · „Kind sieht nicht, was Geld und was Robux kostet, bis geprüft“ · „Einladen-Knopf ungeprüft“ (N-16). Morgen erlauben? Ja: keine Gewalt, kurze Texte.
