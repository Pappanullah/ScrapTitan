# BEWEGUNG V3 (UI-Gipfel, Welle 2)

Stand 25.12.2026. Entwurf (Stufe D). Nichts davon ist im Spiel gemessen; der Messplan steht unten. Referenzen liefern nur Standbilder: wie sich dort etwas bewegt ist "unbekannt, Quelle fehlt" (ANALYSE_REFERENZEN.md, Abschnitt 4). Die Werte hier sind eigene Entwuerfe, gestuetzt auf Prinzipien P-48 bis P-52 (Beweis E) und die vorhandenen Werte im Code (`UiTheme.addButtonJuice`: Hover 0,12 s Back Out auf 1,05; Verlassen 0,14 s Quad Out; Druck 0,06 s Quad Out).

## 1. Grundregeln

1. Jede Bewegung hat einen NAMEN, eine Dauer in ms, ein Easing (`Enum.EasingStyle` + `Enum.EasingDirection`), Staffelung und einen Rueckfall.
2. Nur drei Easing-Familien: Quad (ruhig), Back (federnd, nur fuer "Hereinfedern", "Einrasten", "Belohnen"), Sine (weich, Dauerbewegung). Elastic und Bounce nur im Fund-Banner (einmalig).
3. Bewegung dient einem Zweck: zeigen, was sich aendert (Fenster auf), bestaetigen (Tippen, Kauf), belohnen (Fund), warnen (Fehler). Dauerbewegung gibt es hoechstens 2 Stellen je Bildschirm (Atmen des NEU-Bands, Schweben der Fund-Karte).
4. Hoechstens 40 gleichzeitige Tweens je Fenster; Staffeln darf nie mehr als 12 Elemente gleichzeitig starten.
5. Alle Tweens laufen ueber `TweenService`; keine eigenen Schleifen in RenderStepped fuer UI. Tweens werden beim Schliessen abgebrochen (`Tween:Cancel()`), Verbindungen ueber Trove (Gesetz 3).
6. Einstellungen, die gelten: `ReducedMotion` (neu, siehe SYSTEM_V3 Abschnitt 10), `LowVfxMode`, `DisableCameraShake`, `HideDamageNumbers`, `MuteAudio`.

## 2. Die neun Bewegungen

Spalte "Ueberschwingen": Roblox hat im TweenInfo keinen Prozentwert. `EasingStyle.Back` (Out) schwingt nach der Standardformel um ca. 10 Prozent ueber das Ziel (E, im Studio zu messen). Fuer genau 6 Prozent: Zwei-Tween-Loesung (Ziel 1,06 mit Quad Out, dann 1,0 mit Sine InOut).

| Name | Zweck | Dauer ms | Easing | Ueberschwingen | Staffelung | Squash/Stretch | Rueckfall bei ReducedMotion |
|---|---|---|---|---|---|---|---|
| Tippen | Antwort auf Druck | Druck 60, Loslassen 120 | Quad Out / Back Out | Loslassen 5 bis 10 Prozent (Back) | - | Druck 0,94 Hoehe-Scale, Loslassen 1,04 | nur Druck 0,97, kein Federn |
| Hereinfedern | Fenster, Karten, Banner erscheinen | 220 | Back Out | 6 Prozent (Zwei-Tween) oder Back | Karten 30 pro Stueck, hoechstens 8 | Fenster von 0,92 auf 1,0, Deckkraft 0 auf 1 in 120 | Deckkraft 0 auf 1, 120 ms, keine Skalierung |
| Hinausfegen | Fenster schliessen, Karte weg | 120 | Quad In | keins | keine | 1,0 auf 0,96, Deckkraft 1 auf 0 | wie normal, 80 ms |
| Aufblitzen | Aufmerksamkeit (neuer Wert, Treffer) | 90 hoch, 160 runter | Quad Out | - | - | Helligkeit +25 Prozent, kein Scale | statt Blitz Rahmen 1 Stufe heller 200 ms |
| Einrasten | Wert/Auswahl bestaetigt (Reiter, Haken, Schalter) | 140 | Back Out | 10 Prozent | - | Knauf rutscht, Haken wird 1,15 dann 1,0 | ohne Ueberschwingen, Quad Out 100 |
| Belohnen | Muenzen, Karte, Aufstieg | 600 bis 900 gesamt | Quad Out (Flug) + Back Out (Landung) | Landung 12 Prozent | Muenzen 40 ms Abstand, hoechstens 12 | Zahl pop 1,0 auf 1,15 auf 1,0 in 160 | Zahl springt direkt, Flug 250 ms linear |
| Warnen | Fehler, nicht leistbar, Gefahr | 240 | Sine InOut (3 Zacken) | - | - | Schuettel 6 px waagrecht, 3 Zacken in 240; Rahmen rot 400 | nur Rahmen rot 400, kein Schuetteln |
| Atmen | Dauerhinweis (NEU-Band, Strahlenkranz) | 1600 pro Zyklus | Sine InOut, Looping | 4 Prozent Scale oder Halo-Deckkraft 30 bis 60 | - | Scale 1,0 bis 1,04 | aus, statisch |
| Schweben | Fund-Karte, Vorschau-Titan | 2400 pro Zyklus | Sine InOut, Looping | 6 px auf/ab | - | keins | aus, statisch |

