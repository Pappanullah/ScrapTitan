# Pruefung Paket 16 (Effekte), Version 1, 25.12.2026
Bild: 16_effekte_1_v1.png (2048x2048). Beweisstufe B (angesehen, Pixel gemessen, Teile gezaehlt).
Hinweis: Die Datei lag schon im Ordner, bevor Du "Paket 16 ist da" gesagt hast.

## Gemessen und gesehen
- Hintergrund Magenta, aber die Ecken weichen leicht ab: (255,1,253), (250,8,254), (255,9,254). Kein Schatten, kein Text, nichts abgeschnitten.
- Alle sechs Gruppen vorhanden, Raster 3x2:
  1. Strahlenfaecher (562x562): Gemessen 12 Strahlen (wie bestellt), Gold, rund. Kein Umriss.
  2. Funkelset: 4 Funkelsterne in 4 Groessen (360x340, 265x252, 188x182, 144x138), weiss mit goldenem Rand und Navy-Kontur. Wie bestellt.
  3. Muenzenfeuerwerk: 7 Muenzen (wie bestellt) mit Zahnrad-Relief und Navy-Kontur, dazu 5 goldene Spritzstriche ohne Kontur. Die Muenze passt zur Lock-Muenze (Zahnrad).
  4. Konfetti: 23 Teile (bestellt ca. 20), Rechtecke, Kreise, kleine Sterne in Orange, Gruen, Blau, Lila, Gold, Rosa, mit Navy-Kontur.
  5. Leuchtring (544x544): zwei goldene Ringe ineinander mit Navy-Kontur, Mitte leer.
  6. Dampfwolke (546x550): weiss-blaue Wolke mit Navy-Kontur und Glanz.

## Maengel
1. Strahlenfaecher: Innen laufen die Strahlen in einen rosa Schimmer aus, der mit dem Magenta verschmilzt. Ca. 11 Prozent der Pixel im Faecher sind Mischfarben (weder Gold noch Magenta). Freistellen ohne rosa Rand ist nicht moeglich. Muss im Nachbau neu gezeichnet werden (Figma, goldener Verlauf mit Transparenz).
2. Leuchtring ist kein Leuchten: bestellt war ein harter, gestufter Schein zum Markieren eines gewaehlten Feldes. Geliefert sind zwei feste goldene Rahmenringe (wie ein Schmuckrahmen). Als Auswahlmarkierung zu schwer und deckend, ausserdem mit Kerben links, rechts, oben, unten. Im Roblox-Nachbau besser UIStroke plus Verlauf mit Transparenz.
3. Dampfwolke: bestellt waren 3 getrennte Wolken uebereinander, geliefert ist eine einzige verschmolzene Wolke aus drei Teilen. Fuer eine Animation (einzeln aufsteigen) nicht zerlegbar.
4. Spritzstriche der Muenzen und Rand der Funkelsterne sind unterschiedlich konturiert (Striche ohne, Muenzen und Sterne mit Kontur). Fuer Partikel egal, fuer Stil-Einheit besser alle gleich.
5. Magenta-Ecken weichen leicht ab (bis (250,8,254)); beim Freistellen mit Toleranz arbeiten.
6. Effekte sind als Bilder fest: Farbe, Anzahl und Groesse lassen sich im Spiel nicht aendern. Fuer Konfetti, Funken und Muenzen sollte Roblox ParticleEmitter mit einzelnen Teilen benutzt werden, nicht diese Blaetter.

## Urteil
Funkelsterne, Muenzen, Konfetti und Wolke sind als Einzelteile brauchbar (zerlegen, in Roblox als ParticleEmitter-Bilder). Strahlenfaecher und Leuchtring muessen im Nachbau neu gebaut werden. Empfehlung: freigeben, Faecher und Ring selbst bauen; Einzelteile (Stern, Muenze, 5 Konfetti-Formen, Wolke) werden ausgeschnitten.

Freigabe: Paket 16 vom Nutzer am 25.12.2026 freigegeben (Strahlenfaecher und Leuchtring baut Claude selbst, Einzelteile werden ausgeschnitten). Nachbau: Partikel als einzelne Teile (ParticleEmitter), Auswahlring als UIStroke mit Verlauf.
