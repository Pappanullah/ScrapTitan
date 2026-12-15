# O76 Status

## Next-Level-Auftrag (12.12.2026)
- Analyse, VizzBees-Prompt, Werkzeuge: `docs/o76/next/`. Entwurf für zwei Fenster wurde im Chat gezeigt.
- Vorschaubild (VizzBees) und 3 Symbole: `docs/o76/p8/`. Wasserzeichen bleibt; erst veröffentlichen, wenn der Titan im Spiel so aussieht.
- **Paket A Titan: eingebaut** (`FeatureFlags.NEW_TITAN`, `TitanVisuals.luau`). Belege `docs/o76/next/titan_spiel_*.jpg`, 36/36 Kampftests.
- Offen A: Zusatzteile ab MK-II sind noch Kloetze; obere Ziel-Leiste verdeckt den Kopf; Farben im Spiel sehr hell (kommt mit Paket B Welt).
- **Paket B Welt: erste Runde** (gruene Insel, Sandplatz, Deko, kraeftigeres Licht, Ziel-Leiste unten, Schilder nur nah). Belege `docs/o76/next/welt_*.jpg`.
- Naechster Schritt: Paket C Schneiden und Beute, danach Paket D Fenster mit echten Schaltern (Entwurf wurde gezeigt).

## Jetzt
- **Paket:** P7 Fortschritt: Freischaltungen und allein schaffbare Aufgaben fertig.
- **Nächster Schritt:** P8 Außenwirkung: Vorschaubilder, Icon, Beschreibung der Spielseite (nichts veröffentlichen ohne OK).
- P1 offen: Prüfung auf echtem Handy. P3 offen: ferne gesperrte Inseln, Docks neu gestalten. P5 offen: Klang anhören.
- P6 Rest: Kisten-Fenster noch im alten Stil.
- P7 offen: Titan-Sieg und Besuch am zweiten Tag sind nur im Code geprüft, nicht durchgespielt.

## Muss der Besitzer selbst tun (Robux)
- Game-Pässe im Creator-Dashboard anlegen und die Nummern in `Monetization.luau` eintragen lassen. Solange alle 0 sind, zeigt der Shop keinen Robux-Reiter.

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
| P7: Menüs gehen nach und nach auf; Aufgaben allein schaffbar; Katapult erst nach dem ersten Titan | `o76/p7_mehr_gesperrt.jpg`; echter Verkauf 2→3, Station erst zu, dann offen; Gate 25/25, 36 Smoke-Flags |
| P6 Teil 3: Aufgaben, Geschenk, Stil, Skills neu; Geschenk geht nicht mehr von selbst auf, roter Punkt stattdessen | `o76/p6_aufgaben/geschenk/stil/skills_handy.jpg`; Geschenk abgeholt (+$150); Gate 25/25, 36 Smoke-Flags |
| P6 Teil 2: Mehr, Sammlung, Drohnen, Optionen neu; Fenster unter der Roblox-Leiste, Schliessen 51 px | `o76/p6_*_handy.jpg`; Reiter und Ton-Schalter geklickt; Gate 25/25, 36 Smoke-Flags |
| P6 Teil 1: neuer Shop, Magnet-Upgrade | `o76/p6_shop_handy.jpg` (844x390); Magnet und Stärke per Klick gekauft; Gate 25/25, 36 Smoke-Flags |
| P5: Münzflug, Sammel-Ton, ruhige Schwachstellen, kleine Drohne | `o76/p5_*.jpg`; Münzen im Spiel gesehen, Ton `snap.wav` je Teil gestartet; Gate 25/25, 36 Smoke-Flags |
| P4: Teile fallen, Magnet, bunter Rucksack, sanfter erster Titan, ehrliches Startgeld | `o76/p4_*.jpg`; Tasche voll nach 9 s, verkauft nach 16 s, $374; Halten mit Maus 4 s schneidet mehrere Teile; Gate 25/25, 36 Smoke-Flags |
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
- Freischaltungen: Mehr 1. Verkauf, Aufgaben 2, Drohnen 3, Stil 5, Katapult und Skills 1. Titan, Sammlung seltenes Teil oder 8 Verkäufe, Geschenk 2. Besuchstag. Es gibt keine Spieler-Stufe, deshalb zählen Verkäufe statt "Level".
- Gesperrtes bleibt sichtbar und sagt, was fehlt.
- Neue Zähler `salesCount`, `titanCount`, `visitCount`; `SCHEMA_VERSION` bleibt 6. Alte Spielstände mit Fortschritt bekommen alles offen.
- Shop zeigt nur Stärke, Tasche, Tempo, Magnet. Kern-Fusion, Geschenke und Gadgets sind dort raus; der Schild-Wert bleibt im Spielstand.
- Magnet-Stufe erhöht Reichweite (16 bis 46) und Flugtempo. Neues Feld `MagnetRadius`, `SCHEMA_VERSION` bleibt 6.
- Robux-Reiter erscheint erst mit echten Pass-Nummern. Der Pass "Riesen-Magnet" wirkt jetzt (+18 Reichweite).
- Magnet hat feste Reichweite (16, eigene Schnitte 45, Drohnenstufe +1,5). Eine eigene Magnet-Karte im Shop kommt mit den Fenstern (P6).
- Überhitzen und Overdrive-Taste sind im neuen Spiel aus: Knopf halten genügt.
- Versorgungs-Abwürfe sind aus. Der erste Titan eines Servers ist immer der kleinste, der zweite der nächste.
- Titan Stufe 1 macht halben Schaden und greift halb so oft an, Stufe 2 drei Viertel.
- Erfolg "Sammler" braucht 14 echte Teile statt 8 Einträge ($1200 kamen nach 10 s).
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