Fehlertext "Dir fehlen $1.200" erscheint zusammen mit Warnen; Schuetteln ist hoechstens ein Mal je 400 ms (Dauerfeuer ignoriert).

## 3. TweenInfo-Tabelle (1:1 zum Einbau, nach "schoen")

`TweenInfo.new(time, style, direction, repeatCount, reverses, delay)`; Zeit in Sekunden.

| Bewegung | TweenInfo |
|---|---|
| Tippen Druck | `TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` |
| Tippen Loslassen | `TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out)` |
| Hover (PC, nur Maus) | `TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` (Hover-Scale 1,03, nicht 1,05; Back gilt nur fuer Loslassen) |
| Hereinfedern (Fenster) | `TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)` auf Scale 0,92 bis 1,0; Deckkraft separat `TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` |
| Abdunklung (Fenster auf) | `TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` |
| Hinausfegen | `TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)` |
| Reiterwechsel | `TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)`, Versatz 24 px, Staffel 0,03 s |
| Einrasten | `TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)` |
| Aufblitzen hoch / runter | `TweenInfo.new(0.09, Quad, Out)` / `TweenInfo.new(0.16, Quad, Out)` |
| Warnen (je Zacke) | `TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)` x3 |
| Atmen | `TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)` (0,8 s hin + 0,8 s zurueck = 1,6 s) |
| Schweben | `TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)` |
| Zahl rollt hoch | eigener Zaehler ueber `UiTheme.animateCounter` (existiert); Dauer 450 ms bis 900 ms je nach Differenz |

## 4. Mikrointeraktionen aller Elemente (Zustaende)

Zustaende: Normal, Hover (PC), Gedrueckt, Losgelassen, Gesperrt, Fehler, Erfolg, Laden. Hover entfaellt am Touch-Schirm; der Druck gewinnt immer (P-48, vorhanden im Code).

| Element | Hover | Gedrueckt | Losgelassen | Gesperrt | Fehler | Erfolg | Laden |
|---|---|---|---|---|---|---|---|
| Knopf | Scale 1,03, Rand +1 Stufe heller | Scale 0,96, Boden sinkt 4 bis 6 px, Verlauf -8 Prozent | Back Out auf 1,0 | Stahl-Gesperrt-Farbe, Schloss-Symbol, kein Hover | Warnen + Rahmen rot | Aufblitzen gruen + Haken-Symbol 600 ms | Fuellstreifen laeuft im Boden, Text bleibt |
| Reiter | Heller 1 Stufe | Scale 0,97 | Einrasten, Leuchten (reiter/aktiv-leuchten) 140 ms | grau, kein Hover | - | - | - |
| Schalter | Knauf +2 px | Knauf quetscht 0,96 | Einrasten (Knauf rutscht 140 ms, Farbe wechselt Gruen/Stahl) | Stahl, halbe Deckkraft | Warnen | - | - |
| Haken-Kasten | Rand heller | Scale 0,94 | Haken zeichnet sich in 140 ms, Scale 1,15 auf 1,0 | halbe Deckkraft | Warnen | - | - |
| Regler | Knauf Scale 1,1 | Knauf folgt dem Finger ohne Tween, Wertbadge erscheint ueber dem Knauf | Wertbadge blendet nach 600 ms aus | Stahl | Warnen | - | - |
| Karte | Anheben 4 px, Rahmen heller | Scale 0,97 | Back Out | Schloss, dunkler (Faerbung 40 Prozent), Silhouette | Warnen | Aufblitzen Rahmen gold | Skelett-Platte (Glas), kein Spinner |
| Schliessen | Scale 1,08 | Scale 0,92 | Hinausfegen des Fensters | - | - | - | - |
| Eingabefeld | Rand heller | Rand Cyan 2 px | - | halbe Deckkraft | Rand rot + Warnen | Rand gruen 400 ms | - |
| Geld-Pille | - | - | - | - | Warnen bei "nicht leistbar" | Zahl rollt, Pille klopft (Scale 1,06) | - |
| Fortschrittsleiste | - | - | - | - | - | Fuellung wachsen 450 ms Quad Out, bei Meilenstein Aufblitzen | gestrichelte Bewegung (Streifen laufen, 1,2 s) |
| Hinweisleiste/Toast | - | Tippen schliesst | - | - | rot + Warnen | gruen + Haken | - |

## 5. Fenster, Reiter, Belohnungen

### 5.1 Fenster auf / zu (Prinzip P-49)

Auf (gesamt 220 ms): Hintergrund dunkelt 160 ms auf 60 Prozent (Fund: 68 Prozent); Fenster Scale 0,92 auf 1,0 (Hereinfedern, 6 Prozent Ueberschwingen) und Deckkraft 0 auf 1 in 120 ms; danach Inhalt gestaffelt (Karten 30 ms Abstand, hoechstens 8, danach alle gemeinsam).
Zu (120 ms): Hinausfegen, Hintergrund hellt 120 ms auf. Zweites Antippen der Abdunklung schliesst (sofern das Fenster nicht gesperrt ist).
Nur ein Fenster auf einmal (`UiTheme.closeAllWindows` existiert).

