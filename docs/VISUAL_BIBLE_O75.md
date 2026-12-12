# Visual Bible O75: Bright Scrapyard Neon

## Leitsatz
Heller, bunter Schrottplatz unter blauem Himmel. Riesige Roboter mit leuchtend roten Schwachpunkten. UI wie Spielzeug: dick, knallig, sofort lesbar.

## Welt-Palette (Startwerte, werden im Studio kalibriert)
| Zone | Signatur | Akzent | Silhouette |
|---|---|---|---|
| Hub | `#1EC8FF` Cyan | `#FFD23F` | Bögen und Plattformen |
| Rust Canyon | `#FF8A1F` Orange | `#FFD9A0` | waagerechte Träger |
| Molten Foundry | `#FF2E55` Rot-Pink | `#FFF2C0` Weißglut | Schornsteine |
| Reactor Core | `#7B3DFF` Violett | `#38E8FF` | Ringe |
| Abyssal Graveyard | `#B6F02A` Gelbgrün | `#3A1F5C` | Rippenbögen |
| Boden/Neutral | `#5FCB4A` Gras, `#C9965B` Erde | | |
| Himmel | `#2FA8FF` nach `#BDE8FF` | | |

Regel: pro Blickwinkel eine dominante Signaturfarbe. **Rot gehört den Schwachpunkten und Gefahren.**

## Titan
- Panzerung cremeweiß `#EDE8DA`, Zweitfarbe Oliv `#7E9A4E`, Gelenke dunkelgrau `#3B3F4A`.
- Ein großes rotes Auge/Visier und ein Brustkern `#FF3B30`; beide reagieren auf Treffer und Phasen.
- Dunkle Kontur: invertierte Hülle am Mesh (Blender). `Highlight` nur sparsam, die Anzahl ist begrenzt.
- Klare Plattenteilung, weil Platten abgerissen werden. Keine Rauschtexturen.

## UI
| Regel | Wert |
|---|---|
| Kontur | 3 px, `#141824`, an jedem Element |
| Lippe | 5 px dunklere Variante der Füllfarbe unten; beim Drücken auf 1 px |
| Ecken | 14 px Panels, 12 px Buttons |
| Füllung | vertikaler Verlauf hell nach dunkel plus Glanzstreifen oben |
| Schrift | Fredoka One (Titel, Buttons), Gotham (Fließtext); Titel mit dunklem `UIStroke` |
| Größen | Text mindestens 11 px, Touch-Ziele mindestens 44 px |
| Farbsinn | Grün kaufen/start, Blau Info, Orange Optionen, Rot schließen/Gefahr, Violett Premium, Gold Belohnung |
| Panels | dunkles Navy `#1C2340`, damit die bunten Elemente tragen |
| Badges | NEU, BELIEBT, BESTER DEAL als Schild, nicht als Fließtext |
| Animation | Eingang 0,9 nach 1,0 mit Überschwingen, 0,2 s; ReducedMotion blendet nur ein |

## HUD-Budget (Phone zuerst)
- Oben Mitte höchstens **2** Elemente (Boss-Leiste und eine Meldung). Alles andere läuft durch eine Warteschlange.
- Links höchstens 4 Navigationsknöpfe plus "Mehr".
- Keine Tastaturhinweise auf Touch-Geräten (`PreferredInput`).

## Icons
Runder Ring in Signaturfarbe (Verlauf), innen dunkler Ton derselben Farbe, ein Motiv, 2 Glanzpunkte, gleiche Strichstärke. Motive aus der Spielwelt. Ein Satz, ein Durchgang, als Vektor.

## VFX
Vier weiße Schichten (Glow, Rand, Mitte, heißer Kern), im Spiel eingefärbt. Pools höchstens 24.

## Thumbnail-Regeln
- Ein großes Objekt (Titan-Gesicht oder abreißende Platte), Spieler von hinten im Vordergrund.
- Heller Himmel, maximal 3 Hauptfarben, Figuren mit Kontur.
- Höchstens ein Zusatz: `+100`-Zahlen **oder** Pfeil **oder** Prompt-Knopf. Kein Fließtext.
- Lesbar bei 256×144.
- Nur echte Spiel-Assets; Effekte dürfen nachbearbeitet werden.
- Nichts zeigen, was es im Spiel nicht gibt.

| Variante | Motiv |
|---|---|
| A "Abriss" | Spieler reißt leuchtende Platte vom Titan-Arm, `+500` |
| B "Auge" | riesiges Titan-Gesicht, winziger Spieler |
| C "Katapult" | Spieler fliegt im Bogen auf den Titan zu |
| D "Zielen" | Ich-Perspektive, Cannon auf den Brustkern |
| E "Beute" | Berg bunter Kerne, Drohne trägt mit |

## Verbotsliste
Rohausgaben von Bildgeneratoren, verzerrter Text, Glow-Kugeln als Hintergrund, graue Flächen ohne Funktion, Elemente ohne Kontur, gemischte Icon-Stile, mehr als eine Meldung gleichzeitig, fremde Marken, Figuren oder Kaufpakete ohne Lizenz.

## Quellenlage
Die Referenzbilder dienen nur für Struktur und Stimmung. Die Kacheln aus "Recommended For You" sind eine persönliche Empfehlungsliste, keine belegte Rangliste.