## Großauftrag – Paket C "Schneiden und Beute" (Schalter `NEW_CUT`)
- Neu: `CutFeelController` (Strahl, Funken, Risse, Bruch, Lichtsäule an Beute, Arm zielt per IKControl), klobiges Werkzeug, kompakter Rucksack, Stempel "VERKAUFT!".
- Aus: alte doppelte Schneide-Effekte, Überlast-Phase (`OVERLOAD_PHASE = false`).
- Titan Stufe 1: doppelte Teil-Leben.
- Geprüft: selene 0/0/0, Release-Gate 25/25, Kampf-Smoke 36/36, PC- und Handy-Ansicht (844×390). Bilder in `docs/o76/c/`.

## Paket D "Fenster und Anzeigen" (Schalter `NEW_UI_KIT`)
- Alle Fenster im neuen Rahmen (blau, heller Rand, Streifen, Zeichen, rotes X).
- Optionen: Schalter, Regler, Sprache. Gespeichert im neuen Profil-Feld `settings` (`SCHEMA_VERSION` bleibt 6).
- Englisch: `Translations.luau` + `LanguageController` (läuft nur bei Englisch). Texte im alten HUD und seltene Meldungen sind noch nicht alle übersetzt.
- Geprüft: Release-Gate 25/25, Kampf-Smoke 36/36, Handy 844×390. Speichern über einen Neustart hinweg ist in Studio nicht prüfbar (kein DataStore-Zugriff).

## Paket A2 "Titanen" (in Arbeit)
- Fertig: nur noch eine Ankunfts-Karte; Stufen-Farben Orange, Blau, Grün, Lila, Gold.
- Eigene Formen für Stufe 2–5 sind im Spiel (22 Meshes, `tools/titan/titan_extras.py`), alte Leuchtklötze entfallen.
- Offen: Ankunft, Fall-Finale und Beute-Regen ansehen; mehr Oberflächen-Details am Grundkörper.
- Kollaps-Kasten sitzt oben, Beute-Meldung kommt erst nach dem Fall, Ankunfts-Banner 1,6 s. Lage in der Aufnahme gesehen; der Fall selbst mit 3D-Welt noch nicht neu angesehen (Studio zeichnete die Welt nicht).

## Paket F "Ton" (erste Stufe)
- Eingebaut: ruhige Musik, Kampfmusik (Grube), Sieg-Klang, Schneiden, Teil bricht ab, Verkaufen (APM / Pro Sound Effects).
- `tests/run_all.luau` Check 10 hat eine enge Ausnahme für genau diese sechs Creator-Store-Nummern.
- Offen: Gehör-Probe durch den Besitzer, Lautstärken.

## Paket B2 "Welt" (erste Stufe)
- Neu: Klippen, gestufte Hügel zwischen den Docks, drei Baumarten, Felsen, Blumen, bauschige Wolken, vier Fernziele (Riesenkopf, Kran, Rakete, Zahnrad). Kran, Zahnrad und Wolken bewegen sich. Bilder: `docs/o76/b2/`.
- Offen: Stationen als richtige Gebäude mit Bewegung, neue Docks.

## Endspurt "Fertig zum Veröffentlichen" (Stand 12.12.2026)
- A–C: Gebäude, Titan-Details, sichtbarer Sturz, Ankunft, Beuteregen, lesbare Teile-Schilder.
- D: ein Ereignis, ein Ton. Neue Ton-Vorschläge wurden nicht gesucht, die früher gewählten Klänge bleiben.
- E: Ziel-Zeile mit Fortschritt nach der Anleitung, niedriger Verkaufstrichter.
- F: Drohnen-Kauf repariert (Stufe wird gespeichert), gekaufte Kerne werden gespeichert, Starter-Paket ohne Zufall, Gamepass wirkt ohne Neustart, Boss-Angriffe nur in der Arena, winzige Deko ohne Schatten.
- G: `docs/o76/end/g/` (3 Titelbilder, 2 Symbole, Werbeplan).
- Geprüft: Release-Gate 25/25, Kampf-Test 36/36, PC (59 FPS, 5 Lichter, Fenster ca. 16 ms), Handy 844×390.
- Nicht geprüft: echtes Handy, Tablet, 1334×750, Speichern über Neustart (Studio ohne DataStore-Zugriff), Robux-Käufe (alle Produkt-IDs sind 0).
- Offen: Kauf-Bestätigung wartet nicht auf sicheres Speichern, Geschenk-Kauf kann beim Falschen landen (beides vor dem Scharfschalten von Robux fixen), Overdrive-Hitze nur im Client, Drohnen-Strahl stumm, alle Titanen gleich groß.
- Noten: Aussehen 7, Verständnis 7, Spaß 6, Wiederkehr 6, Leistung 6.
