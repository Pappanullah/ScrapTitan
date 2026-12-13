# Großausbau: Stand

Auftrag: `docs/AUFTRAG_GROSSAUSBAU.md`. Zweig: `overhaul-77`. Stapel: `docs/GROSSAUSBAU_BACKLOG.md`.

## Fertig
- Paket 0 Bestandsaufnahme: Bilder `docs/o77/p0/`, Testspiel `docs/o77/p0/spielprotokoll.md`, 331 Aufgaben
- Paket 1, sichtbar besser:
  1. Alte unsichtbare Welt liegt geparkt in ServerStorage.LegacyWorld (Client-Teile 8192 -> rund 2550)
  2. Dock-Kräne, Pulte, Warnleuchten und Schmelzer stehen auf den Docks
  3. Helfer-Drohne: sichtbarer Strahl; sechs tote `Remotes.getEvent`-Aufrufe repariert
  4. Drohnenstation und Ballons sind am Boden festgemacht
  5. Geister-Hologramme und schwebende Bestenlisten-Figuren weg
  6. Hügel ragen nicht mehr in die Docks
  7. Flackern an Werkzeugkiste, Dockecken, Rasenflecken, Zahnradspeichen, Drohnengarage behoben
  8. Schild VERKAUF vom Start aus lesbar
  9. Titan: Brustluke hängt an Scharnieren statt zu schweben
  10. Titan-Kanone landet am Boden statt in der Luft
  11. Schild-Hinweis nennt keine nicht vorhandenen Railguns mehr
  - Kampftest 36/36, Gate 25/25

## Offen aus Paket 1
- Weltprüfung: 2 Objekte "schwebend" (fliegende Drohne ohne Rotor; Deko-Inseln im Hintergrund, kommen mit Paket 2)
- Rund 21 Flacker-Stellen, meist innerhalb der Titan-Modelle (mit den neuen Titanen, Paket 3) und im Hangar-Terminal
- Durchdringungen an Geländerstößen, Trichter und Titan-Gelenken prüfen (bauartbedingt, noch nicht bewertet)
- Deshalb noch NICHT nach main übernommen

## Fertig (13.12., im Spiel gesehen)
- Rostkrake: 8 Arme einzeln abtrennbar, Spitze fällt mit der Wurzel
- Bunte Schrottsammler-Kluft mit Helm und Rucksack-Gestell
- Neues Zerlegen: Kombo, Hitze, Schwachpunkte (Gold-Punkt noch zu unauffällig)
- Schrotthafen mit Pier und Förderband; Docks um 15 Grad gedreht; alte Todeszonen auf der Insel aus

## Als Nächstes
1. Hafen ablaufen: Förderband, Parcours, Verstecke belohnen, Roboter-Aufgaben, Weltprüfung
2. Kamera/Kampf an der Krake: Reichweite, Schwachpunkte sichtbarer, Teil-Schild kleiner
3. Handy: "[E]" aus dem Ziel-Text, Hitzebalken prüfen
4. Kritikrunde (KRITIKER, KIND, NÖRGLER)

## Offene Fragen an den Nutzer
- keine

## Noch nicht gemessen
- Bildrate und Ladezeit auf einem echten Handy

## Hilfsmittel
- `tools/studio/welt_pruefung.luau` läuft im Spiel als temporäres ModuleScript `ReplicatedStorage.TmpWeltPruefung` (vor Paketende aus dem Place entfernen)

## Nachtrag 13.12.
- Hafen: 3 Kisten, Parcours und 2 Roboter geben Belohnung/Hinweise (im Spiel geprüft, $2150 ausgezahlt)
- Krake hat festen Körper, Schneiden aus 9 Studs geprüft, Kampftest grün
- Offen: Kamera an der Krake weiter weg; Teil-Schild/Schwachpunkte; Beute-Meldung und Angriffswarnung übereinander; volle Weltprüfung im Hafen; Förderband und Parcours-Sprünge von Hand; Kritikrunde mit 40 Punkten

