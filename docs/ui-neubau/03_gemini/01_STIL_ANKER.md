# 01 Master-Prompt (Stil-Anker)
**Zweck:** legt den Stil für das ganze Paket fest. Einmal am Anfang des Chats abschicken.
**Hochladen:** zuerst die Referenzbilder (siehe 03).

## Master-Prompt (kopieren)
```
You will create game UI art for a children's scrapyard game. Memorize the following style and apply it to every later request in this chat without exceptions.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
Use the attached reference sheet ONLY for rendering quality, proportions and layering logic. Do not copy any shapes, characters, logos or text from it. Keep identical line weight, identical palette, identical light direction from top-left and identical corner radius ratio across all outputs.
Confirm with the single word READY and a list of the 12 palette colors. Do not generate images yet.
```

## Der feste Satz, der in JEDEN Einzel-Prompt kopiert wird
```
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
```

## Messwerte, auf die Gemini sich beziehen soll (aus der UI-Bibel)
- Kontur dunkel #0E111E, 6 px bei 512 px Kantenlänge (ca. 1,2 %).
- Innenglanz 2 px weiß 35 % oben.
- Eckenradius ca. 14 % der kürzeren Seite.
- Licht von oben links, dunkle Lippe unten 4 % der Höhe.
- 4 Schichten je Rahmen: Außenkontur, Farbrand, helle Innenkante, Glanz.
