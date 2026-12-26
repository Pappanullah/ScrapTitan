# Figma-Pruefstand Spielzeug-Stil

Datei: https://www.figma.com/design/dJPEn8nNO4yO2A3RLp5sJm (fileKey `dJPEn8nNO4yO2A3RLp5sJm`)

Alles aus Figma-Formen und eigenen SVG-Symbolen gebaut; kein Bild hochgeladen. Hintergrund ist ein Platzhalter.
Inhalt aus dem Code: Reiter aus `ShopWindow.luau`, Werte und Preise aus `Upgrades.luau` (Geldstand 500 ist ein Beispiel).
Schrift: Montserrat Black und Fredoka SemiBold als Ersatz, weil Figma kein Gotham hat; im Spiel GothamBlack und FredokaOne.

| Bild | Node | Stil |
|---|---|---|
| `figma/shop_pc_a.png` | 1:2 | A: Fenster flach #2A3170, helle Karten (Stilgesetzbuch) |
| `figma/shop_pc_b.png` | 1:137 | B: heller Rahmen, blaue Karten (wie Mockup) |
| `figma/shop_handy_b.png` | 1:272 | B auf 874x402, Knoepfe und Reiter 44 Punkte, Schrift ab 14 |

**Entscheidung 26.12.2026: Variante B** (heller Rahmen #4E59A6 nach #3A4286, blaue Karten). Damit ist M-1184/M-1189 festgelegt: zwei Fenstertoene.

## HUD (Stil B)

| Bild | Node | Groesse | belegte Flaeche |
|---|---|---|---|
| `figma/hud_pc.jpg` | 3:2 | 1920x1080 | 13 % |
| `figma/hud_pc_breit.jpg` | 3:136 | 1920x477 | 18 % |
| `figma/hud_handy.jpg` | 3:270 | 874x402 (2x) | 19 % |

In Figma durchsichtig gebaut, lokal ueber `docs/neubau-360/fotos/hud_szene_erkunden_sauber.jpg` gelegt (`hud_auf_foto.py`, nichts hochgeladen).
Gemessen in Figma: keine Ueberlappung, nichts ueber dem Rand, kleinste Schrift 14.
Nicht nachgebaut: Roblox-Leiste oben links, Stick, Sprungknopf, Lebensanzeige (Handy-Bild zeigt nur deren Platz).
Stand: wartet auf das Bild-Ja fuer das HUD; danach Pruefer-Runde und die uebrigen Fenster.
