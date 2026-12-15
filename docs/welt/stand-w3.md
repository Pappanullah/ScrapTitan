# Welle 3: Bosse (15.12.2026)
3 Bosse mit je 3 Phasen (`BossConfig.luau`, Verhalten in `BossService.luau`, Leiste in `BossBarController.luau`).
Jede Arena ist eine eigene Plattform hinter ihrer Insel, hin und zurueck ueber Plaetze ("ZUM BOSS").

| Boss | Ort | Leben | Belohnung / erster Sieg | Phasen |
|---|---|---|---|---|
| Tiefen-Krake | Schrotthafen | 9000 | $500 / +$2000 | Tentakel, Tintenregen, Sturmflut |
| Uhrwerk-Sphinx | Wueste | 18000 | $900 / +$4000 | Zeiger, Uhrwerk (Helfer), Mitternacht |
| Moor-Mutter | Suempfe | 30000 | $1800 / +$8000 | Schlamm, Brut (Helfer), Gift-Zorn |

Jeder Sieg macht den Boss bis Server-Neustart eine Stufe schwerer (max. 5). Mehr Spieler: mehr Leben.

| Geprueft | Stufe |
|---|---|
| Sphinx: aufsteigen, mit "CUT" getroffen, alle 3 Phasen, Helfer, Regen, Welle, Sieg, Bonus, Beute | B (PC), Phasenwechsel und Todesstoss per Dev-Konsole (C) |
| Alle 6 Plaetze hin und zurueck zu Fuss | B (Ausgangsort gesetzt, C) |
| Krake und Moor-Mutter erscheinen mit Leiste | B (Bild) |
| Krake und Moor-Mutter durch alle Phasen, Sprung ueber die Welle, zwei Spieler, Arena verlassen | NICHT geprueft |
| Bildrate Handy | NICHT messbar: Studio lief ueberall mit 12-13 Bildern, auch an der alten Anlegestelle |

## Gegner aus Welle 2, nachgeprueft
Sturmlauf (Fehler gefunden und behoben: Staubwirbel griff nie an), Sprung, Spucke, Giftkreis, Lauerer,
Heilung, Diebstahl und Rueckgabe: im laufenden Spiel ausgeloest, Gegner per Konsole erzeugt (C).
