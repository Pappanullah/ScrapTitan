# O76 Status

## Jetzt
- **Paket:** P1 fertig bis auf Handy-Prüfung. P0 offen: 7 von 8 Vorher-Bildern fehlen.
- **Nächster Schritt:** Studio-Fenster wiederherstellen lassen, dann Kameras 2–8 aufnehmen, dann P2 (Himmel und Licht).

## So sehe ich die Welt
- Gerätesimulator 1366×768 setzen (Edit-Modus), Play starten, `screen_capture` **ohne** Kamera-Koordinaten.
- Mit Kamera-Koordinaten bleibt das Bild schwarz. Kamera deshalb per Client-Skript setzen.
- Bei minimiertem Studio-Fenster ist die 3D-Ansicht meist schwarz (HUD bleibt sichtbar).

## 8 Prüfkameras (Position -> Blickpunkt)
| Nr | Ort | Position | Blick | Vorher-Bild |
|---|---|---|---|---|
| 1 | Spawn (normale Spielerkamera am Dock) | Spielerkamera | | `o76/vorher_kamera1_spawn.jpg` |
| 2 | Hub von oben | 0, 330, 1 | 0, 0, 0 | fehlt |
| 3 | Hub Augenhöhe | 0, 24, 112 | 0, 20, 0 | fehlt |
| 4 | Titan nah | 26, 18, 34 | 0, 15, 0 | fehlt |
| 5 | Titan fern | 95, 45, 95 | 0, 12, 0 | fehlt |
| 6 | Verkauf | 116, 30, 24 | 132, 19, 4 | fehlt |
| 7 | Arena-Rand | -70, 24, 0 | 0, 6, 0 | fehlt |
| 8 | Horizont | 0, 90, -150 | 0, 80, -600 | fehlt |

## Erledigt
| Was | Beleg |
|---|---|
| Start-HUD (Geld, Tasche, Zahnrad, Shop, Mehr, Schneiden) | `o76/p1_hud_mehr.jpg`, Commit 290ebf5 |
| Störsysteme per `FeatureFlags` aus | Commit 290ebf5 |
| Bugs B1–B5 | Commit 290ebf5; B1/B4 nur per Code geprüft |
| Tests | Gate EXIT 0, 25/25, 36 Smoke-Flags `res=true` |

## Offen / kaputt
Siehe `O76_MAENGEL.md`.

## Entscheidungen
- Alte HUD-Teile werden in einen unsichtbaren Container verschoben statt gelöscht: ein Schalter (`NEW_HUD`) bringt alles zurück.
- Auf Touch liegen Shop/Mehr oben links statt unten links: unten links sitzt der Bewegungs-Stick.
- Ohne Mutatoren trägt der Titan einen neutralen Eintrag: kein Bonus, keine Leiste.
- Ein ausgelöster Kern-Alarm endet nach 30 s, falls er wieder eingeschaltet wird: keine Dauer-Alarme.

## Abnahme durch dich
1. Studio-Fenster groß machen, **Play** drücken.
2. Oben links: nur Geld und Tasche?
3. Unten links **Mehr**, dann **Aufgaben** anklicken: geht ein Fenster auf?
4. **Shop** öffnen und mit **X** schließen.
5. Zum Titan laufen und **E** halten: kommt eine rote Fehlermeldung?
