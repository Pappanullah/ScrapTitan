# Nachbesserung 01 (Gemini)

Immer zuerst den Stil-Anker (`03_gemini/01_STIL_ANKER.md`) und den Negativ-Text (`02_NEGATIV.md`) anhaengen wie bei allen Runden. Hintergrund bleibt reines Magenta #FF00FF.

## A. Fehlendes Bild: Boss-Leiste (Nr. 79)
```
Game UI health bar frame for a boss, wide horizontal bar 1024x112 px proportions, riveted steel frame with gold end caps, thick dark outline, empty dark navy inside, a round emblem socket at the left end (empty circle, nothing inside), chunky toy-like mobile game style, flat colors, no text, no letters, no numbers, plain flat magenta #FF00FF background, nothing outside the bar.
```

## B. Hover-Knoepfe ohne rosa Leuchtring (17 Stueck)
Fehler: Der Hover-Zustand hat einen rosa Leuchtring um den Knopf, der mit dem Magenta-Hintergrund verschmilzt. Betrifft: Entsperren, Kontrollkaestchen, Minus, PfeilLinks, PfeilRechts, Pille, Plus, PremiumViolett, Radio, Rebirth, Rund, TabAktiv, TabInaktiv, UmschalterAn, UmschalterAus. Fuer jede Knopfart das ganze 5-Zustaende-Blatt neu mit diesem Zusatz:
```
Same button sheet as before, but the HOVER state must have NO outer glow, NO halo and NO pink or magenta rim. Show hover only as a brighter, lighter fill and a thin white inner highlight INSIDE the dark outline. Everything outside the outline must be pure flat magenta #FF00FF.
```

## C. Symbole ohne Zeichen im Bild (nur falls Du Fragezeichen/Ausrufezeichen/i im Bild NICHT willst)
Fuenf Symbole enthalten ein Zeichen (?, i, !). Bilder ohne Zeichen:
```
Icon "help": a round lifebuoy ring in blue and white with riveted metal edge, 128 px, chunky toy style, thick dark outline, no letters, no question mark, magenta #FF00FF background.
Icon "info": a round blue porthole window with a small glowing light bulb inside, no letters, no i, magenta #FF00FF background.
Icon "warning": a red triangle road sign with a small black skull-free flame inside, no exclamation mark, magenta #FF00FF background.
Icon "quest available": a golden round coin with a bright star in the middle, no exclamation mark, magenta #FF00FF background.
Icon "quest in progress": a silver round coin with a small hourglass in the middle, no question mark, magenta #FF00FF background.
```

## D. Rang-Abzeichen 8 und 9 (zu aehnlich bei 48 px)
Fehler: Stufe 8 und 9 unterscheiden sich nur durch einen Winkelbalken, bei 48 px nicht zu erkennen.
```
Rank badge set, shields in gold: level 8 = gold shield with small wings, level 9 = gold shield with wings and a red gem on top, level 10 = gold shield with wings, crown and two gems. Keep the same chunky style, thick dark outline, 128 px each, no numbers, magenta #FF00FF background.
```

## E. Balken-Bilder (Test im Spiel fehlgeschlagen, M-0423)
Problem: Bei 20 px Hoehe wirkt der leere Balken weisslich und die Fuellung geht verloren. Gebraucht werden: ein leerer Balken in dunklem Blau mit klarem hellem Rand, und je Farbe (Gruen, Amber, Cyan, Rot, Violett, Gelb) eine kraeftige Fuellung ohne eigenen Rand, volle Farbe, flach mit einem hellen Glanzstreifen oben. Beide Bilder 512 mal 64, Hintergrund Magenta #FF00FF, keine Buchstaben, keine Zahlen.
