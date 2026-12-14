# Andere Liga – Phase 1: Bestandsaufnahme (2026-12-14)

Ausgangsstand: Commit `e01ba6b`, Markierung `vor-andere-liga`, Arbeitszweig `andere-liga`.
Zurück geht es jederzeit mit dieser Markierung.

## Zahlen (vorher)

| Was | Wert | Beweis |
|---|---|---|
| Dateien im Git | 1205 (86 MB) | git ls-files |
| Luau-Dateien in src | 224 mit 103.159 Zeilen | gezählt |
| Ordner docs / assets / .git | 58 / 27 / 85 MB | du |
| Teile in der Welt | 6532 | B, Studio |
| GUI-Objekte | 1479 | B |
| Bildrate Studio-PC | 64 (früher gemessen ~40, schwankt) | B |
| HUD und Titan da nach | 0,8 s (nur Studio, sagt nichts über echte Ladezeit) | B |
| Netz empfangen | 48 KB/s beim Start | B |
| Speicher Handy | unbekannt (Studio-Zahlen enthalten Studio selbst) | offen |

Bilder: `vorher/` (19 Stück: Start PC, Handy klein und groß, Tablet, alle Gebiete, Fenster, Kampf).

## Nicht geprüft
Freunde-Knopf (in Studio nichts sichtbar), Ladebildschirm, Niederlage, Schnellreise-Fenster,
Starterpaket-Fenster, Sieg-Tafel im Moment des Sieges, echtes Handy, Ton.
Erste 5 Minuten: Werte aus Runde 016 (`docs/qualitaet/runden/runde-016.md`).

## Was auf den Bildern hässlich oder kaputt ist
1. Kampf: ein riesiger weißer Lichtbalken läuft quer über das ganze Bild (`pc_kampf`).
2. Gießerei: ein dünner schwarzer Strich ragt links ins Leere (`gebiet_giesserei`).
3. Boden am Start und am Titan überstrahlt gelb-weiß, Farben gehen verloren.
4. Gießerei wirkt leer und düster, der Boden ist ein Schachbrett.
5. Hafen: große graue Fläche, wirkt ausgestreut statt gebaut.
6. Handy: Geld-Karte, Shop, Mehr, Titan-Balken, Bonus, Kauf-Knopf und Stick füllen viel Bild (M-0299).
7. Fenster „Geschenk“ und „Optionen“: untere Hälfte leer.
8. Talente: 21 Punkte offen, nichts fordert dazu auf.
9. Stil-Fenster: nur Farbflächen, man sieht nicht, wie das Dock aussehen wird.
10. Sammlung: alle Teile-Symbole sehen gleich aus (nur zwei Formen, eine Farbe).
11. Der eigene Rucksack verdeckt auf Tablet und PC fast die ganze Figur.
12. Titan-Balken zeigt eine Uhrzeit ohne Erklärung (M-0390).
13. Alles ist gleich bunt und gleich hell: das Ziel sticht nicht heraus.

## Befunde der drei Prüf-Helfer (nachgerechnet, wo vermerkt)
- **Prüf-Haken nach Änderungen blockierte nie** (Code 1 statt 2). Nachgerechnet, repariert, getestet.
- Alte Fensterkörper hinter dem festen Schalter `NEW_HUD`: ca. 2950 Zeilen tot (nur Code gelesen).
- Alte Arena und Dienste, die nur an weggeräumten Objekten hängen: mehrere Tausend Zeilen,
  wahrscheinlich tot, aber verflochten – erst einzeln im Spiel prüfen.
- 3 tote Remotes: `PlaceCoreOnSocket`, `PickupScrap`, `TrophyShowcaseSync`.
- 5 eingebundene Wally-Pakete werden in `src` nicht benutzt.
- 27 FBX-Modelle ohne erkennbare Verwendung.
- docs/o76 und docs/o77 sind zusammen rund 50 MB Prüfbilder.
- CLAUDE.md und Handoff nennen alte Zahlen (126 Dateien, 14 Prüfungen; echt: 224 und 26).
- Zu weite Freigabe: `Bash(powershell *)` erlaubt praktisch jeden Befehl. Ändern darf nur der Nutzer.

Nichts davon ist gelöscht. Die Löschliste mit Belegen kommt in Phase 3.

## Eigene Fehler
- Der Prüf-Haken war seit seiner Einrichtung wirkungslos und niemand hat es bemerkt, ich auch nicht.
- Im Aufgaben-Stapel stehen über 10 ungeprüfte Punkte; die alte Sperre wurde nicht abgebaut.
