# Pruefung Paket 01 (Stil-Lock), Version 1, 25.12.2026
Bild: 01_stil_lock_v1.png (2048x2048). Beweisstufe B (Bild angesehen, Pixel gemessen, auf 128/64/32 px verkleinert). Noch NICHT freigegeben.

## Gemessen
- Hintergrund reines Magenta (254,2,253), kein Verlauf, nichts abgeschnitten. OK.
- Kein Text, keine Buchstaben, keine Emojis. OK (Muenze zeigt nur ein Zahnrad-Relief).
- Kontur dunkelnavy: Saege, Stiefel, Magnet, Zahnrad ca. 14 bis 15 px bei ca. 520 px Icon-Groesse = ca. 2,8 Prozent (verlangt waren 6 bis 8 Prozent). Beutel und Muenze haben eine braune/orange, deutlich duennere Kontur. => Konturdicke nicht einheitlich (Pruefpunkt 1 durchgefallen).
- Glanz: Saege, Stiefel, Muenze haben Glanzpunkt, Magnet kleine Lichtkante, Beutel und Zahnrad fast keinen (Pruefpunkt 2 teilweise).
- Schatten: harter Versatzschatten vorhanden, aber violett (Magenta durchscheinend) und nach links unten statt gerade nach unten; beim Freistellen bleibt ein violetter Saum (Pruefpunkt 5 teilweise).
- Groesse: Icons zwischen 518 und 640 px Kantenlaenge, Muenze groesser als Magnet.
- 32 px: alle sechs erkennbar (Saege, Beutel, Stiefel, Magnet, Muenze, Zahnrad). OK.
- Originalitaet: eigene Formen, Fluegel am Stiefel ist ein eigener Einfall. OK.

## Urteil
Deutlich plastischer als das heutige Kit (Material, Facetten, Glanzpunkte). Als Gesetz noch zu ungleich bei Kontur und Glanz. Empfehlung: einmal nachbessern (Prompt unten), dann freigeben.

## Nachbesserungsprompt (an denselben Gemini-Chat, Bild bleibt angehaengt)
```text
Keep the same 6 icons, same shapes, same colors, same grid, same pure magenta background. Redraw the full image with these fixes only:
1. ONE outline weight for all six icons: very dark navy #0E111E (also on the bag, boot and coin, NOT brown or orange), exactly the same thickness on every icon, about 6 percent of the icon width (clearly thicker than now).
2. Every icon gets exactly one white diagonal gloss streak in the upper-left plus one small white glint dot. The bag and the gear currently lack the gloss.
3. The drop shadow must be a hard, flat, dark navy (#0E111E at 55 percent) copy of the silhouette offset straight DOWN by about 5 percent of the icon height, with no sideways offset and no purple tint.
4. All six icons the same visual size (about 70 percent of the cell), centered in equal cells, equal margins to the image edges.
5. Still no text, no letters, no numbers. Keep the background pure magenta #FF00FF.
After the image, write the outline thickness in pixels you used.
```

---
# Version 2 (01_stil_lock_v2.png), geprueft 25.12.2026, Beweisstufe B
Gemessen: alle sechs Konturen jetzt dunkelnavy und gleich dick: 14 bis 16 px bei 460 bis 580 px Icon-Groesse = 2,6 bis 3,0 Prozent. Hintergrund (255,1,251) bis (254,2,253), kein Text, nichts abgeschnitten, bei 32 px alle erkennbar.
Behoben: Konturfarbe und Konturdicke einheitlich (Beutel und Muenze jetzt dunkelnavy), Muenze nicht mehr zu gross.
Weiter offen: Schatten immer noch violett und nach links unten versetzt; Beutel hat nur schwachen Glanz, Zahnrad nur eine leichte Diagonale; Groessen noch leicht verschieden (Magnet kleiner).
Entscheid fuer das Gesetz: Die gemessene Kontur von etwa 3 Prozent wird Gesetz (der Prompt hatte 6 bis 8 Prozent verlangt, das hat Gemini nie getroffen, 3 Prozent wirkt aber ebenfalls kraeftig). Der Gemini-Schatten entfaellt ganz: ab Paket 02 steht im Prompt "kein Schatten", ich zeichne den harten Schatten selbst im Spiel. Alle 20 Paket-Dateien wurden danach neu erzeugt (Kontur 3 Prozent, kein Schatten, Stil-Lock-Pfad = 01_stil_lock_v2.png).
Status: Empfehlung "freigeben", wartet auf Dein Ja.

---
Freigabe: Paket 01 v2 ist vom Nutzer am 25.12.2026 als Stil-Lock freigegeben (Satz "Ja, v2 ist freigegeben").