## Runde 1, Teil 2 (13.12.)
- Kritik mit 43 Punkten: docs/o77/kritik_runde1.md (Noten: Aussehen 5, Verstaendlichkeit 3, Spass 4, Inhalt 4)
- Erledigt: Kamera weiter weg, Werkzeug mit Saegeblatt, Rucksack schmaler, Warnung oben, Schild-Hinweis nicht mehr bei offenem Kern, Warnflaechen am Boden blasser (letzteres noch nicht im Bild gesehen)
- Naechstes: sichtbarer Schnitt und wegkrachende Teile (Punkt 5), Krake lebendiger (6), Belohnung groesser (Cash $2-6 wirkt winzig), roter enger Raum im Hafen (1)
- 13.12. spaeter: Schnitt-Strich je Treffer, Ziel-Zeile verdeckt nichts mehr, Container ohne feste Decke, Krake hebt/senkt Arme. Wichtiger Fehler behoben: Titan war beim Beitreten starr (Streaming) -> Model Persistent + Binden nach game.Loaded.
- Naechstes: Belohnung beim Schneiden groesser anzeigen, Weltpruefung, Foerderband/Parcours testen, zweites Gebiet mit eigenem Titan
- 13.12. abends: klare Ziel-Saetze, Verkauf erst bei voller Tasche, kurze Beute-Meldung, Titan-Leiste nur nahe der Arena, Hafenboden dunkler. Weltpruefung Hafen (Server): sauber; Parcours 9/9 gesprungen; Foerderband traegt.
- Offen: Runde 1 noch unter 30 Verbesserungen; zweites Gebiet mit eigenem Titan; Noten nach neuer Kritik; Handy-Bildrate; nach main uebernehmen (E4)

## Runde 2 (13.12.)
- NEU: Schrott-Krabbe in der Hafen-Arena (HarbourCrabService): 6 Beine + 2 Scheren abschneidbar, dann Panzer; angekuendigter Hieb; $600 Praemie; Wiederkehr nach 90 s. Im Spiel besiegt.
- NEU: Verkaufsstand im Hafen, Ziel-Pfeil zeigt dort auf Krabbe und Stand
- Offen: Krabbe auf dem Handy und zu zweit ansehen; Hieb-Markierung im Bild pruefen; Balance

## Runde 3 (13.12.)
- Jede 3. Krabbe golden (zaeher, 3x Praemie, Ansage), Krabben-Geraeusche (Hieb, Sieg), Moewen ueber dem Hafen
- Fehler behoben: Serien-Bonus der taeglichen Belohnung wurde nie ausgezahlt
- Offen: Bildrate auf echtem Handy, 5 tote Skills, Monetization-Fehler, neue Kritikrunde mit Noten, E4 nach main

## Runde 3 (Fortsetzung)
- 5 wirkungslose Skills ersetzt (IDs unveraendert): Doppelsprung, Beute-Sog, Boss-Jaeger, Haendler, Krabben-Praemie
- Mehr-Fenster zeigt auch gesperrt, was man bekommt
- Kaeufe werden erst nach gelungenem Speichern bestaetigt; Geschenk geht nie still an den Kaeufer
- Nicht testbar: echter Kauf (Produkt-IDs sind noch 0, Studio ohne Datenspeicher)
- Stand nach main uebernommen (E4)
- Offen: neue Kritikrunde mit Noten, Handy-Bildrate, AFK-Spieler zaehlen beim Titan-Sieg

## Runde 5
- Spielzeit-Geschenke (5/10/20/30/45 Min, AFK zaehlt nicht) mit Countdown oben rechts
- Welt-Schilder: am Handy kleiner, nie uebereinander oder angeschnitten
- Geldkasten zeigt Beute-Wert; Hitze-Balken sagt "LOSLASSEN!"
- Offen: Hitze-Hinweis nicht im Bild gesehen, abgetrennte Arme als Haufen, zweiter Gegnertyp, Handy-Bildrate

## Runde 6
- Dritter Gegner: Blechflitzer (goldene Aufzieh-Maus, flieht, Atempause, 8 Goldzahnraeder + $100)
- Offen: am Handy noch nicht gesehen, Balance

## Runde 7
- Blechflitzer sieht als Maus erkennbar aus (am Handy geprueft); abgetrennte Arme kleiner

## Runde 8
- Dicke Pfeile am Boden zum naechsten Ziel (Backlog 17); Backlog 57 war schon behoben