### 5.2 Reiterwechsel

Alter Inhalt gleitet 24 px in Richtung des Wechsels aus (Deckkraft 1 auf 0, 140 ms), neuer Inhalt kommt von 24 px der Gegenseite (140 ms), Karten staffeln 30 ms, hoechstens 8. Gesamt hoechstens 260 ms.

### 5.3 Belohnungskaskade ("Muenzregen")

1. Ausloeser (Verkauf, Aufgabe, Fund): Quelle blitzt auf (Aufblitzen 90 ms).
2. Hoechstens 12 Muenzen (LowVfxMode: 4) fliegen in Bogen zur Geld-Pille, 40 ms Abstand, je 450 ms (Quad Out), Ton `COIN_STEP` mit steigender Tonhoehe (SYSTEM_V3 Abschnitt 7).
3. Pille klopft je Muenze (Scale 1,06 auf 1,0 in 80 ms), die Zahl rollt am Ende hoch (450 bis 900 ms).
4. Zuwachs-Text "+1.250" gruen mit Pfeil-Bild schwebt 24 px nach oben und blendet in 600 ms aus (`HideDamageNumbers` blendet nur Kampfzahlen aus, nicht diesen Zuwachs).
5. Gesamt 600 bis 900 ms; Dauerfeuer wird zusammengefasst (mehrere Verkaeufe innerhalb 600 ms = eine Kaskade, Summe).

### 5.4 Fund seltener Karten (pro Stufe wachsend)

Abdunklung 68 Prozent (200 ms). Karte kommt verdeckt, schwebt (Schweben). Strahlenfaecher dreht langsam hinter der Karte (nur ab Selten). Flip 360 ms (Scale X 1 auf 0 auf 1, Quad InOut). Banner "NEU" oder "REKORD" mit Back Out. Konfetti ab Episch (LowVfxMode: -70 Prozent Partikel). Staerke je Stufe:

| Stufe | Dauer bis Collect-Knopf | Strahlen | Partikel | Ton | Haptik |
|---|---|---|---|---|---|
| Gewoehnlich | 500 ms | keine | 0 | RARITY_1 | UIClick |
| Ungewoehnlich | 700 ms | keine | 6 | RARITY_2 | UIClick |
| Selten | 1000 ms | 6 Strahlen | 10 | RARITY_3 | UINotification |
| Episch | 1400 ms | 8 Strahlen | 14 | RARITY_4 | UINotification |
| Legendaer | 1800 ms | 10 Strahlen + Glanzstreifen | 18 | RARITY_5 | GameplayCollision |
| Mythisch | 2200 ms | 12 Strahlen + Holo | 20 | RARITY_6 | GameplayCollision |
| Secret | 2600 ms | Regenbogen-Strahlen | 24 (Grenze des Pools) | RARITY_7 | GameplayCollision |

Ueberspringen: Antippen nach 600 ms beschleunigt auf Endzustand (alles sofort sichtbar, Collect sichtbar). Collect-Knopf mindestens 56 px, Daumenzone. Nie laenger als 3 s bis Collect (Fairness, P-67).

## 6. Kappbarkeit (Rueckfaelle)

| Einstellung | Wirkung |
|---|---|
| LowVfxMode | Partikel -70 Prozent (hoechstens 4 Muenzen, 6 Konfetti), kein Parallax, kein Atmen-Halo, Glanz statisch; alle Tweens bleiben |
| ReducedMotion (neu) | kein Ueberschwingen, kein Schweben, kein Atmen, kein Schuetteln, keine Staffelung; nur Deckkraft und Farbe; Fenster blendet 120 ms |
| DisableCameraShake | kein Kamerawackeln beim Fund |
| HideDamageNumbers | Kampfzahlen weg; Belohnungs-Zuwachs bleibt |
| MuteAudio | alle UI-Toene aus; Haptik bleibt, solange "Vibration" an |

## 7. Messplan (alles Entwurf bis gemessen)

1. Back-Ueberschwingen: Quadrat 100 px mit `Back Out`, Position abtasten (Heartbeat, 60 Werte), Maximum/Ziel ablesen: erwartet ca. 10 Prozent (E). Ergebnis in `docs/ui-neubau/BEWEISE.md`.
2. Tween-Anzahl: Fenster Shop mit 8 Karten oeffnen, `TweenService`-Zaehler (Wrapper in Test) zaehlen: Soll hoechstens 40.
3. Bildrate beim Fund Legendaer: Studio-Messung (Skill studio-pruefung) am Handy-Simulator, Soll durchgehend ueber 30 FPS (E, Studio ist schneller als ein echtes Handy: Stufe A fehlt).
4. Erste Taste bis Reaktion: Latenz Tippen bis Druck-Tween Start, Soll unter 1 Frame.
5. Haptik: `HapticEffect` mit Typ `UIClick` am echten Handy testen (Stufe A, User).
