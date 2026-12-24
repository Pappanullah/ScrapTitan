---
type: fehler
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [fehler/klasse]
aliases: []
quelle: docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fehlerklasse_UI

TL;DR: Kategorie UI-Bau und Anzeige: 117 Maengel, davon 12 schwer oder blockierend, 55 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
117 Eintraege. Schwere: K 35, M 70, S 12. Status: behoben 55, gebaut 14, geprueft 2, offen 44, sonst 2.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0139: ein Platz oben, Kern-Anzeige links
- M-0441: LoadingCover: Szenenbild, Titel, Tipp, Balken, mindestens 2,2 s, hoechstens 12 s
- M-0449: feste 15 px, Knopf 208 px breit, 4 px hoeher
- M-0467: in den ersten 60 s nur SHOP, SELL und den Hinweis zeigen
- M-0479: UiKit.skinBar dehnt das Bild nur in die Breite
- M-0480: Fenster 340 statt 300 hoch
- M-0491: Schrift rueckt rechts neben das Schloss
- M-0499: feste Schrift 22, zwei Zeilen, Platte 64 hoch, direkt unter der Level-Leiste (IgnoreGuiInset)

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0139 | Handy oben | Sprung-Warnung, Schild und Kern-Anzeige lagen uebereinander -> **ein Platz oben, Kern-Anzeige links** | behoben |
| M-0441 | Ladebildschirm | Es gab keinen: der Spieler sah beim Start die halbfertige Welt -> **LoadingCover: Szenenbild, Titel, Tipp, Balken, mindestens 2,2 s, hoechstens 12 s** | behoben |
| M-0449 | Werkstatt Handy | Knopftext war auf etwa 11 px geschrumpft (TextScaled bei zwei Zeilen) -> **feste 15 px, Knopf 208 px breit, 4 px hoeher** | behoben |
| M-0467 | Neuling, Sekunde 0 | Neun Bedienelemente gleichzeitig (SHOP, MORE, MAP, GEAR, BOOK, FORGE, SELL, Bonus, Einstellungen, DEV) plus Hinweis; ein Zehnjaehriger weiss nicht, wohin zuerst -> **in den ersten 60 s nur SHOP, SELL ... | behoben |
| M-0472 | Erfolg-Meldung oben | Text "Goal: Abyssal-Lizenz! (+$5000, +3 SP, Titel <LEGENDE>)": "SP" unverstaendlich, spitze Klammern, "Goal" statt Erfolg, zwei Zeilen -> **"Achievement: ... +3 points, title LEGENDE", kuerzer, ohne K... | gebaut |
| M-0479 | Aufgaben, Reiter Woche (Handy) | Langer Balken zeigt das Bild nur als kurzes weisses Stueck in der Mitte (ScaleType Fit) und die Fuellung laeuft darunter weg -> **UiKit.skinBar dehnt das Bild nur in die Breite** | behoben |
| M-0480 | Einstellungen, Reiter Bild (Handy) | Dritte Zeile "Calm visuals" ragt unten aus dem Fenster -> **Fenster 340 statt 300 hoch** | behoben |
| M-0487 | alle Fenster | Messung im Spiel: nur 42 von 474 Bildern in Shop, Aufgaben, Geschenk, Optionen, Talente, Style, Buch benutzt (Rest: Material-Symbole, Begleiter, Zonen, Truhen, Rang, Boss-Koepfe, Slot-Karten, Toast-Ra... | offen |
| M-0491 | alle Knoepfe im Gesperrt-Zustand | Schrift lag auf dem Schloss des Gesperrt-Bildes -> **Schrift rueckt rechts neben das Schloss** | behoben |
| M-0499 | HUD Handy | Ansagetext schrumpfte am Handy auf etwa 5 px (TextScaled in 44 px hoher Platte) und lag zu tief -> **feste Schrift 22, zwei Zeilen, Platte 64 hoch, direkt unter der Level-Leiste (IgnoreGuiInset)**; We... | behoben |
| M-0539 | Level-Up Anlass | Es gibt kein Spieler-Level, nur die Saison-Stufe; fuer neue Spieler kommt die erste Stufe erst nach 135 XP (etwa 12 Schnitte) -> **frueher feiern: erste Stufe nach wenigen Schnitten oder eigenes Spiel... | gebaut |
| M-0543 | AlwaysOnTop-Schilder im Spiel | Stellen mit AlwaysOnTop=true: DockMarkerController (YOUR DOCK), EmoteController, TutorialController, CutFeelV2 (3 Stellen), CombatVfxController:994, HarbourCrab, Rebirth, ScrapSprinter, SupplyDrop, Ti... | offen |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[MainHud]], [[UiTheme]]
