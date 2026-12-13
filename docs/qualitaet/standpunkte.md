# Standpunkte, Fenster, Zustände

## Feste Kamerapunkte (Kamera → Blickziel, Studs)
Die Welt entsteht erst beim Spielstart; Bilder deshalb im laufenden Spiel.

| Nr. | Ort | Kamera | Blickziel |
|---|---|---|---|
| S01 | Start, Blick nach vorn | 0, 12, 165 | 0, 8, 60 |
| S02 | Start, Blick zurück | 0, 12, 90 | 0, 6, 200 |
| S03 | Insel schräg von oben | 180, 170, 220 | 0, 0, 0 |
| S04 | Insel von oben | 0, 330, 20 | 0, 0, 0 |
| S05 | Titan nah | 55, 28, 65 | 0, 20, 0 |
| S06 | Titan von hinten | -45, 25, -75 | 0, 20, 0 |
| S07 | Team-Ziel und Vorplatz | -4, 8, 110 | -15, 4, 82 |
| S08 | Westseite | -210, 40, 30 | -120, 5, 0 |
| S09 | Ostseite | 210, 40, 30 | 120, 5, 0 |
| S10 | Schrotthafen Übersicht | 120, 90, -400 | 0, 5, -520 |
| S11 | Schrotthafen am Boden | 0, 9, -435 | 0, 8, -520 |
| S12 | Gießerei Übersicht | 360, 90, -170 | 450, 10, -260 |
| S13 | Gießerei Schmelzplatz | 420, 10, -225 | 470, 14, -280 |

## Fenster
Start-Leiste und „MEHR“: MEHR, Shop, Täglich, Drohne, Sammlung, Aufgaben (mit Reitern), Einstellungen, Skills, Stil, Schnellreise.
Weitere Fenster im Code (Erreichbarkeit prüfen): Kisten-Rad, Aussehen, Tagesbelohnung, Drohnen-Fusion, Index, Aufgaben+Codes, Saisonpass, Einstellungen, Shop, Skillbaum, Handel (jeweils `src/client/ui/*Modal.luau`), Aufträge und Vorzeige-Fenster in `MainHud.luau`.

## Zustände je Fenster
leer · teilweise · voll (alles gekauft/gesammelt) · gesperrt · zu wenig Geld · Fehler/abgelehnt

## Geräteformate
667×375 (kleines Handy) · 844×390 (iPhone 13) · 932×430 · Tablet 1024×768 · 1920×1080 · 2560×1080
