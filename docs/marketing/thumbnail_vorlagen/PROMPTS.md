# Scrap Titan – Thumbnail mit Gemini

## So geht es (genau in dieser Reihenfolge)

1. Neuen Chat in Gemini öffnen. Falls es eine Auswahl gibt, den stärksten Bild-Modus nehmen.
2. **Alle 7 Bilder** aus diesem Ordner hochladen, in der Reihenfolge 1 bis 7.
3. **Prompt A** einfügen und abschicken. Gemini beschreibt nur, es malt noch nicht.
4. Stimmt die Beschreibung? Dann **Prompt B** abschicken. Das ist das Thumbnail.
5. **Prompt C** abschicken. Gemini kritisiert sein eigenes Bild und malt es besser.
6. Fehlt noch etwas, **einen** Satz aus Teil D schicken. Immer nur eine Änderung pro Nachricht.

Wird ein Bild immer schlechter: neuen Chat öffnen und bei Schritt 2 anfangen.

---

## Prompt A – Gemini soll zuerst hinschauen

```
I am attaching 7 reference images from my original Roblox game "Scrap Titan".
Images 1-3 show the boss monster from front, three-quarter and side.
Images 4-6 show the player character with its saw and backpack from front, side and back.
Image 7 shows the game world (ignore the signs and any text in it).

Do NOT generate an image yet. First study the references and write a short
"character sheet": for the monster, the hero, the saw and the world, list the exact
shapes, parts and colors that must never change. Then wait for my next message.
```

---

## Prompt B – Das Haupt-Thumbnail

```
Now create the key art thumbnail for this game. 16:9, landscape, 1920x1080.
You are a senior key art illustrator for a top animated movie studio. This image has one
job: to make a 10-year-old scrolling on a small phone stop and tap.

=== THE STORY IN ONE FRAME ===
A tiny, fearless kid leaps through the air and saws an arm off a colossal rusty robot
octopus. The monster did not expect this. It is the exact split second where the blade
goes through.

=== THE MONSTER (must match images 1-3) ===
- A giant round head like an old diving helmet, built from separate riveted metal plates
  in burnt orange and rust red, with a few mustard yellow replacement plates.
- Two huge white eyes set in round brass porthole rings, with heavy riveted metal
  eyebrows. Expression: shocked and furious at the same time. Funny, not frightening.
- A small chimney pipe and a red valve wheel on top, gear wheels on the sides like ears.
- A collar with yellow and dark navy blocks, and on the belly a round grinder mouth ringed
  with white metal teeth.
- Thick segmented tentacle arms with dark navy ball joints, suction nozzles and hanging
  chains.

=== THE HERO (gear must match images 4-6) ===
- Blocky Roblox-style kid, warm natural skin tone, big excited grin, wide eyes.
- Orange safety helmet with a headlamp.
- Bright blue trousers and boots, turquoise shirt.
- Black backpack on a dark frame with two light blue posts topped with orange knobs.
- THE SAW: a large star-shaped white circular blade with a yellow hub, on a silver shaft,
  with a chunky yellow and red motor block. Held firmly with BOTH hands.

=== COMPOSITION ===
- Camera low, looking up, wide-angle lens. Huge scale difference.
- Monster: fills the right two thirds, so big that its chimney and one arm break out of
  the frame. It leans toward the hero.
- Hero: lower left third, large in frame (about 45% of image height), mid-leap, body
  stretched in a strong action pose, face turned enough that we see the grin.
- Cut point: saw meets tentacle close to the image center. It is the brightest spot of the
  whole picture: a white-hot core, a fan of thick orange sparks.
- The severed claw tumbles toward the camera in the lower right, slightly motion blurred,
  followed by 5 to 8 big gears and bolts and a few large gold coins with a dollar sign.
- One unbroken diagonal leads the eye: hero's feet, hero, saw, cut point, monster's eyes.
- Keep the top left corner as calm open sky for a title I will add later.
- Keep important content away from the outer 6% of the frame.

=== DEPTH IN THREE LAYERS ===
1. Foreground: flying claw and two large bolts, soft motion blur.
2. Middle: hero, saw, cut point, monster. Razor sharp.
3. Background: far away, softer and paler, with atmospheric haze: turquoise sea, a
   floating island with stepped green hills, a small colorful ferris wheel, a red and
   white lighthouse, round fluffy clouds.

=== LIGHT ===
- Warm golden key light from the upper right.
- Cool blue fill in the shadows.
- A crisp warm rim light around the hero and around the monster's head so both cut out
  clearly from the sky.
- Sparks throw warm light onto the hero's face and helmet.
- Soft contact shadows, real ambient occlusion in the gaps between the metal plates.

=== COLOR ===
- Monster: orange, rust red, mustard yellow, dark navy joints.
- Sky and sea: saturated turquoise and blue, the opposite of the orange, for maximum pop.
- Hero: clean blue and turquoise with the orange helmet, separated from the sky by the
  rim light and a darker monster arm behind them.
- Pure white only at the cut point and in the eye highlights.

=== RENDER STYLE ===
A premium 3D animated movie made out of toys: chunky readable shapes, gently beveled
edges, glossy painted plastic on the hero, painted metal with fine scratches, chipped
edges and rivets on the monster. Physically believable materials, global illumination,
high detail on the hero, the saw and the eyes, simpler shapes everywhere else.

=== HARD RULES ===
- No text, letters, numbers, logo, user interface, frame or watermark. The only symbol
  allowed is the dollar sign on the coins.
- Exactly one hero, one monster, one saw.
- Every tentacle is visibly connected to the body or is the one freshly cut piece.
- Correct hands: both wrap around the saw handle.
- No hundreds of tiny particles, no lens flares, no neon purple haze, no plastic-smooth
  blurry textures, no random extra machines, nothing melting into something else.
```