## Runde 9
- Rost-Krake 1,6-fach (nur Krake); Animation vermisst erst den gelandeten Titan (Arme haengen nicht mehr in der Luft)
- Offen: Kopf am Handy oben abgeschnitten aus der Naehe; hoehere Titanen unveraendert

## Runde 10
- Sieg ueber die grosse Krake samt Kern-Ernte geprueft
- Shop zeigt Bilder (Saege, Rucksack, Schuh, Magnet); Geschenk-Anzeige liegt hinter Fenstern

## Runde 11
- Bilder statt Zeichen/Zahlen im Menue MEHR und auf allen 12 Skills; Beschreibung nicht mehr vom Knopf abgeschnitten
- Rucksack-Bild neben dem Geld; Einladen-Knopf meldet sich, wenn Einladen nicht geht

## Runde 12
- Upgrades 8 -> 16 Stufen (bis 1 Mio), alte Staende bleiben; grosse Preise gekuerzt
- Offen: Balance der neuen Stufen nicht durchgespielt

## Runde 13
- Goldregen alle 4 Min (erster nach 100 s): 24 Zahnraeder a 20 $ um den Titan
- Banner fuer wichtige Ansagen (vorher unsichtbar: Gold-Krabbe, Blechflitzer)
- Offen: 47 nur mit einem Ereignis statt sieben; kein Ton

## Runde 14
- Fernziele rundum: Leuchtturm, Riesenrad, schlafender Roboter; alle sechs 1,4-fach

## Runde 15
- Stationsschilder mit Bildern statt Schriftzeichen; leere Dock-Sockel nicht mehr beschriftet
- Offen: Schilder im Schrotthafen (Kran, Container) nutzen noch Zeichen

## Runde 16
- Aufgaben-Fenster mit Bildern und Fortschrittsbalken; Bild statt Zeichen im Kopf aller Fenster
- 59 war schon behoben (Zielliste 4x je Sekunde)

## Runde 17
- Erste Krake: Teile 3-fach statt 2-fach, je weiterem Spieler +35 Prozent
- Offen: ganze Kampfdauer nicht gestoppt, Mehrspieler ungeprueft

## Runde 18
- Ziel-Leiste unten mit Bild des naechsten Kaufs und kurzen Zahlen

## Runde 19
- Wiese mit Grasbuescheln und Blumen; Wege, Arena, Stationen frei

## Runde 20
- Angriffswarnung als grosses Banner (SPRING / LAUF WEG), vorher unsichtbar
- Ausweichen belohnt (+$15); Sprung zaehlt 0,4 s vor bis 0,3 s nach dem Einschlag

## Runde 21
- Gold-Titan: jeder dritte Titan ist golden (doppelte Werte, 30 Prozent mehr Leben, Banner)

## Runde 22
- Fehler behoben: Aufgaben wurden nie erneuert, jetzt taeglich neu
- Wochenziel: 10 Titanen, 2500 und 3 Skill-Punkte (Merker in questProgress, Schema bleibt 6)

## Runde 23
- Rueckseiten von Schmiede, Sammlung, Drohnenstation: Fenster, Markise, Zahnrad, Faesser, Kisten
- Klickweg MEHR-Aufgaben-WOCHE und Shop-X am PC geprueft

## Runde 24
- Abtrennen: Funken und grosses AB mit Wert (DetachBurst, Remote PartBurst)

## Runde 25
- Gebiet 2 Giesserei (erste Fassung, 209 Teile): Seilbahn ab 2 Titanen, 16 Glutbrocken (20, 4 kg, neu nach 25 s)
- Offen aus Lageplan: Kauf 25.000, Radius 150, Aufgaben/Geheimnisse, Minispiel

## Runde 26: Gießerei lebt
- Schmelzofen vor dem Ofentor: Glutbrocken und Glutkerne zahlen doppelt.
- Alle 45 s Ofen-Ausbruch (nur wenn jemand drüben ist): 3 Glutkerne (60, 6 kg, 35 s) fliegen aus dem Ofen.
- Zielpfeil auf der Insel: Sammeln bzw. Schmelzen statt Titan in 516 m.
- Geprüft: Schmelzen 7 Teile (140 → +400 $ mit Spielerbonus), Ausbruch und Ziel im Handy-Format gesehen, Kampftest ok, 0 Fehler.
- Offen: Ton zum Ausbruch fehlt; Balance nicht durchgespielt; Spielermeldung "Ab zum Verkauf" nennt den Ofen noch nicht.

