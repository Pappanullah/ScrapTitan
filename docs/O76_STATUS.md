# O76 Status

## Jetzt
- **Paket:** P3 im Kern fertig (Insel, Verkauf, 4 Stationen, Katapult). Offen aus P3: ferne gesperrte Inseln, Docks neu gestalten.
- **Nächster Schritt:** P4 (Titan und Kernschleife): Schneide-Knopf halten, Teile fallen sichtbar, Magnet, Rucksack wächst, Titan greift mit Vorwarnung an.
- P1 offen: Prüfung auf echtem Handy.

## P3-Plan (aus den Entwürfen)
- Runde Insel, Radius ca. 170 Studs, Geländer, Wolken darunter. Titan bei 0, Verkauf bei 75, Spawn bei 100.
- 5 Stationen: Verkauf, Schmiede, Drohnen, Sammlung, Freunde. Dazu ein Katapult, keine Kanone.
- Ein gemeinsamer Verkaufstrichter. Docks auf einem tieferen Außenring.
- Ferne Inseln zeigen gesperrte Zonen.
- Shop: 4 große Upgrade-Karten, Robux in eigenem Reiter.

## So sehe ich die Welt
- Gerätesimulator 1366×768 setzen (Edit-Modus), Play starten, `screen_capture` **ohne** Kamera-Koordinaten.
- Mit Kamera-Koordinaten bleibt das Bild schwarz. Kamera deshalb per Client-Skript setzen.
- Bei minimiertem Studio-Fenster ist die 3D-Ansicht meist schwarz (HUD bleibt sichtbar).

## 8 Prüfkameras (Position -> Blickpunkt)
| Nr | Ort | Position | Blick | Vorher-Bild |
|---|---|---|---|---|
| 1 | Spawn (normale Spielerkamera am Dock) | Spielerkamera | | `o76/vorher_kamera1_spawn.jpg` |
| 2 | Hub von oben | 0, 330, 1 | 0, 0, 0 | `o76/vorher_kamera2.jpg` |
| 3 | Hub Augenhöhe | 0, 24, 112 | 0, 20, 0 | `o76/vorher_kamera3.jpg` |
| 4 | Titan nah | 26, 18, 34 | 0, 15, 0 | `o76/vorher_kamera4.jpg` |
| 5 | Titan fern | 95, 45, 95 | 0, 12, 0 | `o76/vorher_kamera5.jpg` |
| 6 | Verkauf | 116, 30, 24 | 132, 19, 4 | `o76/vorher_kamera6.jpg` |
| 7 | Arena-Rand | -70, 24, 0 | 0, 6, 0 | `o76/vorher_kamera7.jpg` |
| 8 | Horizont | 0, 90, -150 | 0, 80, -600 | `o76/vorher_kamera8.jpg` |

## Erledigt
| Was | Beleg |
|---|---|
| P3.2: Schmiede, Drohnen, Sammlung, Freunde, Katapult | `o76/p3_stationen_*.jpg`; Shop, Sammelbuch, Drohnen-Fenster öffnen; Katapult fliegt und landet; Gate 25/25, 36 Smoke-Flags |
| P3.1: Insel, ein Verkaufstrichter, Start mit Blick auf den Titan | `o76/p3_spawn.jpg`, `o76/p3_oben.jpg`; Testteil verkauft (+100 $), Gate 25/25, 36 Smoke-Flags |
| Anleitung zeigt auf den echten Titan (vorher auf ein Gerät am Dock) | im Spiel: 100 m |
| Start-HUD (Geld, Tasche, Zahnrad, Shop, Mehr, Schneiden) | `o76/p1_hud_mehr.jpg`, Commit 290ebf5 |
| Störsysteme per `FeatureFlags` aus | Commit 290ebf5 |
| Bugs B1–B5 | Commit 290ebf5; B1/B4 nur per Code geprüft |
| Tests | Gate EXIT 0, 25/25, 36 Smoke-Flags `res=true` |
| P2: Mittagslicht, neuer Himmel, ruhige Farben, Titan hell | `o76/p2_vergleich.jpg`, `o76/p2_kamera1-8.jpg` |
| P2: aktive Lichter 163 -> 5, Neon-Teile 1271 -> 996 | im Spiel gezählt |
| P2: Teile-Schilder am Titan erst nach dem ersten Treffer | im Spiel: beim Start kein Schild |

## Offen / kaputt
Siehe `O76_MAENGEL.md`.

## Entscheidungen
- Stations-Knöpfe entstehen nur auf dem Gerät des Spielers und öffnen nur Fenster: kein Server-Auslöser, deshalb keine `SecurityAudit`-Prüfung nötig. Das Katapult läuft über die geprüfte Server-Logik.
- Stationen öffnen mit F, weil E der Schneide-Knopf ist.
- Katapult ist sofort nutzbar; die Freischaltung nach dem ersten Titan kommt in P7.
- Die alte Welt wird nur unsichtbar geschaltet, weil Services und Tests ihre Objekte noch suchen. Sie kostet weiter Leistung, bis sie abgelöst ist.
- Reisen in alte Zonen ist auf der Insel gesperrt, sonst fiele man ins Leere.
- Alle Zonen haben jetzt dasselbe Tageslicht: die Zonen-Färbung machte alles cyan und rosa.
- Die fast schwarze Basalt-Textur ist durch die normale ersetzt: Felswände sahen aus wie Löcher.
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
