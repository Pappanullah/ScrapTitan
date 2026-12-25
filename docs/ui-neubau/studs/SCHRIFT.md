# SCHRIFT (Stand 25.12.2026, Beweis C: gemessen, aber an weichem Bild)

Messung: [werkzeuge/schrift_vergleich.py](werkzeuge/schrift_vergleich.py), Ergebnis [werkzeuge/schrift_vergleich.json](werkzeuge/schrift_vergleich.json). Mass: IoU (Deckungsgleichheit) der weissen Buchstabenflaeche gegen drei Titeltexte aus deinen eigenen Vorlagen (Store, Home, Daily Rewards). Je hoeher, desto aehnlicher (1,0 = gleich).

| Schrift (Lizenz) | IoU Store | IoU Home | IoU Daily Rewards | Mittel |
|---|---|---|---|---|
| Paytone One (SIL OFL) | 0,618 | 0,553 | 0,326 | 0,499 |
| Lilita One (SIL OFL) | 0,573 | 0,515 | 0,403 | 0,497 |
| Titan One (SIL OFL) | 0,535 | 0,471 | 0,314 | 0,440 |
| Bangers (SIL OFL) | 0,344 | 0,307 | 0,200 | 0,284 |

Aussage: Paytone One und Lilita One liegen gleichauf (Unterschied 0,002 ist Rauschen). Die Zahlen sind niedrig, weil die Vorlage 400x200 hochgerechnet und weich ist und weil die Kontur mitgezaehlt wird. Das Mass trennt nur "nah" von "fern" (Bangers fern).

## Entscheidung
1. **Laufzeit im Spiel: Roblox-Schrift FredokaOne (Enum.Font.FredokaOne) fuer Titel, Zahlen und Knoepfe; GothamBold fuer Kleintext ab 14 px.** Grund: Sie ist in Roblox eingebaut, braucht keinen Upload (Upload nur nach "Upload jetzt"), keine Lizenzfrage, und steht schon in 28 Stellen im Code. Sie gehoert zur selben Familie (dicke, runde Blockschrift) wie die gemessenen Kandidaten. Ihre Abweichung zur Vorlage ist NICHT gemessen, weil die Schriftdatei hier nicht vorliegt: **unbekannt**, Ort Studio-Foto, wird nach Welle 1 gemessen.
2. **Gemini-Bilder: kein Text im Bild.** Schrift entsteht nur im Spiel. Die Ergebnisse oben gelten, falls Titel als Bild gebraucht werden: dann Paytone One oder Lilita One (frei, SIL OFL).
3. Aussehen: Weiss (#FFFFFF), Kontur #14100C, 3 px bei Titeln, 2 px bei Text bis 22 px, Schlagschatten (0,2). Zahlen und Preise: Gelb #FFD23F oder Weiss.