---

## Prompt C – Gemini soll sich selbst zerreißen

```
Act as a brutally honest art director who judges Roblox thumbnails. Look at your image and
check it at full size and shrunk to 160x90 pixels:
1. Can you tell in half a second who is doing what to whom?
2. Is the cut point really the brightest and first thing the eye sees?
3. Do hero and monster separate clearly from the background?
4. Does the monster still match images 1-3 and the gear images 4-6?
5. Any broken hands, fused objects, floating parts, gibberish or clutter?
List the 5 biggest weaknesses in one line each. Then generate a new version that fixes all
of them, keeping everything that already works.
```

---

## Teil D – Einzelne Nachbesserungen (immer nur eine)

| Problem | Diesen Satz schicken |
|---|---|
| Figur zu klein | `Keep everything identical, only make the hero 35% bigger.` |
| Zu voll | `Keep the composition. Remove half of the debris, sparks and background objects.` |
| Zu dunkel oder matt | `Brighter and more cheerful: lift the shadows, increase color saturation by 15%.` |
| Schnitt fällt nicht auf | `Make the cut point the brightest spot and darken the area around it slightly.` |
| Krake sieht falsch aus | `The monster is wrong. Rebuild its head and arms exactly as in images 1 and 2.` |
| Hände kaputt | `Redraw only the hands: two simple blocky hands gripping the saw handle.` |
| Wirkt nach KI | `Simplify surfaces, use clean hard edges and fewer, larger details. No smeared textures.` |
| Monster zu gruselig | `Make the monster look surprised and silly, not scary.` |
| Zu wenig Wucht | `More action: tilt the camera 8 degrees and stretch the hero's leap further.` |

---

## Teil E – Vier weitere Motive zum Testen

Erst Prompt A und B wie oben, dann eine dieser Nachrichten:

**E1 Gigant**
```
New version, same style and characters: camera behind the hero at knee height, the hero
small at bottom center with the saw on the shoulder, seen from behind. The monster towers
over the entire island and glares down with both eyes. Feeling: "I have to fight THAT?"
```

**E2 Gesicht**
```
New version, same style: extreme close-up. The monster's two giant shocked eyes fill the
upper half. In front, the hero's grinning face and the spinning saw, huge in frame.
Almost no background. Built to be readable on the smallest phone.
```

**E3 Beute**
```
New version, same style: the monster's arm has just burst apart. The hero stands in a
fountain of gears and gold coins, backpack overflowing, one fist in the air. The furious
monster looks on from behind.
```

**E4 Zu zweit**
```
New version, same style: two heroes with different helmet colors (orange and green) cut two
arms at the same time, one left and one right, the monster's surprised face between them.
```

---

## Teil F – Das quadratische Spiel-Symbol (512×512)

```
Square 1:1 game icon, same style and same characters. Only two big elements: the monster's
face with two huge white eyes in brass rings, filling the background, and in front of it
the white star-shaped saw blade with yellow hub slicing into a tentacle, with a few thick
sparks. Very strong contrast against turquoise, thick simple shapes, centered, nothing
important near the corners (they get rounded). Must be readable at 64x64 pixels.
No text.
```

---

## Teil G – Schriftzug selbst setzen (Canva)

1. Fertiges Bild in Canva öffnen, Größe 1920×1080.
2. Text **SCRAP TITAN**, zwei Zeilen, oben links, sehr dicke runde Schrift.
3. Farbe Gelb mit dickem dunkelblauem Rand und kleinem Schatten.
4. Höchstens ein Viertel der Bildbreite, Figur und Augen bleiben frei.
5. Als PNG speichern.

## Teil H – Kontrolle vor dem Hochladen

- [ ] Daumennagelgroß: Figur, Säge und Monster sofort erkennbar?
- [ ] Ein einziger Blickfang?
- [ ] Hände, Arme und Münzen ohne Fehler, keine Kauderwelsch-Schrift?
- [ ] Sieht die Krake aus wie im Spiel?
- [ ] Kein Name und kein Zeichen eines anderen Spiels?

Lade 2 bis 3 verschiedene Motive hoch (Creator Hub → dein Spiel → Thumbnails) und behalte
das, was am häufigsten angeklickt wird.