## Runde 27: Goldschrauben
- 10 versteckte Goldschrauben (Insel, Hafen, Giesserei), je $100, alle zehn +$2000; Zähler im Aufgabenfenster, Reiter SUCHE.
- Gespeichert in questProgress._screws (SCHEMA_VERSION bleibt 6).
- "Tasche voll" nennt in der Giesserei den Ofen; Ausbruch hat einen Knall (nicht gehört).
- Geprüft: alle 10 eingesammelt (+2700 für die letzten 7), kein Doppelzahlen, Reiter per Klick am PC, Schraube im Handy-Format gesehen, Kampftest ok.
- Offen: Speichern über Neustart nicht prüfbar (Studio ohne Datenzugriff); Reiter SUCHE nicht in Handy-Ansicht gesehen.

## Runde 28: Server-Ziel
- Tafel am Start "TEAM-ZIEL x/30 Teile"; voll: +$150 fuer alle und Goldregen, naechstes Ziel +10 (bis 80). Gilt je Server, nicht gespeichert.
- Geprueft: Titan-Schnitte zaehlen, Belohnung und Regen ausgeloest, Tafel im Handy-Format gesehen, Kampftest ok, 0 Fehler. Nicht mit zwei Spielern.
- Offen: beim Titan-Sieg/Kampftest stapeln sich viele Meldungen uebereinander; "TITAN MVP ... 0% DMG! +$0" pruefen.

## Runde 29: Meldungen aufgeraeumt
- PopupQueue: MVP-, Bounty-, Feier-, Banner-Meldungen nacheinander (max. 4 wartend); Angebotskarte wartet. Angriffswarnungen und kurze Toasts sofort.
- Fehler behoben: MVP-Meldung zeigte bei jedem Titan-Sieg 0% und +$0.
- Geprueft: MVP 100% +$750 (Testausloesung), danach Banner; Kampftest ok, Server/Client 0 Fehler, Handy-Format.

## Runde 30: Luftschiff
- Luftschiff "SCRAP TITAN" kreist (Radius 165, Hoehe 62, 100 s), Bahn nach Serverzeit.
- Alle 110 s Paket am Fallschirm mit Lichtsaeule; wer hinlaeuft, oeffnet es: +$120 fuer alle im Umkreis 26.
- Geprueft: Schiff und gelandetes Paket im Handy-Format gesehen, +$120 erhalten, Kampftest ok, 0 Fehler.
- Offen: Fallschirm im Fall nicht im Bild; Sicht vom Startpunkt am Handy und Balance nicht geprueft.

## Runde 31: Roboter-Freund
- Huepfender Begleiter ab 3/6/10 Goldschrauben (blau, pink, gold mit Krone), fuer alle sichtbar; je Stufe +3 Studs Magnet.
- Geprueft: blau und gold im Handy-Format gesehen, alle 10 gesammelt, Kampftest ok, 0 Fehler. Pink nicht angesehen; mit zwei Spielern nicht geprueft.

## Runde 32: Gold-Titan mit Kontrast
- Grosse Teile Gold, Details in Kupfer und Violett (statt fast alles ein Gelb).
- Goldschrauben-Speichern per Code geprueft (questProgress wird mitgespeichert, kein Rebirth-Reset); echter Neustart ungeprueft.
- Geprueft: Gold-Krake am PC gesehen, Kampftest ok, 0 Fehler. Nicht in der Handy-Ansicht; andere Gold-Klassen nur per Farbwerte.

## Runde 33: Fehlersuche Handy
- Behoben: Joystick und Sprungknopf lagen ueber offenen Fenstern (verdeckten den ersten Kaufknopf). Touch-Steuerung ist jetzt aus, solange ein Fenster offen ist.
- Geprueft: Shop im Handy-Format vorher/nachher; nach Schliessen (PC-Klick) Steuerung wieder an; Kampftest ok, 0 Fehler. Echter Finger nicht geprueft.
