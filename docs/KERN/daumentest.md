# Daumen-Test Handy (24.12.2026, Stufe B)

Messung im Studio, Handy-Simulation iphone_17_pro quer (Anzeige 750 x 381). Regel: jeder Knopf mindestens 44 px kurze Seite, jede sichtbare Schrift mindestens 14 px.
Schrift mit TextScaled wird per TextService berechnet (groesste Groesse, die in den Kasten passt), nicht geschaetzt.

| Fenster / Seite | Knoepfe | kleinster Knopf | kleinste Schrift | Ergebnis |
|---|---|---|---|---|
| HUD (ohne Fenster) | 8 | 44 | 14 | bestanden |
| Shop, Upgrades | 15 | 44 | 14 | bestanden |
| Shop, Boosts | 18 | 44 | 14 | vorher 7 Knoepfe 38 px, behoben |
| Mehr-Menue | 15 | 44 | 14 | bestanden |
| Aufgaben: Heute / Woche / Jagd / Code | 16 / 14 / 13 / 14 | 44 | 14 | bestanden |
| Talente: Sammeln / Tricks / Geld / Rebirth | 17 / 17 / 17 / 15 | 44 | 14 | bestanden |
| Stil: Dock | 16 | 44 | 14 | bestanden |
| Stil: Titel | 18 | 44 | 14 | vorher 7 Knoepfe 43,7 px, behoben |
| Geschenk | 10 | 44 | 14 | bestanden |
| Einstellungen: Ton / Bildschirm | 15 / 16 | 44 | 14 | bestanden |
| Sammlung: Teile / Kerne / Farben | 12 / 12 / 12 | 44 | 14 | bestanden |
| Pass und Schmiede | 41 | 44 | 14 | bestanden |
| Drohnen | 9 | 44 | 14 | bestanden |
| Karte | 20 | 44 | 14 | vorher Namen Sky Archipelago 12 und Deep Wreck Field 13, behoben |
| Werkstatt | 15 | 44 | 14 | vorher Zeile "Cash from enemies and bosses" 13, behoben |

## Nicht gemessen
- Handel (Schalter TRADE aus) und Schaufenster-Ansicht: Fenster oeffnete sich nicht.
- Siegestafel, Meldungen, Banner: kommen nur kurz; Banner am Handy sind 14 (Seltener Fund, Foto).
- Tutorial-Hinweise, Kontext-Angebote, Combo-Banner, Kampfzahlen.
- Echtes Handy (Stufe A): nicht vorhanden. Die Simulation misst Pixel, nicht Daumen.

## Behoben in diesem Durchlauf
- Boosts: Kaufknopf 42 auf 50 hoch, Karten 148 auf 158 (BoostPage.luau).
- Titel: Knopf 48 auf 50 hoch (StyleWindow.luau).
- Karte: Symbol am Handy 38 auf 30, Mindestschrift 10 auf 14 (ZoneMapWindow.luau).
- Werkstatt: Text "Geld von Gegnern und Bossen" auf "Gegner-Geld" gekuerzt (GearConfig.luau, Translations.luau).

## Runde 2 (24.12.2026, nach der Pruefer-Runde, Stufe B)
Gleiche Simulation (iphone_17_pro quer, 750 x 381), gleiche Regel (Knopf mindestens 44 px, Schrift mindestens 14 px), Schrift wieder per TextService berechnet. Gemessen nach den Aenderungen an Kaufknopf, Titan-Leiste, Drohnen, Aufgaben, Titel und Boosts.

| Fenster / Seite | Knoepfe | kleinster Knopf | kleinste Schrift | Ergebnis |
|---|---|---|---|---|
| HUD (mit Kaufknopf und Preis) | 10 | 44 | 14 | bestanden |
| Shop, Boosts (mit Pfeil) | 18 | 44 | 14 | bestanden |
| Index (Teile / Kerne / Farben) | 12 / 12 / 12 | 44 | 14 | bestanden |
| Aufgaben: Heute / Woche / Jagd / Code | 16 / 14 / 13 / 14 | 44 | 14 | bestanden |
| Talente: Sammeln / Tricks / Geld / Rebirth | 17 / 17 / 17 / 15 | 44 | 14 | bestanden |
| Stil: Titel | 18 | 44 | 14 | bestanden |
| Einstellungen, Ton / Bildschirm | 15 / 16 | 44 | 14 | bestanden |
| Geschenk | 10 | 44 | 14 | bestanden |
| Pass und Schmiede | 41 | 44 | 14 | bestanden |
| Drohnen (Stufe 1, mit 'after Laser') | 10 | 44 | 14 | bestanden |
| Karte | 20 | 44 | 14 | bestanden |
| Werkstatt | 15 | 44 | 14 | bestanden |
| Mehr-Menue | 15 | 44 | 14 | bestanden |

Fotos: `docs/KERN/fotos/bereich1_nachher/*_handy_nachher.jpg` (hud, shop_boosts, karte, werkstatt, mehr, drohnen, quests, style_titel neu am 24.12.).

## Weiter nicht gemessen
Handel (Schalter TRADE aus), Schaufenster-Ansicht, kurze Meldungen und Banner, Tutorial-Hinweise, Combo-Banner, Kampfzahlen. Echtes Handy (Stufe A): nicht vorhanden. Fotos `toast_*` stammen noch von vor dem Fix und muessen neu aufgenommen werden.
