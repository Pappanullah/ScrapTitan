# Nachbau aus den Gemini-Referenzbildern (Stand 22.12.2026)

Quelle: `docs/ui-neubau/04_ergebnisse/roh/musterspiel` (94 Bilder, lokal, nicht in Git). Pakete und Prompts: `docs/ui-neubau/GEMINI/MUSTERSPIEL_ETAPPE_01` bis `07`.

## Was die Bilder schon zeigen (gesehen: HUD 028, Werkstatt 025, Karte 008)

| Bild | Referenz zeigt | Heute im Spiel | Folge |
|---|---|---|---|
| 028 HUD | Geld und Rucksack in einem gemeinsamen Messing-Rahmen mit Muenz- und Rucksack-Bild; MAP, GEAR, BOOK als quadratische Symbol-Knoepfe mit gemaltem Bild und Schrift darunter; Sprung rund grau mit Stiefel, Schnitt rund magenta mit Schere; Bonus als Rahmen-Kasten; Zahnrad oben rechts aus Messing | MAP, GEAR, BOOK als farbige Schrift-Knoepfe; Schnitt amber | HUD-Umbau (Knopf-Bilder aus `UiKitDaten`, Schnitt und Sprung rund) |
| 025 Werkstatt | Material-Chips oben mit Bild und Zahl, Zeilen mit Bild links, Preisknopf gruen, nicht leistbarer Knopf flach dunkel | schon umgesetzt (Vorrat-Chips, flacher Knopf) | Abgleich Farben und Rahmen |
| 008 Karte | Rundes Gebietsbild links in jeder Karte, aktuelle Karte mit Amber-Glut und "You are here", gesperrte gedimmt mit Schloss | schon umgesetzt (Gebietsbilder) | Abgleich Kartentitel-Leiste (Cyan mit Karten-Symbol links) |

## Reihenfolge fuer den Nachbau (nur das, was die Bilder schon belegen)
1. HUD (028, 018 bis 027): Knopfformen und Rahmen.
2. Boss-Leiste und Ansagen (147, 027).
3. Karte, Werkstatt, Geschenk, Buch: gegen Referenz abgleichen.
4. Weitere Fenster, sobald deren Bilder da sind (Etappe 7).

## Regel
Referenzbilder sind Vorbild fuer Aufbau, Formen und Farben. Texte und Zahlen kommen aus dem Spiel, nicht aus den Bildern. Gemalte Symbole kommen aus den 474 vorhandenen UI-Bildern (`UiKit.image`), nicht aus den Referenzbildern (die sind Vorlagen, keine Spiel-Dateien).
