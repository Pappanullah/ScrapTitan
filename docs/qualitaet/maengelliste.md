# Mängelliste
Schwere: B = Blocker, S = schwer, M = mittel, K = klein. Status: offen, in Arbeit, gebaut-ungeprüft, behoben, widerlegt, Nutzer-gewollt.
Beweisstufen A–E siehe Skill. Nummern werden nie neu vergeben.

| Nr. | Frage | Ort | Was falsch ist → wie richtig (= Messlatte) | S | Status | Beleg |
|---|---|---|---|---|---|---|
| M-0001 | KN-01 | Handy, alle HUD-Knöpfe | Ganzes HUD wird auf 75 % verkleinert (MainHud.luau:2790): SHOP 82x39, Zahnrad 39x39 -> **alle mindestens 48x48** | S | behoben | B, Handy-Simulation, Runde 1 |
| M-0002 | KN-01 | Zielzeile unten | Schließen-X nur 19x19 am Handy, 26x26 am PC -> **mindestens 48x48** | S | behoben | B, 48x48, Runde 1 |
| M-0003 | KN-26 | Schneiden aus 26 m | Knopf 8 s gehalten, nichts passiert, keine Erklärung, Ziel zeigt weiter „SCHNEIDE DEN TITAN“ -> **Ton, Wackeln, „Näher ran“** | S | behoben | B, PC+Handy, Runde 1 |
| M-0004 | FE-29 | Shop und Mehr | Große Meldungen („Tutorial abgeschlossen“, „Neu: Katapult“) legen sich quer über offene Fenster und verdecken Inhalt -> **Meldung wartet oder sitzt außerhalb** | S | behoben | B, Toast; große Banner ungeprüft, Runde 1 |
| M-0005 | KN-14 | Stil | Unbezahlbare Preise ($15000 bei $224) sehen aus wie kaufbare -> **eigener Zustand „zu teuer“ wie im Shop** | S | behoben | B, Fenster Stil, Runde 1 |
| M-0006 | SY-31 | Skills | „■ später“ mit schwarzem Kasten wirkt wie fehlendes Zeichen -> **Schloss-Bild** | S | behoben | B, Fenster Skills, Runde 1 |
| M-0007 | TX-03 | Katapult-Aufforderung | „LAUNCH“ auf Englisch in deutscher Oberfläche -> **„START“** | S | behoben | B, Prompt-Wert, Runde 1 |
| M-0008 | ZG-02 | Bossbalken | „EINSTURZ IN 17s!“ rot auf dunkelblau, schwer lesbar und unerklärt -> **heller Text, „Titan fällt um in 17 s“** | S | behoben | B, Countdown, Runde 1 |
| M-0009 | TI-17 | Titan-Einsturz | Nach Ablauf steht wieder 100 %, 10 s später kein sichtbares Ergebnis oder Lohn-Erklärung -> **Abschlussmeldung mit Beute** | S | gebaut-ungeprüft | B fürs Verschwinden („TITAN IST WEG! · Dein Anteil“), Besiegen nicht gesehen, Runde 15 |
| M-0010 | EM-23 | Schneiden-Knopf | Knopf leuchtet auch, wenn nichts in Reichweite ist -> **gedimmt mit „näher ran“** | S | behoben | B, PC+Handy, Runde 1 |
| M-0011 | HUD-33 | Handy, Geldkarte und Balken | Taschentext am Handy etwa 10 Pixel hoch -> **mindestens 14** | S | behoben | B, 14 px, Runde 1 |
| M-0012 | MO-01 | Gießerei | Glutbrocken sind nackte gelbe Würfel -> **Brocken mit Form und Glut** | S | behoben | B, Fels mit Kristallen, Runde 1 |
| M-0013 | KN-52 | Skills, Neustart | Knopf „Skills zurück $750“ direkt unter Neustart, Bestätigung nicht geprüft -> **Nachfrage** | S | widerlegt | D, WindowKit.confirmClick fragt nach, Runde 1 |
| M-0014 | KN-13 | Mehr-Fenster | Gesperrte Kacheln ohne Schloss, nur dunkler -> **Schloss-Bild und Fortschritt** | M | behoben | B, Schloss und "noch 4x verkaufen" in der Handy-Simulation gesehen, Runde 15 |
| M-0015 | KN-41 | Mehr-Fenster | Antippen einer gesperrten Kachel wackelt nur, keine Antwort -> **Erklärung mit Ton** | M | behoben | B, „Noch zu!“ mit Ton, Runde 1 |
| M-0016 | KN-14 | Skills | „1 Punkt“ sieht bei 0 Punkten antippbar aus -> **gesperrter Zustand** | M | behoben | B, Fenster Skills, Runde 1 |
| M-0017 | KN-38 | Skills | „später“ sagt nicht, was fehlt -> **„erst Flinke Säge“** | M | behoben | B, Fenster Skills, Runde 1 |
| M-0018 | TX-21 | Skills | „Punkte: 0“ ohne Hinweis, woher Punkte kommen -> **„Titan besiegen = Punkt“** | M | behoben | B, Fenster Skills, Runde 1 |
| M-0019 | HUD-34 | Stil, Neustart | Zahlen ohne Trennzeichen ($15000, $4776) -> **15.000** | M | behoben | B, „$1.319“ nach dem Verkauf, Runde 15 |
| M-0020 | TX-07 | Katapult | „Rueckkehr-Katapult“ -> **„Rückkehr-Katapult“** | M | behoben | B, Prompt-Wert, Runde 1 |
| M-0021 | TX-05 | Dock-Aufforderungen | „HYPE / SALUTE“, „Prestige-Showcase“ gemischt englisch -> **deutsch** | M | behoben | B, Aufforderungen im Spiel, Runde 1 |
| M-0022 | TX-05 | Alte Fenster | Titel wie „TITAN CRATE — ROULETTE“, „SOCIAL — TRADING“, „WEEKLY CONTRACTS“ -> **deutsch oder Fenster entfernen (Erreichbarkeit noch prüfen)** | M | behoben | B, Fensternamen, Runde 1 |
| M-0023 | ST-56 | Fenster-System | Alte und neue Fenster werden beide gebaut (ui/*Modal und ui/hud/*Window) -> **alte entfernen** | M | offen | D, Runde 1 |
| M-0024 | FE-04 | alle Fenster | Tippen neben das Fenster schließt nicht -> **schließt** | M | behoben | B, Klick daneben schließt, Runde 1 |
| M-0025 | FE-05 | alle Fenster | Gamepad B schließt nicht -> **schließt** | M | behoben | B, Gamepad-Taste in Studio, Runde 1 |
| M-0026 | TX-20 | Geschenk | „Geschenk 4:52“ oben und Kachel „Geschenk – morgen“ sind zwei Dinge mit einem Namen -> **„Spielzeit-Bonus“** | M | behoben | B, heißt Bonus, Runde 1 |
| M-0027 | HUD-49 | Geschenk-Uhr | Uhr steht nach 60 s Stillstand, ohne „Pause“ zu zeigen -> **„Lauf los!“** | M | behoben | B, „lauf los!“ nach 70 s, Runde 1 |
| M-0028 | HUD-11 | Handy, Start | Geschenk-Feld liegt über dem Verkaufsschild -> **Platz ohne Verdeckung** | M | offen | B, Runde 1 |
| M-0029 | SY-15 | HUD | Zahnrad steht für SHOP und für Einstellungen -> **Shop bekommt eigenes Bild** | M | behoben | B, Tauschzeichen, Runde 1 |
| M-0030 | SY-15 | Skills, Sammlung, Aufgaben | Fast gleiche Blumen/Sonnen für Skills, Sammlung, Volltreffer, „Besiege Titan“ -> **vier verschiedene Formen** | M | behoben | Runde 6 geprüft B: Sammlung, Skills, Volltreffer haben eigene Formen |
| M-0031 | SY-01 | HUD | Schriftzeichen ⚙ ◆ ★ als Symbole -> **Bild-Symbole (Erlaubnis E3)** | M | offen | B, Runde 1 |
| M-0032 | KN-49 | Aufgaben | „Läuft“ sieht wie Knopf aus und tut nichts -> **flache Statuszeile** | M | behoben | B, flache Zeile, Runde 1 |
| M-0033 | SY-22 | Stil | Farbkästen statt Vorschau des Docks -> **Bild des Docks in der Farbe** | M | offen | B, Runde 1 |
| M-0034 | FE-07 | Sammlung | Zweite Kachelreihe unten halb abgeschnitten -> **ganze Reihen** | M | behoben | B, Runde 2 geprüft B |
| M-0035 | SY-19 | Sammlung | Nur „?“ ohne Umrisse -> **Schattenbild je Teil** | M | behoben | Runde 4 geprüft B: eigene Form je Teil, fehlende als Schattenriss, PC und Handy-Ansicht |
| M-0036 | FE-24 | Sammlung | „1/18 gefunden“, der Fund ist nicht im sichtbaren Teil -> **Gefundenes zuerst** | M | behoben | B, Runde 2 geprüft D |
| M-0037 | SW-13 | Titan | Fällt nach 240 s um, auch wenn man mitten dabei ist, ohne Erklärung warum -> **Uhr von Anfang an sichtbar erklärt** | M | behoben | Runde 3 geprüft B: Restzeit steht im Titanbalken |
| M-0038 | HUD-11 | Kampf | Teil-Namensschild („Fangarm 8“) liegt über der Geldkarte -> **Sperrzone** | M | offen | B, Runde 1 |
| M-0039 | EF-10 | Schneiden | Gelber Leuchtfleck überstrahlt die eigene Figur -> **kleiner, durchsichtiger** | M | behoben | B, Handy-Bild beim Schneiden: kein Leuchtfleck über der Figur, G2 |
| M-0040 | GR-20 | Vor dem Titan | Figur (blau, dunkel) hebt sich kaum ab -> **heller Umriss** | M | offen | B, Runde 1 |
| M-0041 | HUD-03 | Kampf | Große „AB! $36“-Texte und „x10 KOMBO“ liegen auf Titan und Bildmitte -> **kleiner, zum Rand** | M | behoben | Runde 5: „AB!“ kleiner und seitlich; Kombo steht am rechten Rand |
| M-0042 | TX-01 | Hitzebalken | „HITZE“ ohne Erklärung, was passiert -> **Bild und „gleich Pause!“** | M | widerlegt | B, Runde 2: Balken zeigt schon „LOSLASSEN!“, „GOLD +30%“, „ÜBERHITZT!“ |
| M-0043 | ZG-01 | Handy, Mehr-Fenster | Hinweise auf den Kacheln etwa 10 Pixel hoch -> **mindestens 14** | M | behoben | B, Runde 2 geprüft B |
| M-0044 | EM-44 | Start | Bossbalken verdeckt den Kopf des Titanen -> **Balken schmaler oder Kamera tiefer** | M | offen | B, Runde 1 |
| M-0045 | GR-24 | Titan nah | Orange-blau-gelb ohne ruhige Flächen, wirkt als Farbklumpen -> **Grundfarbe und wenige Akzente** | M | offen | B, Runde 1 |
| M-0046 | EM-20 | Start | Team-Ziel-Schild ist größer und auffälliger als das eigentliche Ziel -> **kleiner, zur Seite** | M | behoben | B, Runde 2 geprüft B |
| M-0047 | GR-10 | Hauptinsel | Boden überall ein einziges Mintgrün -> **Flecken, Wege, Gras in zwei Tönen** | M | behoben | B, Flecken in vier Tönen, Runde 1 |
| M-0048 | GR-10 | Gießerei | Riesige einfarbig violette Fläche -> **Platten, Risse, Glutadern** | M | behoben | B, Platten und Glutrisse, Runde 1 |
| M-0049 | GR-10 | Schrotthafen | Riesige einfarbig graue Fläche -> **Betonplatten, Ölflecken, Markierungen** | M | behoben | B, Platten, Ölflecken, Runde 1 |
| M-0050 | WE-10 | Gießerei | Zwischen Rand und Ofen großflächig leer -> **Stationen und Deko** | M | behoben | B, Kran, Band, Schmied, Runde 1 |
| M-0051 | MO-01 | Gießerei | Schutt besteht aus nackten weißblauen Quadern -> **Schrottmodelle** | M | behoben | B, dunkle Schlacke, Runde 1 |
| M-0052 | MO-02 | Gießerei | Ofen und Schlote sind nackte Zylinder -> **Nieten, Ringe, Rohre** | M | behoben | B, Nieten und Ringe, Runde 1 |
| M-0053 | MO-03 | Wiese | Blaue, rosa und weiße Eier als Deko, wirken wie Platzhalter -> **Blumen oder Schrauben** | M | behoben | B, Blumen mit Stiel, Runde 1 |
| M-0054 | MO-01 | Wiese | Hügel sind glatte grüne Halbkugeln -> **Büsche, Steine darauf** | M | behoben | B Bild r15_nachher_huegel, C hinaufgelaufen; Stufenhügel, Runde 15 |
| M-0055 | MO-26 | Wiese | Überall derselbe Baum -> **drei Baumarten** | M | behoben | B, Runde 2 geprüft B |
| M-0056 | MO-01 | Docks | Leere Docks sind graublaue Platten mit Würfeln -> **gestaltete Werkstatt** | M | behoben | Runde 4: freie Docks sind Werkstätten |
| M-0057 | WE-11 | Dockring | 12 gleiche Docks im Kreis -> **Farbe und Aufbau je Dock** | M | behoben | B, Runde 2 geprüft B |
| M-0058 | EF-28 | Schneiden | Gelber Strahl kommt von außerhalb des Bildes, nicht sichtbar vom Werkzeug -> **beginnt am Werkzeug** | M | behoben | B, Strahl beginnt am Werkzeug, G2 |
| M-0059 | GR-07 | Verkaufsstand | Grellweiße Leuchtflecken an Lampen und Dach -> **Leuchten dämpfen** | M | behoben | Runde 5 geprüft B: Lampen glatt, Dach dunkler |
| M-0060 | GR-07 | Verkaufsstand | Verkaufswanne leuchtet grün-cyan, Figur geht darin unter -> **matter** | M | behoben | Runde 5 geprüft B: Wanne dunkler |
| M-0061 | WE-30 | Verkaufsstand | Kamera hängt im Dach und in den Pfosten -> **Dach höher, Pfosten durchsichtig** | M | behoben | B, in den Stand gelaufen, Kamera frei; Pfosten nicht mehr fest, Runde 15 |
| M-0062 | TX-29 | Schrotthafen | Ortsschild „Hafenkran“ wird vom Laternenpfahl zerschnitten -> **Schild vor den Pfahl** | M | behoben | B, Runde 2 geprüft B |
| M-0063 | EM-42 | Nach erstem Verkauf | „KAUF EIN UPGRADE IM SHOP“ ohne Pfeil auf den SHOP-Knopf -> **Knopf blinkt mit Pfeil** | M | behoben | B, „HIER!“-Blase statt Pfeil, Runde 1 |
| M-0064 | HUD-24 | HUD | Vier verschiedene Feldstile (Geld, Ziel, Geschenk, Hitze) -> **ein Stil** | M | offen | B, Runde 1 |
| M-0065 | EM-22 | Schneiden-Knopf | Nur Wort, kein Bild -> **Sägenbild** | M | behoben | Runde 5 geprüft B: Sägenbild, PC und Handy-Ansicht |
| M-0066 | TX-08 | Docks | 48 Aufforderungen „Sockel (Leer)“, „Bonus-Sockel 4 (Tycoon-Skill)“ -> **erst zeigen, wenn man einen Kern trägt** | M | behoben | Runde 3 geprüft B: leere Sockel fragen nur mit Kern |
| M-0067 | HUD-29 | Mehr-Fenster | „Freunde“ ist rot wie Gefahr/Schließen -> **andere Farbe** | M | behoben | B, blau, Runde 1 |
| M-0068 | FE-10 | Code-Reiter, Neustart | Sieht wie ein Formular aus, viel leere Fläche -> **Bild und große Belohnung** | M | offen | B, Runde 1 |
| M-0069 | TO-14 | Musik | Nur zwei Musikstücke (ruhig/Kampf), keine je Gebiet -> **je Gebiet eines** | M | offen | D, Runde 1 |
| M-0070 | SG-33 | Gamepad | Schneiden nur auf Taste E/R und Knopf, keine Gamepad-Taste -> **R2** | M | behoben | B, R2 reagiert; echtes Gamepad ungeprüft, Runde 1 |
| M-0071 | ZG-21 | Gamepad | Keine Auswahl-Steuerung für Fenster -> **sichtbare Auswahl** | M | in Arbeit | Runde 5: Fenster wählen mit Controller selbst aus; nur Code, kein Controller vorhanden |
| M-0072 | LE-03 | PC in Studio | 44 Bilder/s beim Stehen am Verkauf (6196 Teile, 93 Billboard-, 77 Flächenschilder, 47 Lichter) -> **mindestens 60** | M | offen | C, Runde 1 |
| M-0073 | WI-01 | Wirtschaft | Keine gemessene Tabelle $/Minute trotz Regen, Schmelze, Team-Ziel, Paketen, Schrauben -> **messen** | M | offen | D, Runde 1 |
| M-0074 | TX-01 | Shop | „16 » 18 Laufen“, „16 » 19 Reichweite“ sagen einem Kind nichts -> **Balken oder „schneller!“** | M | behoben | Runde 4 geprüft B: Tempo zeigt Prozent, Einheiten in Klartext |
| M-0075 | WI-19 | Taschenbalken | Fassungsvermögen sprang ohne Meldung von 30 auf 33 -> **Meldung, warum** | M | offen | B, Runde 1 |
| M-0076 | TX-01 | Kombo | „x10 KOMBO“ sagt nicht, was es bringt -> **„x10 = mehr Geld“** | M | behoben | B, Runde 2 geprüft B |
| M-0077 | WE-11 | Schrotthafen | Kram gleichmäßig verstreut wie ausgekippt -> **Gruppen und Gassen** | M | offen | B, Runde 1 |
| M-0078 | WE-54 | Gießerei | Keine Figur, Maschine oder Tier, das arbeitet -> **Kräne, Arbeiter-Roboter** | M | behoben | B, Schmied, Pfanne, Band bewegen sich, Runde 1 |
| M-0079 | HUD-35 | Geldkarte und Fenster | Zwei Zahlenformate („Tsd.“ oben, roh in Fenstern) -> **eines** | K | widerlegt | Runde 3: Fenster und Geldkarte kürzen beide ab 10 Tsd. |
| M-0080 | TX-02 | Zielzeile, Meldungen, Menü | „Upgrade“, „Tutorial“, „Skills“ -> **Kinderwörter** | K | gebaut-ungeprüft | D, „Talente“ und „Mach dich stärker“, Runde 15 |
| M-0081 | TX-24 | Taschenbalken | Wechselt von „Tasche 0/33“ zu „29/33 kg = $94“ -> **eine Schreibweise** | K | behoben | B, eine Schreibweise, Runde 1 |
| M-0082 | WE-09 | Start | Schild „SCHMIEDE“ überdeckt das Team-Ziel-Schild -> **versetzen** | K | behoben | B, Runde 2 geprüft B |
| M-0083 | MO-27 | Gießerei | Große flache Scheiben mit Loch, unklar was sie sind -> **erkennbares Ding** | K | behoben | B, entfernt, Runde 1 |
| M-0084 | MO-03 | Himmel und Schlote | Wolken und Rauch sind gestapelte weiße Kugeln -> **weiche Formen** | K | offen | B, Runde 1 |
| M-0085 | TX-29 | Docks | „FREI“ und Spielernamen aus Entfernung unlesbar -> **größere Schilder mit Bild** | K | offen | B, Runde 1 |
| M-0086 | MO-02 | Start | Startplatz ist eine blasse durchsichtige Scheibe -> **gestaltete Plattform** | K | behoben | B, bunte Ringplatte im Spiel gesehen, Runde 15 |
| M-0087 | MO-27 | Leuchtturm | Schräger Balken oben sieht wie ein kaputtes Rotorblatt aus -> **Lichtkegel** | K | behoben | B, Runde 2 geprüft B |
| M-0088 | GR-09 | Horizont | Harte Kante zwischen Himmel und Ferne, unten nur flaches Blau -> **Dunst und Wolkenmeer** | K | offen | B, Runde 1 |
| M-0089 | WE-42 | Himmel | Dunkle Seilbahn-Linie endet für das Auge im Nichts -> **sichtbare Masten** | K | offen | B, Runde 1 |
| M-0090 | TX-28 | Verkaufsstand | Katapult-Schild halb verdeckt („ATAPULT“) -> **frei stellen** | K | offen | B, Runde 1 |
| M-0091 | TX-10 | Schrotthafen | Namensschild „Niete“ ohne Erklärung, Zeichen überlappt Schrift -> **Sprechzeichen** | K | offen | B, Runde 1 |
| M-0092 | TX-01 | Optionen | „Ruhige Bilder“, „Wackeln“, „Sparmodus“ unklar -> **mit kleinem Bild erklären** | K | offen | B, Runde 1 |
| M-0093 | ZG-09 | Töne | Ton-Liste mit Auslösern fehlt -> **Liste für Nutzer-Test** | K | offen | D, Runde 1 |
| M-0094 | ST-07 | Konsole | Versions-Banner und Analyse-Zeilen im Normalbetrieb -> **aus** | K | offen | B, Runde 1 |
| M-0095 | TX-08 | Konsole | Server meldet „Overhaul 72“, Client „Overhaul 73“ -> **eine Version** | K | behoben | B, Konsole, Runde 1 |
| M-0096 | AN-01 | Drohnen-Station | Station zeigt keine Drohne (in Runde davor gesehen) -> **Drohne kreist** | K | offen | B, Runde 1 |
| M-0097 | MO-05 | Gold-Titan | Kuppel fast ohne Details (in Runde davor gesehen) -> **Nieten und Fenster** | K | offen | B, Runde 1 |
| M-0098 | TX-01 | Geldkarte | Beim Schneiden tröpfelt Geld ($2, $6) ohne sichtbaren Grund -> **kleine Münze an der Stelle** | K | offen | B, Runde 1 |
| M-0099 | SY-04 | Mehr-Fenster | Grünes Zeichen auf grüner, gelbes auf gelber Kachel -> **heller Kreis dahinter** | K | behoben | B, Runde 2 geprüft B |
| M-0100 | TX-02 | Bossbalken | „MK-I“ versteht kein Kind -> **„Stufe 1“** | K | behoben | B, „Stufe 1“, Runde 1 |
| M-0101 | HUD-11 | Titanwechsel | Drei Meldungen stapeln sich gleichzeitig (Schild, Luftschiff-Paket, neuer Titan) und verdecken die Mitte -> **höchstens eine große Meldung** | M | behoben | Runde 3 geprüft B: Schild oben, Banner darunter, Meldung unten; Mitte frei |
| M-0102 | ZG-13 | Optionen | Einstellungen (Ton aus, Sprache) sind nach dem Neustart weg -> **speichern** | S | widerlegt | D, Runde 2: PlayerSettingsService speichert und lädt sie |
| M-0103 | TX-07 | Schnellreise, Tod, Katapult | ZURUECK, WAEHLE, OEFFNEN, SAEURE -> **Umlaute** | M | behoben | D, Runde 1 |
| M-0104 | TX-04 | Englische Fassung | Reiter, Sammlung und „erst …“ halb deutsch -> **ganz englisch** | M | behoben | B, Runde 1 |
| M-0105 | TX-03 | Textbestand | SCRAP SMELTER / BEREIT, CLEAN-CLIP, TIN SPRINTER in der deutschen Fassung -> **deutsch oder entfernen** | M | behoben | D, Runde 2 geprüft D |
| M-0106 | TX-09 | Textbestand | Platzhalter „Label“ -> **Text oder entfernen** | K | widerlegt | Runde 3: die Felder mit „Label“ liegen in ausgeblendeten Kästen |
| M-0107 | TX-20 | Spielzeit-Meldung | Meldung heißt noch „Spielzeit-Geschenk“ -> **„Spielzeit-Bonus“** | K | behoben | D, Runde 1 |
| M-0108 | TX-25 | Aufgaben | „Noch 1 Tage“ möglich -> **„Noch 1 Tag“** | K | widerlegt | D, Runde 2: bei 1 Tag steht „Endet heute“ |
| M-0109 | TX-32 | Gießerei | „Erst Glutbrocken sammeln!“ wiederholt sich alle 2 Sekunden -> **einmal je 10 s** | K | behoben | D, Runde 2 geprüft D |
| M-0110 | SY-20 | Gebiete | Gebiete ohne eigenes Zeichen -> **drei Zeichen** | K | offen | B, Runde 1 |
| M-0111 | SY-26 | Mehr-Fenster | Neu Freigeschaltetes ohne Neu-Zeichen -> **Punkt „neu“** | K | offen | B, Runde 1 |
| M-0112 | ZG-19 | Shop und Mehr | Keine Taste zum Öffnen -> **eigene Tasten** | K | behoben | D, Runde 2 geprüft B |
| M-0113 | ST-07 | Workspace im Studio | Fremdes Beispielpaket „ReactiveUI“ liegt in der Welt -> **Nutzer entscheidet: behalten oder löschen** | K | behoben | Runde 3: drei Kopien entfernt, Nutzer hat die Wahl überlassen |
| M-0114 | KN-43 | Shop | Zwei schnelle Drücke kaufen zwei Stufen -> **kurze Sperre je Karte** | M | behoben | D, Runde 2 geprüft B |
| M-0115 | HUD-04 | Handy-HUD | Anzeigen bedecken 22,3 % des Bildes -> **höchstens 20 %** | K | offen | A, Runde 1 |
| M-0116 | HUD-23 | HUD | Randabstände 6, 10 und 22 Pixel -> **ein Abstand** | K | offen | A, Runde 1 |
| M-0117 | HUD-28 | HUD | Sechs Schriftgrößen -> **drei** | K | offen | A, Runde 1 |
| M-0118 | HUD-58 | Geldkarte, Bonus-Uhr | Sehen wie Knöpfe aus -> **flach, oder wirklich antippbar** | M | in Arbeit | B, Runde 1 |
| M-0119 | FE-34 | Fenster | Schließen per Daneben-Tippen und B ohne Ton -> **Klickton** | K | behoben | D, Runde 2 geprüft D |
| M-0120 | KN-26 | Aufgaben | „noch nicht“ tut beim Drücken nichts -> **Pfeil zum Ziel oder kein Knopf** | M | behoben | B, Runde 2 geprüft D |
| M-0121 | KN-18 | Shop | Kein Zeichen zwischen Druck und Serverantwort -> **kurz drehen** | K | offen | D, Runde 1 |
| M-0122 | EM-10 | Wegweiser | „SAMMLE SCHROTT (495m)“ schickt neue Spieler zu den Glutbrocken der fernen Gießerei -> **nur nahe Teile** | S | behoben | B, Runde 2 |
| M-0123 | TX-02 | Start-Bonus | „TUTORIAL ABGESCHLOSSEN“ -> **Kinderwörter** | K | behoben | D, Runde 2 |
| M-0124 | TX-10 | Schrotthafen | Antenne des Roboters liegt vor dem Namensschild -> **Schild höher** | K | behoben | D, Runde 2 |
| M-0125 | HUD-11 | Kampf | Teil-Schild mit Lebensbalken liegt hinter der Geldkarte und wird halb verdeckt -> **nicht unter Felder** | K | offen | B, Runde 2 |
| M-0126 | HUD-33 | Kampf | Schild-Ansage mit 12 Pixel Schrift -> **mindestens 14** | K | behoben | D, Runde 3 |
| M-0127 | KN-49 | Glücksrad | 99-R$-Knopf zeigt ohne angelegtes Produkt eine Entwickler-Meldung -> **Knopf verstecken** | M | behoben | D, Runde 3 |
| M-0128 | ST-07 | Workspace im Studio | Drei Kopien eines Messwerkzeugs „MainModule“ liegen in der Welt -> **Nutzer entscheidet: behalten oder löschen** | K | behoben | Runde 4: Nutzer hat das Löschen erlaubt, drei Kopien entfernt |
| M-0129 | MO-30 | Freie Docks | Elf freie Docks sind fast leere farbige Platten -> **Werkstatt mit Kran, Kisten oder Roboter** | M | behoben | B, Runde 4 |
| M-0130 | TX-21 | Sammlung | „Normal Mutation“ ist kein Deutsch -> **„Normal (1×)“** | K | behoben | D, Runde 4 |
| M-0131 | HUD-19 | Docks | Kontostand am Dock kürzte mit K und M, die Fenster mit Tsd. und Mio. -> **überall gleich** | K | behoben | D, Runde 4 |
| M-0132 | MO-31 | Freie Docks | Die drei blauen Klötze mitten auf dem Dock erklären sich nicht -> **als Sockel erkennbar machen** | M | behoben | Runde 5 geprüft B: Sockel tragen „KERN“ |
| M-0133 | TX-21 | Meldungen und Stationen | Über 20 Meldungen und Aufforderungen halb oder ganz Englisch („Upgrade Carry!“, „Supply Drop“) -> **Deutsch mit englischer Übersetzung** | S | behoben | D, Runde 6 |
| M-0134 | EF-28 | Schneiden | Strahl sprang auf Teile außerhalb des Bildes -> **sichtbare Teile zuerst** | M | behoben | D, Runde 6 |
| M-0135 | LE-03 | PC in Studio | 39 Bilder/s beim Stehen; Schatten sind nicht die Ursache (gemessen: 38 gegen 40) -> **auf echtem Gerät messen, dann gezielt senken** | M | offen | C, Runde 6 |
| M-0136 | LE-04 | Handy (S24 Ultra, Nutzer) | Spiel ruckelt; Deko-Bewegung brauchte fast zwei Drittel der Skriptzeit -> **gebündelt bewegen, Fernes seltener** | S | behoben | C, Runde 7 |
| M-0137 | TX-22 | Handy, Sprache Englisch | rund 300 Meldungen blieben Deutsch -> **übersetzt** | S | behoben | C, Runde 7 |
| M-0138 | TX-23 | Meldungen | Kästchen statt Zeichen (KERN EXTRAKTION, KRISTALL) -> **sicheres Zeichen** | S | behoben | C, Runde 7 |
| M-0139 | UI-31 | Handy oben | Sprung-Warnung, Schild und Kern-Anzeige lagen übereinander -> **ein Platz oben, Kern-Anzeige links** | S | behoben | D, Runde 7 |
| M-0140 | UI-32 | Titan-Leiste | langer Titan-Name abgeschnitten -> **Schrift passt sich an** | M | behoben | B, Runde 7 |
| M-0141 | GR-19 | Gold-Titan | überstrahlte das ganze Bild gelb -> **gedeckteres Gold, schwächere Lichter an der Figur** | S | behoben | B, Runde 7 |
| M-0142 | UI-33 | Handy unten | „Bag full“ liegt am Rand des Schneide-Knopfs -> **schmaler oder höher** | M | offen | B, Runde 7 |
| M-0143 | EM-03 | Start, Weg zum Titan | Leitpfeil führt zur Mitte des Titans; von dort ist kein Teil erreichbar (nächstes 19,9 bei Reichweite 18) -> **Pfeil zum nächsten schneidbaren Teil** | B | behoben | B, Handy-Simulation: an derselben Stelle leuchtet der Knopf, Runde 15 |
| M-0144 | SG-01 | Schneiden-Knopf | Reichweite wird zur Mitte eines Teils gemessen: man stößt am Titan an und der Knopf bleibt blass -> **zur Oberfläche messen** | B | behoben | B, Runde 15 |
| M-0145 | TX-01 | Titan-Ansage | „MK-I … Klasse: STANDARD — Ab in die Grube!“ versteht kein Kind, eine Grube gibt es nicht -> **„Schneide ihn in Stücke!“** | M | behoben | B, Runde 15 |
| M-0146 | WI-19 | Shop, Tasche | Shop zeigt „30 » 50“, die Geldkarte 33 kg -> **dieselben Zahlen** | S | behoben | B, „33 » 55“, Runde 15 |
| M-0147 | TX-29 | Nach dem Verkauf | „Tasche voll! Ab zum Verkauf“ steht noch, während „VERKAUFT!“ erscheint -> **verschwindet beim Verkaufen** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0148 | TX-05 | Luft-Balken, Serien-Sprüche | „AERIAL CHAIN“, „CUT-BONUS“, „DOUBLE SALVAGE“ englisch in der deutschen Fassung -> **deutsch** | M | behoben | B, Luft-Balken gesehen; Serien-Sprüche nur Code |
| M-0149 | HUD-11 | Kampf | Meldung „+Teil“ liegt auf dem Luft-Balken -> **darüber** | S | behoben | B, PC, 6 px Abstand |
| M-0150 | HUD-11 | Handy, Start | Team-Ziel-Schild liegt halb hinter der Geldkarte -> **frei sichtbar** | M | behoben | B, Schild vom Start ganz sichtbar, Handy-Simulation, Runde 15 |
| M-0151 | EM-20 | Start | Titan-Ansage verdeckt Figur, Weg und Knöpfe SHOP/MEHR -> **kleiner, weiter oben** | M | behoben | B, Ansage unter der Titan-Leiste, Figur frei, Runde 15 |
| M-0152 | TX-02 | Zielzeile | Entfernung „(87m)“ sagt einem Kind nichts -> **Pfeil genügt oder „weit/nah“** | K | behoben | B, Zielzeile beim neuen Spieler ohne Meter |
| M-0153 | EM-23 | Zielzeile | X schließt die einzige Anleitung, ein Kind drückt es weg -> **erst nach dem ersten Verkauf schließbar** | M | behoben | B, neuer Spieler: kein X vor dem ersten Verkauf |
| M-0154 | HUD-03 | Verkauf | Fliegende Münzen liegen auf der Geldkarte und verdecken Zahlen -> **hinter die Schrift** | K | gebaut-ungeprüft | D, Münzen fliegen zum Taschen-Bild, Runde 15 |
| M-0155 | FE-07 | Shop | Rotes X ragt über den Fensterrand -> **bündig** | K | behoben | B, X innerhalb des Rahmens, Runde 15 |
| M-0156 | EM-42 | Shop offen | „HIER!“-Blase bleibt neben dem offenen Shop stehen -> **beim Öffnen weg** | K | gebaut-ungeprüft | C, Blase bei offenem Shop weg, Runde 15 |
| M-0157 | AN-01 | Nach dem Abschneiden | Abgeschnittenes Teil klebt seitlich an der Figur -> **fliegt in den Rucksack** | K | offen | C, Runde 15 |
| M-0158 | SG-05 | Schneiden | Verdacht: erstes Halten des Knopfes bewirkte nichts, nicht wiederholbar -> **jeder Druck wirkt** | M | offen | E (Verdacht), Runde 15 |
| M-0159 | TI-01 | Erster Schnitt | Ein Teil braucht rund 3 s Halten ohne sichtbare Lebensanzeige am Teil -> **Balken am Ziel** | M | offen | Balken mit Name am Teil am PC gesehen (B), Handy ungeprüft; Runde 15 |
| M-0160 | FE-24 | Sammlung, Reiter TEILE | Teile der Rost-Krake (erster Titan) standen nicht im Album, nur Teile eines alten Roboters -> **16 Krakenteile mit eigener Form** | S | behoben | B, Handy-Simulation: Fangarm-Kacheln farbig, Runde 15 |
| M-0161 | WI-19 | Sammlung, Kopfzeile | „x / 18 gefunden“ und Bonus-Schwellen anders als beim Server (16) -> **gleich zählen** | S | behoben | B, „12 gefunden · noch 4 bis +50%“, Runde 15 |
| M-0162 | FE-07 | Sammlung | Kein Hinweis, dass man scrollen kann; die Liste endet an der Fensterkante -> **halbe Reihe sichtbar oder Pfeil** | K | behoben | B, dritte Reihe schaut unten hervor (Handy-Simulation), Runde 15 |
| M-0163 | FE-02 | Mehr-Fenster, Handy | Fenster reicht bis zur unteren Bildkante, Rand abgeschnitten -> **Abstand unten** | K | offen | C, Runde 15 |
| M-0164 | TX-01 | Geschenk | „Tag 7 ★ Kern“ erklärt nicht, was man bekommt; Tage ohne Bild -> **Bild je Belohnung** | M | behoben | B, Bild je Tag und "Titan-Kern" (Handy-Simulation), Runde 15 |
| M-0165 | TX-01 | Schneiden, Hitze-Anzeige | „GOLD = +30%“ versteht kein Kind -> **sagen, was zu tun ist** | M | behoben | B, „TRIFF DAS GOLD!“ beim normalen Schneiden, Runde 15 |
| M-0166 | TX-01 | Schneiden, Serien-Anzeige | „+2% KRAFT“ ist eine Zahl ohne Bedeutung -> **erst ab 10 % nennen, davor „SERIE!“** | K | behoben | B, „SERIE!“ beim normalen Schneiden, Runde 15 |
| M-0167 | MO-01 | Wiese, bunte Bäume | Rosa und orange Bäume sahen aus wie Kristallklötze -> **Baum mit Ästen und Blätterbüscheln** | M | behoben | B, r15 Vorher/Nachher Hügel, Runde 15 |
| M-0168 | WE-01 | Himmel | Flache goldene Scheiben schweben ohne erkennbaren Sinn -> **als Münzen erkennbar oder weg** | K | behoben | B, Münzen mit $ sichtbar, Runde 15 |
| M-0169 | WE-01 | Wiese, Boden | Hellgrüne Kreise sehen aus wie Flecken -> **weicher Übergang oder Form** | K | offen | B, unregelmäßige Flecken gebaut, vorderer Kreis noch rund; Runde 15 |
| M-0170 | KN-02 | Handy 667×375: Fenster-X (45), Sammlung-Reiter (43), Sprache (34), Schalter-Zeilen (46), Kauf-Feld (44) | Fenster werden auf 81–90 % verkleinert, Knöpfe fallen unter 48 Pixel -> **alle mindestens 48** | S | behoben | B, Messskript und Bild in der Handy-Simulation: X 51, Sprache 48, Zeilen 48, Kauf-Feld 48; Runde 15 |
| M-0171 | KN-03 | Optionen am kleinen Handy | Zeilen als Trefferflächen nur 2 Pixel auseinander -> **8 Pixel oder nur der Schalter als Fläche** | K | behoben | B, zwei Reiter, Zeilen 14 Pixel auseinander (Handy-Simulation), Runde 15 |
| M-0172 | FE-23 | Optionen | Neun gleichrangige Zeilen auf einmal -> **höchstens sieben oder zwei Gruppen** | K | behoben | B, TON vier Zeilen, BILD fünf Zeilen in zwei Spalten, Runde 15 |
| M-0173 | WE-12 | Startplatz | Unter der Zielscheibe ragt eine weiße rechteckige Wegplatte hervor -> **Weg endet rund oder hat Wegfarbe** | K | behoben | B, Weg endet unter der Scheibe, Runde 15 |
| M-0174 | SY-02 | Geschenk Tag 7 | Der Titan-Kern sieht wie eine gelbe Blume aus -> **eigenes Kern-Bild** | K | behoben | B, gezeichneter Kern statt Blume, Runde 15 |
| M-0175 | WE-20 | Verkaufsstand | Man läuft durch die vier dünnen Pfosten hindurch -> **fest, aber von der Kamera ignoriert** | K | gebaut-ungeprüft | C, Figur bleibt am Pfosten stehen (per Testskript bewegt), Runde 15 |
| M-0176 | ST-46 | Dock-Sockel | Eigener Sockel ohne Prüfung von Leben, Abstand und Häufigkeit -> **alles drei prüfen** | S | gebaut-ungeprüft | D, DockService._handleSocketPrompt, Runde 15 |
| M-0177 | ST-44 | Versorgungskiste | Belohnung ohne Abstandsprüfung (Kiste ist auf der neuen Insel abgeschaltet) -> **Abstand und Limit** | K | gebaut-ungeprüft | D, SupplyDropService, Runde 15 |
| M-0178 | ST-41 | Schnellreise | Meldung „Neue Inseln kommen bald!“ ohne Begrenzung auslösbar -> **Limit** | K | gebaut-ungeprüft | D, ZoneFastTravelService, Runde 15 |
| M-0179 | ST-16 | Speichern | Unlesbarer Eintrag (kein Tabellenwert) würde mit leerem Stand überschrieben -> **nicht schreiben** | M | gebaut-ungeprüft | D, DataService, Runde 15 |
| M-0180 | ST-55 | Server und Client | 32 Endlos-Schleifen ohne Fehlerschutz; ein Fehler legt das System bis zum Neustart still -> **Schleifenkörper in pcall** | M | gebaut-ungeprüft | D, 30 Schleifen über SafeLoop; Spiel läuft ohne neue Warnungen, Runde 15 |
| M-0181 | ST-05 | Konsole | Fehler „ContentId 203785492 failed“ ohne bekannte Ursache (nicht im Code, nicht in der Welt) -> **Quelle finden oder begründen** | K | offen | B, Konsole, Runde 15 |
| M-0182 | HUD-09 | Einblendung beim Aufsammeln (PC) | „+Fangarm“ lag über der Figur -> **unter die Figur** | K | behoben | B, zum Titan gelaufen und geschnitten, Runde 15 |
| M-0183 | TX-06 | Tod | Beutel ist leer, niemand sagt, dass die Teile am Todesort liegen -> **Hinweis nach dem Wiedereinstieg** | M | gebaut-ungeprüft | C, Tod per Testskript, Hinweis gesehen, Runde 15 |
| M-0184 | HUD-11 | Boss-Angriff | Zwei Warnschilder liegen übereinander, unlesbar -> **nur eines** | S | behoben | B, hingelaufen, Angriff kam von selbst, ein Schild, Runde 15 |
| M-0185 | HUD-12 | Titan-Teile | Namensschild „Fangarm 8“ bleibt stehen, auch am Startplatz -> **4 s nach dem letzten Treffer weg** | M | behoben | B, gelaufen, geschnitten, 6 s später kein Schild, Runde 15 |
| M-0186 | SG-08 | Schneiden | Sind die Teile in Reichweite weg, tut die gehaltene Taste nichts, ohne Hinweis -> **Pfeil zum nächsten Teil** | M | behoben | B, „NÄHER RAN!“ auch beim Halten, Runde 15 |
| M-0187 | KN-09 | Schneide-Knopf, Handy | Sägen-Bild verdeckt den ersten Buchstaben von „NÄHER RAN!“ -> **Bild weiter nach außen** | M | behoben | B, Handy-Simulation, Runde 15 |
| M-0188 | HUD-09 | Handy unten | Meldung beim Aufsammeln ragt in den Schneide-Knopf -> **schmaler** | M | behoben | B, Handy-Simulation, Runde 15 |
| M-0189 | TX-03 | Sprung | „Luft-Schnitt: 1.6× Schaden“ versteht kein Kind -> **kurz und ohne Kommazahl** | K | gebaut-ungeprüft | D, „Spring-Treffer“, G2 |
| M-0190 | HUD-14 | Geld-Feld | Schilder aus der Welt scheinen durch -> **deckend** | K | behoben | B, Runde 15 |
| M-0191 | HUD-11 | Nach dem Verkauf | Altes Schild „SYSTEME VERBESSERT“ liegt über „VERKAUFT!“ und dem Geld -> **auf der Insel weg** | M | behoben | B, verkauft, nur „VERKAUFT!“, Runde 15 |
| M-0192 | TX-03 | Teil abgeschnitten | „AB! $40“ liest sich wie „ab 40 Dollar“ -> **nur „+$40“** | K | behoben | B, Bild „AB! +$674“, G2 |
| M-0193 | HUD-11 | Boss-Angriff, Handy | Warnung abgeschnitten („SEISMISCHER SCHLAG —…“), „SPRINGEN“ fehlt, Schrift 12 -> **zwei Wörter, groß** | S | behoben | B, Warnung „MAGNET!“ groß und ganz (Beben und Laser nicht erneut gesehen), Runde 15 |
| M-0194 | TX-04 | Aufgabe geschafft | „QUEST FERTIG: …“ englisch, lang, zweizeilig klein -> **kurz: was es gibt und wo** | M | gebaut-ungeprüft | D, QuestService, Runde 15 |
| M-0195 | HUD-11 | Boss-Angriff | Warnung liegt über der Paket-Meldung, deren Text schaut darunter hervor -> **Meldung solange weg** | K | offen | B, Runde 15 |
| M-0196 | TX-27 | Titan-Ende | Schild versprach „Crate-Spin“ und sprach von „MVP“, Kisten gibt es nicht -> **Anteil und Geld, sonst nichts** | M | behoben | B, gesehen, Runde 15 |
| M-0197 | KN-06 | Titan-Ende, Handy | Übersicht lag über SHOP und MEHR -> **schmaler und tiefer** | S | behoben | B, Handy-Simulation: Karte zwischen den Knöpfen, Runde 15 |
| M-0198 | TX-11 | Titan-Wechsel | Vier Meldungen übereinander -> **nacheinander, „Zeit um“ gestrichen** | S | behoben | B, erst Übersicht, dann „SELTENER TITAN“, Runde 15 |
| M-0199 | TX-06 | Titan-Leiste | „Stufe 1V“ statt „Stufe 4“ -> **Ersetzung nach Länge** | S | gebaut-ungeprüft | D, MainHud, Runde 15 |
| M-0200 | KN-06 | Große Touch-Geräte | Sprung-Knopf lag auf SCHNEIDEN -> **Schneiden höher** | B | behoben | B, Simulation großes Gerät, beide Knöpfe getrennt (Finger ungeprüft), Runde 15 |
| M-0201 | TX-08 | Seltener Titan | „SELTENER TITAN GESPAWNT … (TIER IV) 3.5×“ -> **„SELTEN! Gibt 3.5× Geld!“** | M | gebaut-ungeprüft | D, CoopEventConfig, Runde 15 |
| M-0202 | TX-03 | Titan-Namen | „Abyssal Colossus“, „Solar Behemoth“ -> **deutsche Namen** | M | behoben | B, „Tiefsee-Koloss“ in der Leiste, Runde 15 |
| M-0203 | TX-03 | Docks | „AUTOMATED FOUNDRY DOCK“, „SCHILD: ONLINE“ -> **„DOCK STUFE 2“, „GESCHÜTZT“** | M | behoben | B, Schild-Texte im laufenden Spiel gelesen, Runde 15 |
| M-0204 | TX-03 | Titan-Herz | „LOCKED (2/12)“ -> **„ERST NOCH 10 TEILE!“** | S | behoben | B, „ERST NOCH 10 TEILE!“ im laufenden Spiel gelesen, Runde 15 |
| M-0205 | TX-02 | Treffer-Zahlen | „KRIT“ -> **„SUPER“** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0206 | TX-02 | Titan-Leiste | „TIER IV“ -> **„SELTEN“** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0207 | TX-01 | Bonus-Feld | „Bonus: lauf los!“ erklärt nicht, warum die Uhr steht -> **sagen, was zählt** | K | offen | B, Runde 15 |
| M-0208 | SP-01 | Titan-Folge | Nach entkommenen Titanen kommt ein stärkerer; Anfänger schafft ihn nie -> **erst nach Sieg steigen** | M | gebaut-ungeprüft | D, Stufe steigt nur nach Sieg, sinkt nach Flucht (G2) |
| M-0209 | TX-03 | Geschenk | „Heutige Daily-Belohnung bereits abgeholt!“ -> **„Heute schon geholt!“** | M | gebaut-ungeprüft | D, Runde 15 |
| M-0210 | TX-19 | Talente | Dieselbe Sache heißt „Skill-Punkt“ und „Talente“ -> **überall „Talent-Punkt“** | M | gebaut-ungeprüft | D, Runde 15 |
| M-0211 | TX-19 | Aufgaben-Lohn | „Quest-Belohnung“ im Fenster „Aufgaben“ -> **„Aufgabe: …“** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0212 | TX-23 | Gesperrter Knopf | „Noch zu! noch 2x verkaufen“ -> **„Erst noch 2x verkaufen!“** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0213 | HUD-11 | Fenster offen | Meldung nach dem Abholen liegt über der Titan-Leiste, zweizeilig -> **einzeilig, kurz** | K | behoben | B, Handy-Simulation: Meldung deckt den Balken ganz ab, Runde 15 |
| M-0214 | TX-26 | Sammlung | „25 gefunden“ stand auch bei KERNE, wo nichts gefunden war -> **„Alles zusammen: 25“** | M | behoben | B, Sammlung: „13 von 34“ gesehen |
| M-0215 | TX-04 | Englisch | Neue Übersetzungen standen in der falschen Liste und griffen nie -> **in die Muster-Liste** | S | behoben | B, Welt auf Englisch geprüft, Runde 15 |
| M-0216 | TX-04 | Englisch, Welt | Teile-Namen, Docks und Orts-Schilder blieben deutsch -> **übersetzt** | M | behoben | B, Welt auf Englisch geprüft, Runde 15 |
| M-0217 | TX-03 | Sammlung Farben | „Abyssal“ -> **„Tiefsee“** | K | behoben | B, Sammlung Farben: „Tiefsee“ gesehen |
| M-0218 | TX-02 | Sammlung Farben | „(1.2x)“ ohne Erklärung -> **„1,2× Geld“** | K | behoben | B, Sammlung neu gesehen |
| M-0222 | TX-05 | Aufgabe | „(Aerial Cut)“ im deutschen Satz -> **gestrichen** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0223 | TX-04 | Englisch, Welt | „FREI“, „DEIN DOCK“, „KRAN 1“ noch deutsch -> **übersetzt** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0224 | TX-07 | Meldung | „VORUEBERGEHEND“ -> **„VORÜBERGEHEND“** | K | gebaut-ungeprüft | D, Runde 15 |
| M-0226 | TX-20 | Überall | „Stufe“ heißt Titan-Stärke, Aufwertung und Dock -> **verschiedene Wörter** | K | offen | B, Runde 15 |
| M-0227 | TX-23 | Meldungen | Fast jede Meldung endet mit „!“ -> **nur bei Gefahr und Erfolg** | K | offen | B, Runde 15 |
| M-0228 | TX-24 | Shop | „16 » 19 Zieh-Weite“ ohne Einheit -> **Balken oder Einheit** | K | behoben | B, „Meter Zieh-Weite“, hd_1080, Runde 15 |
| M-0229 | TX-29 | Team-Ziel-Tafel | Vom Start aus nicht lesbar -> **größere Schrift** | K | offen | B, Runde 15 |
| M-0230 | FE-19 | PC 1920×1080 | Anzeige und Fenster wirken winzig -> **mitwachsen** | M | behoben | B, hd_1080: Fenster, Geld-Feld, Titan-Balken und Knöpfe wachsen mit, Runde 15 |
| M-0231 | FE-03 | Shop | B öffnet, schließt aber nicht -> **B schließt** | K | behoben | B, Runde 15 |
| M-0232 | ST-48 | Abzeichen | „Titan besiegt“ auch beim Entkommen -> **nur bei Sieg** | S | behoben | B, Konsole nach Ablauf ohne Abzeichen |
| M-0233 | TX-18 | Shop MAX | Tasche 2700, Anzeige 2970 -> **dieselbe Zahl** | M | behoben | B, Runde 15 |
| M-0234 | TX-18 | Sammlung | „Alles zusammen: 61“ bei 34 Karten -> **„13 von 34“** | S | behoben | B, Runde 15 |
| M-0235 | FE-11 | Sammlung Kerne | „Noch offen“ sagt nicht, was zu tun ist -> **„Hol den Kern!“** | M | behoben | B, Runde 15 |
| M-0236 | FE-12 | Shop MAX | Tempo zeigt nackte „39“ -> **Gewinn in Prozent** | K | behoben | B, Shop MAX: „+144%“ |
| M-0237 | ST-30 | Code-Feld | Einlösen bei leerem Feld tut nichts -> **Feld wird aktiv** | K | behoben | B, Fokus gemessen |
| M-0238 | TX-20 | Dock-Hinweis | „HANGAR TIER 4“, Wort unbekannt -> **„DOCK STUFE 4“** | M | gebaut-ungeprüft | D |
| M-0239 | FE-22 | Geschenk | „Morgen wieder“ ohne Restzeit -> **Uhr zeigen** | K | behoben | B, „Neues Geschenk in 10 Std“, Runde 15 |
| M-0240 | FE-16 | Aufgaben Woche | „Noch 7 Tage“ und Bild wirken verrutscht -> **mittig anordnen** | K | behoben | B, Zeit links, Bild rechts, hd_1080, Runde 15 |
| M-0241 | ST-54 | Schneide-Regeln | Daten gegangener Spieler bleiben liegen -> **beim Verlassen löschen** | M | gebaut-ungeprüft | D, Code-Frage, CutRulesService |
| M-0242 | FE-29 | Event-Banner Handy | Abgeschnitten, Geld-Feld liegt darauf -> **schmal, zweizeilig** | S | behoben | B, Simulation |
| M-0243 | TX-04 | Englisch, Event | Event-Name und Untertitel blieben deutsch -> **übersetzt** | K | gebaut-ungeprüft | D |
| M-0244 | EM-23 | Schneide-Knopf | „Näher ran“ verschwindet nach 1 Sekunde, Halten bleibt dann stumm -> **steht, solange man drückt** | S | behoben | B, neuer Spieler am Start |
| M-0245 | FE-29 | Meldungen Handy | Schild-Warnung und Goldregen liegen übereinander und auf der Geldkarte -> **untereinander und schmaler** | S | gebaut-ungeprüft | C, Meldungen per Testskript ausgelöst |
| M-0246 | HUD-03 | Hinter dem Titan | Kamera steckt im Titan, Figur und Weg kaum zu sehen -> **Titan durchsichtig, wenn er die Sicht verdeckt** | S | gebaut-ungeprüft | C, Figur per Testskript hinter den Titan gestellt: Figur und Weg sichtbar |
| M-0247 | TX-02 | Schneiden | „+24% KRAFT · ÜBERHITZT!“ versteht ein Kind nicht -> **ein Bild oder ein Wort** | M | gebaut-ungeprüft | B für „STÄRKER“; „ZU HEISS!“ noch nicht ausgelöst |
| M-0248 | HUD-03 | Schneiden Handy | „AB! $36“ und Serien-Balken liegen über dem Bonus-Feld -> **tiefer und kleiner** | M | behoben | B, Handy-Simulation: „AB!“ links unten, Serie links vom Bonus-Feld, Runde 15 |
| M-0249 | FE-29 | Goldregen | „+Goldzahnrad“ steht riesig vor der Figur -> **klein über der Geldkarte** | K | gebaut-ungeprüft | D, kleiner und nie über Fenstern |
| M-0250 | FE-29 | Shop offen | „VERKAUFT!“ und „+Teil“ liegen über dem Fenster -> **nicht über Fenster legen** | M | behoben | B, Shop nach dem Schneiden |
| M-0251 | FE-29 | Shop offen | Serien-Zahl und Hitze-Balken liegen quer über den Karten -> **bei offenem Fenster weg** | S | behoben | B, Shop direkt nach dem Schneiden |
| M-0252 | TX-06 | Meldung | „Im Bazaar-Terminal abholen!“, das es nicht gibt -> **Meldung abschalten** | S | gebaut-ungeprüft | D, ContractService |
| M-0253 | ST-07 | Test-Befehl | /resetprofile setzt den Magnet nicht zurück -> **auch Magnet** | K | gebaut-ungeprüft | D, nur für Tests |
| M-0254 | FE-19 | Geschenk | Das Häkchen am abgeholten Tag ist winzig und blass -> **großes Häkchen** | K | behoben | B, großes Häkchen, hd_1080, Runde 15 |
| M-0255 | TX-02 | Geschenk Tag 7 | „Titan-Kern“: was man damit macht, steht nirgends -> **ein Satz oder Geld-Wert** | K | behoben | B, „bringt Geld!“, hd_1080, Runde 15 |
| M-0256 | FE-03 | Aufgaben | „noch nicht“ steht wie ein Knopf da, tut aber nichts -> **als Fortschritt zeigen, nicht als Knopf** | K | behoben | B, blasser Text ohne Rahmen, hd_1080, Runde 15 |
| M-0257 | HUD-03 | Schneiden Handy | Der Zeit-Strich unter „SERIE!“ liegt neben der Hitze-Leiste und wirkt wie ein Teil davon -> **mehr Abstand** | K | offen | B, Handy-Simulation |
| M-0258 | KN-12 | Handy, alle Knöpfe | Beim Drücken wird der Knopf größer statt einzusinken („drüber“ überschreibt „gedrückt“) -> **sinkt ein** | M | behoben | C, Maus im Handy-Format: Größe 0,93 beim Halten, Runde 15 |
| M-0259 | TX-02 | Meldungen | „Zu wenig Cash“ mischt Englisch in deutsche Sätze -> **„Nicht genug Geld“** | M | behoben | B, Fenster Stil, Runde 15 |
| M-0260 | KN-02 | Aufgaben Handy | „Abholen!“ nur 44 hoch -> **mindestens 48** | M | behoben | B, Handy-Simulation: 49,9 gemessen |
| M-0261 | KN-03 | Aufgaben, Reiter | Nur 4 Pixel Abstand zwischen den Reitern -> **mindestens 8** | K | behoben | B, Handy-Simulation: Abstand gut 8 Pixel, Runde 15 |
| M-0262 | KN-17 | Menüs | Neu dazugekommene Dinge haben kein „neu“-Zeichen -> **Punkt oder Wort** | K | offen | B, Handy-Simulation |
| M-0263 | KN-18 | Kaufknöpfe | Nach dem Druck kein „wartet“-Zustand -> **kurz abgedunkelt** | K | offen | D, ShopWindow.luau |
| M-0264 | KN-30 | Geschenk | Langer Satz im Knopf (5 Wörter) sieht drückbar aus -> **als Textzeile** | K | behoben | B, Geschenk-Fenster: Wartezeit ist Text, Runde 15 |
| M-0265 | KN-32 | Sammlung Handy | Namen nur 13,4 Pixel -> **mindestens 14** | K | behoben | C, Messskript: kein Kartentext mehr unter 14 Pixel, Runde 15 |
| M-0266 | TX-03 | Titan-Kampf | „PHASE 2 // OVERCHARGE SURGE!“ auf Englisch -> **deutsch** | M | gebaut-ungeprüft | D, BossPhaseConfig |
| M-0267 | TX-19 | Dock-Schild | „$ 10 Mio.“, im HUD „$10,0 Mio.“ -> **gleiche Schreibweise** | K | behoben | B, Schild und Anzeige „$15,1 Mio.“, Runde 15 |
| M-0268 | TX-28 | Dock-Schild | Zweites Namensschild steckt halb hinter dem großen Schild -> **nur eines oder höher** | K | behoben | B, Kamera vor Dock 1: nur noch ein Schild, Runde 15 |
| M-0269 | TX-19 | Meldungen | Geld heißt mal „Geld“, mal „Cash“ -> **überall „Geld“** | K | gebaut-ungeprüft | D, alle Texte per Skript geändert; Meldungen nicht ausgelöst |
| M-0270 | TX-21 | Meldungen | „Nicht genug Geld“ und „Quest noch nicht abgeschlossen“ sagen nicht, was man tun soll -> **ein Tipp dazu** | K | behoben | B, Talente: „Keine Talent-Punkte. Besiege einen Titan!“, Runde 15 |
| M-0271 | TX-14 | Meldungen | 6 Meldungen und 9 Banner hatten mehr als 8 Wörter, teils Englisch -> **kurz und deutsch** | M | gebaut-ungeprüft | C für die Zählung per Skript; im Spiel noch nicht ausgelöst |
| M-0272 | TX-13 | Meldungen | Jede Meldung stand nur 2,5 s, egal wie lang -> **halbe Sekunde je Wort, höchstens 4** | M | behoben | C, gemessen 2,49 s bei 5 Wörtern, Runde 15 |
| M-0273 | ST-16 | Speichern | Stand mit falschen Feldarten wird bereinigt und zurückgeschrieben -> **Original vorher sichern** (Roblox behält alte Versionen) | K | offen | C, Lade-Funktion direkt aufgerufen |
| M-0274 | ST-29 | Titan-Schild | „Zerschneide die Kristalle!“, aber kein Pfeil zu den Kristallen -> **Zielpfeil auf den nächsten Kristall** | S | widerlegt | Pfeil und Zielzeile erscheinen: PC, Handy vorn, Handy seitlich; ich hatte ihn übersehen |
| M-0275 | ST-37 | Meldung | „SCHILD AN!“ bleibt stehen, wenn der Titan weg oder neu ist -> **mit dem Titan ausblenden** | M | widerlegt | Alter Titan lebte im Countdown noch; nach dem Wechsel weg; neuer Titan unter 60 % hat echtes Schild |
| M-0276 | FE | Sieg-Tafel | Beute-Meldung liegt quer über „TITAN BESIEGT!“ -> **Meldungen warten, solange die Tafel steht** | M | gebaut-ungeprüft | C: Sieg-Tafel und Beute-Meldung ausgelöst, Meldung bleibt weg |
| M-0277 | FE | Shop am Handy | Meldung liegt über den Werten im Shop -> **bei offenem Fenster nach oben** | M | gebaut-ungeprüft | C: Meldung, dann Shop geöffnet, Meldung rückt nach oben |
| M-0278 | ST-29 | Beute | Herumliegende Beute schiebt die Figur weg, nach dem Aufwachen 3× unter der Insel gemessen -> **Beute ist für Figuren durchlässig** | B | gebaut-ungeprüft | C: 10 Tode mit 32 Beuteteilen, jedes Mal am Start |
| M-0279 | SG | Startplatz | Große Beute-Klötze füllen beim Aufwachen das Bild -> **kleiner oder weiter weg** | M | offen | C, Handy-Simulation |
| M-0280 | SG | Titan-Schild | Derselbe Hinweis steht zweimal (oben und unten) -> **nur einmal** | K | behoben | B, echter Schild im Kampf am Handy: nur ein Hinweis, Runde 15 |
| M-0281 | TX-19 | Stil | Meldung nannte die Farbe „Molten Gold“, die Karte „Gold“ -> **gleicher deutscher Name** | K | gebaut-ungeprüft | C für das Finden; neue Meldung noch nicht ausgelöst |
| M-0282 | SY-03 | Symbole | Säge ist bei 24 Pixeln nur ein grauer Knäuel -> **weniger Zacken, dickere Form** | K | offen | C, Symbol-Prüftafel |
| M-0283 | SY-15 | Talente | Magnet-Bild für Tarnzeit, Schuh für Kern-Tempo, Säge für Schmiede und Stärke -> **je eigenes Bild** | M | offen | D, ShopIcons |
| M-0284 | SY-16 | Talente | Zwei Krabben unterscheiden sich nur in der Farbe und passen nicht zum Wort -> **eigene Formen** | M | offen | C, Symbol-Prüftafel |
| M-0285 | SY-21 | Beute | Beutearten haben kein eigenes Zeichen -> **kleines Bild je Art in der Meldung** | K | offen | B, Einsammel-Meldung |
| M-0286 | SY-19 | Sammlung | Acht Fangarme zeigen dasselbe Bild -> **Nummer oder Farbe ins Bild** | M | offen | C, Sammlung |
| M-0287 | KN-32 | Stil, Titel | Bedingung unter der Titelkarte nur 12,9 Pixel -> **mindestens 14** | K | behoben | B, Handy-Simulation, Runde 15 |
| M-0288 | TX-19 | Stil, Titel | „6+ Skills freischalten“, das Fenster heißt „Talente“ -> **gleiches Wort** | K | behoben | B, „6+ Talente holen“, Runde 15 |
| M-0289 | SY-20 | Gebiete | Hafen und Gießerei haben nur Schrift mit Zahnrad-Zeichen -> **eigenes Bild je Gebiet** | M | offen | C, Schilder ausgelesen |
| M-0290 | HUD-06 | Anzeige | Ansage-Meldung lag am kleinen Handy auf dem Knopf „MEHR“ -> **daneben** | schwer | behoben | B, Handy-Simulation, Runde 15 |
| M-0291 | HUD-33 | Ereignis | Ereignis-Anzeige in 12 Pixeln, am Handy kaum lesbar -> **15 Pixel** | mittel | behoben | B, Handy-Simulation, Runde 15 |
| M-0292 | HUD-42 | Tasche | Rucksack-Balken sprang -> **füllt sich weich** | klein | gebaut-ungeprüft | D, Bewegung nicht auf Standbild prüfbar |
| M-0293 | HUD-48 | Tasche | Bei 32 von 33 kg stand nicht „voll“, obwohl nichts mehr passte -> **ab 95 % voll** | mittel | behoben | B, „VOLL! Verkaufe $138“, Runde 15 |
| M-0294 | HUD-53 | Ziel | Volle Tasche, aber unten stand „Kaufe jetzt: Tasche“ -> **„Voll! Ab zum Verkauf“** | schwer | behoben | B, Handy-Simulation, Runde 15 |
| M-0295 | TX-19 | Kampf | Englisch „SHIELD BREAK“ im deutschen Spiel -> **„SCHILD WEG“** | mittel | gebaut-ungeprüft | D, Leiste nach der Änderung nicht ausgelöst |
| M-0296 | HUD-07 | Kampf | Meldung lag auf der Bonus-Leiste unten -> **Meldung rutscht darüber** | mittel | gebaut-ungeprüft | D, Lage nach der Änderung nicht ausgelöst |
| M-0297 | TX-19 | Kampf | Meldung „Schild-Pylon … Season-XP“, die Anzeige sagt „Kristalle“ -> **gleiches Wort** | klein | gebaut-ungeprüft | D, neue Meldung noch nicht ausgelöst |
| M-0298 | TX-06 | Kampf | „[ÜBERLADEN] Titan-Kanonenmodul gedroppt!“: lang und halb Englisch -> **„Linke Kanone ab! Heb sie auf!“** | mittel | gebaut-ungeprüft | D, neue Meldung noch nicht ausgelöst |
| M-0299 | HUD-04 | Anzeige | Am kleinen Handy bedecken die Anzeigen 31 % des Bildes -> **kleiner, höchstens 20 %** | mittel | in Arbeit | B, Handy-Simulation iPhone 7 (666x374): Ruhezustand ohne Dev-Knopf, Touch-Stick und Meldungen jetzt 23,5 %; Ziel 20 % noch nicht erreicht; Rest sind Geldkarte, Schnell-Knöpfe und Geschenk-Feld (Runde Bilderbuch-Start) |
| M-0300 | HUD-01 | Anzeige | Acht bis neun Dinge gleichzeitig -> **höchstens sieben** | mittel | behoben | B, am Dock sieben Dinge (Handy-Simulation); im Kampf noch mehr, siehe M-0307 |
| M-0301 | HUD-23 | Anzeige | Randabstände 10, 12 und 14 Pixel -> **überall gleich** | klein | offen | C, Messskript |
| M-0302 | HUD-24 | Anzeige | Eckenrundung 10 und 12, Randstärke 1,5 bis 3, fünf Schriftgrößen -> **eine Regel** | klein | offen | C, Messskript |
| M-0303 | HUD-43 | Anzeige | Ereignis- und Kampf-Leisten schalten hart an und aus -> **kurz hereinfahren** | klein | offen | D, MainHud |
| M-0304 | HUD-55 | Anzeige | Schneide-Knopf steht auch am Dock, wo es nichts zu schneiden gibt -> **dort ausblenden** | klein | behoben | B am Dock, C nahe am Titan (Teleport), Handy-Simulation, G2 |
| M-0305 | HUD-59 | Ereignis | Ereignis-Anzeige hat nur Text, kein Bild -> **Zeichen oder Bild je Ereignis** | klein | offen | B, Handy-Simulation |
| M-0306 | ST-01 | Konsole | Beim Start eine Warnung zu Asset 203785492 (falscher Typ), Herkunft nicht gefunden -> **Quelle finden** | K | offen | B, Konsole |
| M-0307 | HUD-02 | Kampf | Im Kampf über sieben Dinge: Serie, Hitze-Leiste, Schneide-Knopf, Zahlen, Beute-Zeile -> **Serie und Zahlen zusammenlegen** | mittel | offen | B, Handy-Simulation, G2 |
| M-0308 | EF-10 | Schneiden | „AB! $22“ dreimal übereinander auf der Figur, unlesbar -> **eine hochzählende Zahl** | mittel | behoben | B, „AB! $127“, Handy-Simulation, G2 |
| M-0309 | SP-01 | Titan-Stufe | Nach dem ersten Sieg kam jede Stufe bis 5 zufällig, auch für Neue -> **eine Stufe je Sieg** | schwer | gebaut-ungeprüft | D, TitanSpawnerService |
| M-0310 | ST-01 | Starterpaket | Angebot wird vom Server gesendet, nichts zeigt es an -> **Entscheidung des Nutzers: zeigen oder abschalten** | mittel | behoben | B, Vorschau in Studio (Handy-Simulation und 1080p); Nutzer: „Bau ein Fenster“. Echte Spieler erst mit Artikel-Nummer |
| M-0311 | SY-01 | Talente | Vier Talente nutzten das Bild eines anderen Dings (Säge, Magnet, Schuh, zwei gleiche Krabben) -> **je ein eigenes Bild** | mittel | behoben | B, alle drei Reiter am Handy-Simulator, G2 |
| M-0312 | SY-01 | Aufgaben, Suche | Statt eines Bildes ein leerer gelber Balken mit Stern -> **gezeichnete Goldschraube auf dunklem Grund** | mittel | behoben | B, Handy-Simulator, G2 |
| M-0313 | FB-01 | Geschenk, Quest, Kauf | Fenster und Geld änderten sich erst, nachdem der Spielstand geschrieben war; wirkte wie ein toter Knopf -> **erst anzeigen, dann speichern (15 Stellen)** | schwer | gebaut-ungeprüft | D, Reihenfolge in 11 Diensten |
| M-0314 | FB-02 | Tagesgeschenk | Nach „Abholen!“ keine Meldung, was man bekam -> **Meldung „★ Geschenk! +$“** | mittel | gebaut-ungeprüft | D; Studio-Profil hat für heute schon abgeholt |
| M-0315 | TX-01 | Stil, Titel | „14 verschiedene Teile gefunden“ abgeschnitten -> **„14 Teile gefunden“** | mittel | behoben | B, Handy-Simulator, G2 |
| M-0316 | SP-02 | Stil, Titel | Titel für den abgeschalteten Scrap-Pass angeboten -> **ausblenden** | mittel | behoben | B, Handy-Simulator, G2 |
| M-0317 | HUD-03 | Kampf | „Tasche voll!“ bei 29/33, Ziel-Leiste sagte „Kaufe jetzt: Tasche“ -> **ab 85 % „Ab zum Verkauf!“** | schwer | behoben | B, Handy-Simulator, G2 |
| M-0318 | HUD-04 | Kampf | „NÄHER RAN!“, obwohl die Figur am Titan steht -> **„GEH HERUM!“** | mittel | behoben | B, Handy-Simulator, G2 |
| M-0319 | HUD-05 | Starterpaket | Fenster blieb bei Taste B oder an einer Station unter dem neuen Fenster liegen -> **jedes Öffnen schließt es** | schwer | behoben | B, G2; eigener Fehler, vor dem Sichern gefunden |
| M-0320 | HUD-06 | Handy, Schneiden | Geld-Zahl lag halb hinter dem Starterpaket-Knopf -> **Zahl weiter zur Mitte** | mittel | behoben | B, Handy-Simulation: Zahl über der Figur, G2 |
| M-0321 | ST-02 | Starterpaket | Ohne Artikel-Nummer kann niemand kaufen -> **Nutzer legt den Artikel an und nennt die Nummer** | mittel | offen | D, Monetization.StarterPack.id = 0 |
| M-0322 | HUD-07 | 1080p | Titan-Leiste, Taschen-Zeile und Bonus sind am großen Bildschirm sehr klein -> **Anzeige mit der Bildschirmgröße mitwachsen lassen** | mittel | behoben | B, 1920x1080: Geld-Karte, Knöpfe, Bonus größer (Faktor bis 1,5); Titan-Leiste siehe M-0326 |
| M-0323 | HUD-08 | 1080p | Zahnrad überdeckte die Bonus-Zeile -> **Bonus-Zeile wächst mit** | schwer | behoben | B, G2; eigener Fehler durch M-0322 |
| M-0324 | HUD-09 | 1080p, Schneiden | „TRIFF DAS GOLD“-Leiste lag auf dem Schneide-Knopf -> **wächst und wandert mit** | schwer | behoben | B, 1920x1080, G2 |
| M-0325 | TX-02 | volle Tasche | „Zu schwer … größere Tasche im Shop“ widersprach „Ab zum Verkauf“ -> **„Tasche voll! Erst verkaufen.“** | mittel | behoben | B, G2 |
| M-0326 | HUD-10 | 1080p | Schrift in der Titan-Leiste bleibt klein (etwa 14 px bei 1080p) -> **größere Schrift** | klein | offen | B, 1920x1080, G2 |
| M-0327 | FB-03 | Verkaufen | Banner zeigte „+$46“ statt der vollen Summe, zweites deckte erstes zu -> **eine hochzählende Summe** | schwer | behoben | B, „+$293“, Handy-Simulation, G2 |
| M-0328 | HUD-11 | Verkaufen, Handy | „VERKAUFT!“ verdeckte Geld-Karte und Titan-Leiste -> **kleiner und tiefer** | mittel | behoben | B, G2 |
| M-0329 | WE-01 | Dock | Kran, Kiste, Schaltpult, Lampe und Trichter verdeckten die Sockel -> **Dock neu: freie Fläche** | schwer | behoben | B, Vorher/Nachher vom selben Punkt, G2 |
| M-0330 | WE-02 | Dock | Blauer Schutzkasten über den Sockeln, obwohl es keine Raubzüge gibt -> **entfernt** | schwer | behoben | B, G2 |
| M-0331 | VE-01 | Dock | Nicht erkennbar, wohin ein Kern gehört und wozu -> **Schild „TITAN-KERN = GELD“ und gelbe Ringe** | mittel | behoben | B, G2 |
| M-0332 | TX-03 | Dock, Verkaufsfeld | Schrift auf dem grünen Feld am Handy unlesbar -> **Zeichen größer oder Schild daneben** | klein | offen | B, G2 |
| M-0333 | ST-03 | Konsole | Dreimal „Asset type does not match“ (Kennung 203785492) beim Start -> **Quelle finden und entfernen** | klein | offen | B, Konsole, G2 |
| M-0334 | FX-02 | Kampf, Kern offen | Pinke Fläche verdeckt kurz ein Drittel des Bildschirms -> **Effekt kleiner oder durchsichtiger** | schwer | gebaut-ungeprüft | große Scheiben blass, G2 |
| M-0335 | WE-03 | Dock, Kern tragen | Zielstrahl verdeckte Sockel und Schilder -> **dünner, am Dock ausgeblendet** | schwer | behoben | B, G2 |
| M-0336 | FX-03 | Kern tragen | Eigene Figur leuchtete weiß durch alles -> **nur gelber Umriss** | mittel | behoben | B, G2 |
| M-0337 | MO-01 | Dock, Sockel | Gewöhnlicher Kern war ein weißer Fleck -> **orange und größer** | schwer | behoben | B, G2 |
| M-0338 | HUD-12 | Dock | „SCHILD AN!“ stand fern vom Titanen über den Schildern -> **nur an der Grube** | mittel | behoben | B, G2 |
| M-0339 | TX-04 | Kampf | „CRITICAL BREACH“ auf Englisch -> **„VOLLTREFFER“** | mittel | gebaut-ungeprüft | D, G2 |
| M-0340 | HUD-13 | Kern offen | Titan-Balken blieb leer -> **zeigt Leben des Kerns** | mittel | behoben | B, G2 |
| M-0341 | TX-05 | Meldungen | Meldungen mit „+“ am Anfang waren gequetscht und abgeschnitten -> **nur kurze Zeilen klein** | schwer | behoben | B (Meldung per Testskript), G2 |
| M-0342 | HUD-14 | Sieg | Zwei Sieg-Tafeln gleichzeitig -> **eine** | klein | behoben | B, Handy-Simulation, G2 |
| M-0343 | WE-04 | Arena | Teile alter Titanen bleiben liegen -> **nach kurzer Zeit wegräumen** | mittel | offen | B, G2 |
| M-0344 | TX-06 | Kern tragen | „Tasche voll! Ab zum Verkauf“, obwohl der Kern zum Dock soll -> **Meldung nennt das Dock** | mittel | gebaut-ungeprüft | D, G2 |
| M-0345 | HUD-15 | Kampf | Zwei Banner lagen übereinander -> **Ansage rückt darunter** | schwer | gebaut-ungeprüft | D, G2 |
| M-0346 | VE-02 | Insel | Lila Winkel auf dem Boden, Sinn nicht erkennbar -> **erklären oder entfernen** | klein | gebaut-ungeprüft | D, Wegpfeile immer blau, G2 |
| M-0347 | HUD-16 | Dock | Tafel am Roboter wiederholt das Torschild -> **Tafel weg** | klein | offen | B, G2 |
| M-0348 | TX-07 | Kern tragen | „KERN EXTRAKTION — ZUM DOCK“, klein und zweizeilig -> **„KERN! Bring ihn zum Dock“** | mittel | behoben | B, G2 |
| M-0349 | TX-08 | Kampf | „BAUCH-TRESOR-DROPS“ versteht kein Kind -> **„3× Extra-Beute“** | klein | gebaut-ungeprüft | D, G2 |
| M-0350 | HUD-17 | Kampf, Handy | Serien-Zähler lag auf den Kampf-Bannern -> **an den rechten Rand** | schwer | behoben | B, G2 |
| M-0351 | HUD-18 | Kampf, Handy | „+Fangarm“ lag quer über „AB! $“ -> **am Handy weg** | mittel | behoben | B, G2 |
| M-0352 | HUD-19 | Kampf, Handy | Luft-Schnitt-Zeile verschwand unter dem Schneide-Knopf -> **kleiner, nach links** | schwer | behoben | B, G2 |
| M-0353 | HUD-20 | Sieg | Meldung lag quer über „TITAN BESIEGT!“ -> **wartet** | schwer | behoben | B (Meldung per Testskript), G2 |
| M-0354 | TX-09 | Kern offen | „Säure steigt — hoch auf die Gerüste!“, beides gibt es nicht -> **„Schneide ihn heraus!“** | schwer | gebaut-ungeprüft | D, G2 |
| M-0355 | HUD-21 | Kampf, Handy | „AB! $“ lag auf dem Raid-Banner -> **tiefer** | schwer | gebaut-ungeprüft | D, G2 |
| M-0356 | TX-10 | Kampf | „RAID MEILENSTEIN II — 18K DMG“, Englisch und Fachwort -> **„Team-Ziel 2 geschafft!“** | mittel | gebaut-ungeprüft | D, G2 |
| M-0357 | HUD-22 | Sieg, Handy | Sieg-Tafel liegt am Rand auf dem Schneide-Knopf -> **schmaler** | klein | gebaut-ungeprüft | D, Tafel am Handy 350 breit, G2 |
| M-0358 | TX-11 | Meldungen | Pit-Kanone meldet „OVERCHARGED PIT RAILGUN (DMG)“ -> **einfaches Deutsch** | mittel | widerlegt | D + Spiel: Kanonen liegen im Lager, Workspace.PitRailguns leer, G2 |
| M-0359 | FX-04 | Kampf, Handy | Große gelbe Raute verdeckt kurz die Bildmitte, Quelle noch unbekannt -> **kleiner oder weg** | schwer | offen | B, G2 |
| M-0360 | HUD-23 | Handy | Ein Zeichen steckt halb hinter dem Bonus-Feld -> **Platz schaffen** | klein | offen | B, G2 |
| M-0361 | HUD-24 | Handy | Bei wenig Füllung liegt der Balken-Punkt auf dem Wort „Tasche“ -> **Balken erst ab sichtbarer Breite** | klein | gebaut-ungeprüft | D, Balken erst ab 10 %, G2 |
| M-0362 | ST-04 | Tasche | Drohne startete vor ihrer Stufe: Tasche zeigte 638 statt 812 kg -> **Größe wird nachgezogen** | schwer | behoben | B, zwei Starts 812 kg, CompanionDroneService; viel Geld/Tasche sonst vom Nutzer selbst, G2 |
| M-0363 | TX-03 | Meldungen | „Crew“, „Cooldown“, „Flash-Deal“, „Volatile Cargo“, „Salvage-Speed“ in Meldungen -> **einfaches Deutsch** | mittel | gebaut-ungeprüft | D, G2 |
| M-0364 | TX-07 | Talente | „Skills zurueckgesetzt“ -> **„Talente zurückgesetzt“** | klein | gebaut-ungeprüft | D, G2 |
| M-0365 | TX-25 | Titan | „ERST NOCH 1 TEILE“ möglich -> **Einzahl** | klein | gebaut-ungeprüft | D, G2 |
| M-0366 | KN-02 | Pass & Schmiede, Handy | Knöpfe 21 bis 22 Pixel hoch -> **47 und mehr** | schwer | behoben | B, gemessen und Bild, G2 |
| M-0367 | KN-02 | Schnellreise, Handy | Reisen-Knöpfe 25 Pixel -> **48** | schwer | behoben | B, gemessen und Bild, G2 |
| M-0368 | KN-02 | Wochen-Aufträge, Handy | Abhol-Knöpfe 28 bis 41 Pixel -> **52** | schwer | behoben | B, gemessen, G2 |
| M-0369 | KN-02 | Tausch & Team, Handy | Reiter 22 bis 37 Pixel -> **um 50** | schwer | behoben | B, 49 px gemessen und Bild, G2 |
| M-0370 | KN-02 | Tausch & Team, Zeilen mit Mitspieler | Knöpfe in den Zeilen weiter klein -> **höhere Zeilen am Handy** | schwer | behoben | C, Testdaten, 49 px gemessen und Bild, G2 |
| M-0371 | TX-03 | Karte, Schilder, Schnellreise | Gebiete hießen auf Englisch -> **deutsche Namen** | mittel | behoben | B, G2 |
| M-0372 | KN-58 | Schnellreise, Handy | Tastatur-Hinweis „[M]“ -> **weg** | mittel | behoben | B, G2 |
| M-0373 | UI | Pass und Tausch, gewählter Reiter | dunkle Schrift mit dunklem Rand verschmiert -> **ohne Rand** | mittel | behoben | B, Bild, G2 |
| M-0374 | TX-27 | Schnellreise | „Säure-Grube“, es gibt keine Säure -> **„Hier kämpfst du gegen den Titan“** | mittel | gebaut-ungeprüft | D, G2 |
| M-0375 | TX-15 | altes Laden-Fenster | zwei Texte passen nicht ins Feld -> **kürzen oder Rest entfernen** | klein | offen | C, Skript, G2 |
| M-0376 | KN-02 | Emote beenden | Knopf nur 34 Pixel hoch -> **48** | mittel | gebaut-ungeprüft | D, G2 |
| M-0377 | TX-32 | Schnellreise, Handy | „Freigeschaltet“ winzig -> **größer** | klein | gebaut-ungeprüft | D, Schrift 14, G2 |
| M-0378 | TX-27 | Titan taumelt | Hinweis „Railgun bereit“, aber auf der Insel gibt es keine Kanone -> **ausgeblendet** | schwer | gebaut-ungeprüft | D, G2 |
| M-0379 | TX-03 | Kampf-Banner | „Titan Staggered“, „Breach Link“, „Co-op“, „Resonance“ -> **einfaches Deutsch** | mittel | gebaut-ungeprüft | D, G2 |
| M-0380 | TX-02 | Tausch & Team | „Lock“, „Trade“, „Crew“, „Cash“ -> **„Fertig“, „Tauschen“, „Team“, „Geld“** | mittel | behoben | C, Testdaten und Bild, G2 |
| M-0381 | ST-21 | Wochen-Aufträge | Fortschritt wird nicht gespeichert; in der neuen Oberfläche auch nicht abholbar -> **Fenster entfernen oder wieder anschließen** | mittel | behoben | B, Fenster und Zählung entfernt (Nutzer: ja), Kampf ohne Fehler, G2 |
| M-0382 | ST-20 | Spielstand | Erspielte Trophäen-Titel wurden gespeichert, aber beim Laden vergessen -> **werden geladen** | Blocker | behoben | B, Titel über Neustart behalten, DataService.luau, G2 |
| M-0383 | TX-27 | Docks | Vier „GESPERRT“-Trophäen, die man nie freischalten kann -> **nicht mehr gebaut** | mittel | behoben | B, 0 Schilder im Spiel, G2 |
| M-0384 | LE-01 | Handy, immer | Begleit-Drohne wurde vom Server jedes Bild bewegt, ruckelt über das Internet (Beschwerde des Nutzers) -> **auf dem Gerät bewegen** | schwer | behoben | B, Gerät bewegt sie in 30/30 Bildern, Server nur noch alle 1,5 s; Ruckeln am echten Handy offen (nutzer-tests), G2 |
| M-0385 | LE-01 | Handy, Kampf | Angezogene Beute wurde vom Server geschoben, ruckelt über das Internet -> **auf dem Gerät fliegen lassen** | schwer | behoben | B, 7/7 eingesammelt, 150/150 Bilder bewegt; echtes Handy offen (nutzer-tests), G2 |
| M-0386 | SY-26 | Aufgaben | Fertige Aufgabe mit Belohnung wird außen nirgends angezeigt -> **roter Punkt an „Mehr“ und „Aufgaben“** | mittel | behoben | B, Bild: Punkt am Knopf, Kachel-Punkt sichtbar, G2 |
| M-0387 | TX-01 | Englisch | Geldzahlen mit deutschem Kürzel „Tsd.“ -> **K, M, B** | klein | behoben | B, „$46.3K“ / „$46,3 Tsd.“, G2 |
| M-0388 | HUD-11 | Erste Minute, PC | Meldung „Tasche voll“ liegt quer über dem Hinweis-Feld -> **darüber setzen** | mittel | behoben | B, gemessen 493 gegen 509, G2 |
| M-0389 | HUD-24 | Erste Minute | Hinweis-Feld links beschriftet, rechts große Leere -> **mittig oder schmaler** | klein | offen | B, Bild frischer Stand, G2 |
| M-0390 | TX-03 | Titan-Leiste | Uhr „3:58“ ohne Erklärung, was passiert -> **Zeichen oder Wort dazu** | mittel | offen | B, G2 |
| M-0391 | KN-58 | Tasche voll | Schneide-Knopf wird blass, ohne zu sagen warum -> **„Tasche voll“ auf den Knopf** | mittel | offen | B, G2 |
| M-0392 | ST-61 | Studio-Place | Grundplatte, Startpunkt und Licht-Effekte liegen nur im Place, nicht im Repo -> **ins Projekt oder entfernen** | klein | offen | B, Edit-Ansicht ausgelesen, G2 |
| M-0393 | HUD-11 | Erste Minute | Meldung „+$150 für den Start“ deckt die Titan-Leiste ab, während der Shop offen ist -> **daneben** | klein | offen | B, Bild, G2 |
| M-0394 | KN-14 | Shop, alle Geraete | Wirkungszeile und Einheit lagen unter dem Kaufknopf -> **alles ueber dem Knopf** | S | behoben | B, shop_vorher/nachher, Runde 17 |
| M-0395 | HUD-20 | Handy | Hochkant erlaubt, Oberflaeche aber nur quer gebaut -> **Spiel bleibt quer** | S | gebaut-ungeprueft | C, PlayerGui steht im Simulator auf LandscapeSensor; echtes Handy: nutzer-tests, Runde 17 |
| M-0396 | FE-22 | Karte | Drei Inseln lagen uebereinander, Namen unlesbar -> **festes Raster** | S | behoben | B, karte_vorher/nachher, Handy C, Runde 17 |
| M-0397 | FE-21 | Fensterkopf | Leerer Kreis statt Zeichen (Talente und weitere) -> **Bild je Fenster** | M | behoben | B fuer Talente, Karte, Werkstatt; Pokale, Tausch, Pass, Starterpaket ungesehen, Runde 17 |
| M-0398 | FE-07 | Geschenk | OK stand ueber den Kartenrand -> **OK an der Stelle der Muenze** | M | behoben | B, geschenk_vorher/nachher, Runde 17 |
| M-0399 | HUD-34 | Preise | 1500 bis 9999 ohne Tausendertrennung -> **1,500 / 1.500** | K | behoben | B, Geschenk und Werkstatt, Runde 17 |
| M-0400 | KN-02 | Shop-Reiter Handy | Reiter 43 px hoch -> **mindestens 48** | S | gebaut-ungeprueft | D, auf 54 gesetzt, nicht nachgemessen, Runde 17 |
| M-0401 | FE-12 | Shop, MAX-Karte | Untere Haelfte leer -> **MAX-Stempel** | K | behoben | B, shop_nachher, Runde 17 |
| M-0402 | HUD-58 | Aufgaben | not yet sieht wie ein Knopf aus -> **Textzeile** | behoben | B, Aufgaben: flacher Text, Runde 17 | | B, Runde 17 |
| M-0403 | HUD-58 | Talente | Owned ist leuchtend wie ein Knopf, tut aber nichts -> **Stempel** | behoben | B, Talente: goldener Text, Runde 17 | | B, Runde 17 |
| M-0404 | HUD-29 | Stil | Equip hat dasselbe Gruen wie Kaufen -> **eigene Farbe** | behoben | B, Stil: Anlegen tuerkis, Kaufen gruen, Aktiv flach, Runde 17 | | B, Runde 17 |
| M-0405 | FE-22 | Sammlung | Zwei verschiedene Fenster heissen COLLECTION (Mehr und BOOK) -> **verschiedene Namen** | behoben | B, BOOK heisst anders als COLLECTION, Runde 17 | | B, Runde 17 |
| M-0406 | HUD-03 | Anzeige | DEV-Knopf steht mitten im Bild neben der Figur -> **an den Rand** | behoben | B fuer PC: Knopf rechts am Rand; Handy ungesehen, Runde 17 | | B; ob normale Spieler ihn sehen: ungeprueft, Runde 17 |
| M-0407 | FE-07 | Werkstatt, Begleiter | Letzte Zeile mitten durchgeschnitten, Rollbarkeit schwach -> **Rollhinweis** | behoben | B, Roll-Hinweis in Werkstatt und Buch, Runde 17 | | B, Runde 17 |
| M-0408 | FE-10 | Geschenk | Unteres Viertel leer -> **Karten groesser** | behoben | B, Karten 110 statt 96 hoch, Runde 17 | | B, Runde 17 |
| M-0409 | FE-10 | Karte | Unter den Inseln viel Leerraum fuer eine Zeile -> **Karten hoeher** | K | offen | B, Runde 17 |
| M-0410 | HUD-05 | Handy, Geldzuwachs | Gelbe Muenzen und Zahlenkasten verdecken die Figur -> **kleiner, seitlich** | gebaut-ungeprueft | D, Muenzen kleiner, weniger, tiefer; im Spiel nicht ausgeloest, Runde 17 | | C, Simulator, Runde 17 |
| M-0411 | FE-08 | Buch, Karte, Werkstatt | Fenster blieben unter oder ueber anderen offen -> **ein neues Fenster schliesst alle anderen** | S | behoben | B, BOOK dann M dann B, Runde 17 |
| M-0412 | HUD-58 | Buch, Begleiter | With you und MAX sahen wie Knoepfe aus -> **flacher Text** | M | behoben | B, Runde 17 |
| M-0413 | HUD-34 | Aufgaben, Schrottjagd | $2000 ohne Tausendertrennung -> **$2,000** | K | behoben | B, Handy-Simulator: Jagd-Reiter zeigt „$2,000 for all“, Aufnahme q_hunt_phone2 |
| M-0414 | ST-01 | Konsole beim Start | Infinite yield auf Workspace.ScrapTitanArena in DockMarkerController:96 -> **mit Zeitgrenze warten** | behoben | B, Konsole ohne Infinite yield, Runde 17 | | B, Konsole, Runde 17 |
| M-0415 | ST-01 | Tausch & Team, Pass & Schmiede | Fenster nur per Test-Oeffnung erreichbar -> **kein Mangel: FeatureFlags TRADE und SEASON_PASS sind absichtlich false** | M | widerlegt | D, FeatureFlags.luau Zeile 11 und 12, Runde 17 |
| M-0416 | HUD-34 | Sammlung, Teile | Acht Fangarme sahen gleich aus -> **Nummer auf jedem Bild** | M | behoben | B, Runde 17 |
| M-0417 | HUD-34 | Geschenk, Schrottjagd | Deutscher Tausenderpunkt in englischer Oberflaeche -> **Zahl erst beim Zeigen bilden** | S | behoben | B Geschenk, D Schrottjagd, Runde 17 |
| M-0418 | UI-04 | Hover-Bilder Knoepfe | 17 Hover-Bilder mit rosa Leuchtring vom Magenta-Grund -> **Ring weg, Hover nur heller** | M | offen | B, Pruefttafel, NACHBESSERUNG_01 B, Runde 17 |
| M-0419 | UI-04 | Leisten Runde 04 | Boss-Leiste fehlt (39 statt 40 Bilder) -> **Bild nachliefern** | M | offen | B, Runde 17 |
| M-0420 | UI-04 | Symbole | Fragezeichen, i, Ausrufezeichen im Bild (5 Stueck) -> **Bilder ohne Zeichen oder Entscheidung** | M | offen | B, Runde 17 |
| M-0421 | UI-05 | Buch, Sammlungs-Karten | Slot-Bilder (Inventar, Leer) auf 80 hohen Karten zu unruhig, Schrift ueberlappt Ecken -> **gezeichnete Karte bleibt** | M | behoben | B, Phase E, zurueckgenommen |
| M-0422 | UI-05 | Shop-Karten | MAX-Schrift lag unter der Namensplatte des Kartenbilds -> **14 px hoeher** | K | behoben | B, Phase E |
| M-0423 | UI-05 | Quest-Balken, HUD-Balken | Bild-Balken bei 20 px Hoehe getestet: Leer-Bild wirkt weisslich verzerrt, gruene Fuellung geht verloren, schlechter als der gezeichnete Balken -> **gezeichnete Balken bleiben; Balken-Bilder brauchen Nachbesserung bei Gemini (breiter als 40 px, Fuellung kraeftig)** | M | offen | B, Phase E, Test zurueckgenommen, Bild test_bildbalken_aufgaben_ZURUECKGENOMMEN.jpg |
| M-0424 | UI-05 | Geschenk Tag 7 | Zeile "Earns money!" sitzt auf dem unteren Kartenrand (PC und Handy) -> **Text 6 px hoeher oder kuerzen** | K | behoben (Tag 7: "Earns money!" liegt im Fach, PC gesehen B; Handy noch nicht) | B, Phase E |
| M-0425 | UI-05 | Gemini Runde 05, Bild 86 | Splitter-Waehrungsleiste fehlt in der Lieferung (19 statt 20) -> **neu erzeugen, Prompt RUNDE_05 Bild 6** | K | offen | B, 19 Dateien gezaehlt |
| M-0426 | UI-05 | Titelbaender Runde 05 | Kreis links ist kein Symbolfenster sondern eine Niete mit dunkler Mitte; Symbol im Fenster sitzt darauf -> **im Spiel pruefen nach Upload** | M | behoben (Titel beginnt rechts vom Kreis, PC und Handy gesehen, B) | D, Phase E |
| M-0427 | UI-05 | Effekt-Sheets Runde 08/09 (24) | Raster unregelmaessig, rosa Reste, Zuschnitt verschiebt Zellen -> **je Effekt exaktes 4x4-Raster auf dunklem Grund neu erzeugen** | M | offen | B, Prueftafel 08/09 |
| M-0428 | UI-05 | Fenster-Schilder, Rang-Banderolen, Neu-Sticker (14) | Text fest im Bild, Spiel mehrsprachig -> **leere Plaketten, Text kommt aus dem Spiel** | M | offen | B, Prueftafel 07/08 |
| M-0429 | UI-05 | Funkenkachel, Sunburst | Kacheln unveraendert nicht hochgeladen, Naht nicht im Spiel geprueft -> **erst bei Einbau pruefen** | K | offen | E |
| M-0430 | UI-05 | Start-Leiste | Knopfart "Entsperren" hat ein Schloss im Bild, fuer SHOP falsch; Pille (schlicht orange) genommen. Weitere Knoepfe mit Symbol im Bild: Aufwerten (Pfeil), AllesEinsammeln (Kiste), Rebirth (Pfeil), Verkaufen (Muenze), Gold-Kauf -> **nur dort einsetzen, wo das Symbol passt** | M | behoben | B, PC und Handy quer |
| M-0431 | UI-06 | Fensterhaut (Shop, Karte, Aufgaben) | Titelband zeigt Titel nur auf der linken Haelfte, rechts ist das Band leer und flach; Schliessen-Knopf ragt 6 px ueber den Rahmen und ueberdeckt das Band-Ende. Kein Schaden, aber das Band wirkt leer -> **Band mit kleinem Zierstueck oder Titel zentriert pruefen (Gemini-Prompt)** | K | offen | B, Bilder fensterhaut_* |
| M-0432 | UI-07 | Werkstatt, Knoepfe mit 2 Zeilen | Zweizeilige Kosten-Texte ("40 Gears, 18 Desert Steel") liefen ueber den Rand des Knopfbildes -> **Schrift haelt 12 px Abstand zum Bildrand (UiKit)**; zweite Zeile ist jetzt etwa 14 px gross, am Handy ungeprueft | M | behoben (PC B) | werkstatt_pc_knopfbilder.jpg |
| M-0433 | UI-08 | Geschenk Tag 3 | "TODAY" sitzt knapp ueber dem unteren Rand des Fachs, ohne Luft | K | behoben (TODAY hat Luft, Handy gesehen B: handy_geschenk.jpg) | geschenk_pc_tag7_korrigiert.jpg |
| M-0434 | UI-09 | Eigener Fehler: Start-Leiste | Mein Text-Abstand (12 px) brach SHOP und MORE in zwei Zeilen und machte MAP/GEAR klein -> **Abstand nur fuer neu gebaute Knoepfe, nicht fuer umgekleidete**, PC gesehen | M | behoben (B) | startleiste_pc_nach_textrand.jpg |
| M-0435 | UI-10 | Stil-Fenster, Knoepfe | Eckige Farbflaeche schaute hinter den Bildknoepfen hervor (WindowKit.setClickable setzte Hintergrund auf sichtbar) -> **Bildknopf bleibt durchsichtig** | M | behoben (PC B) | stil_pc_knopfbilder_ohne_ecken.jpg |
| M-0436 | UI-11 | Einstellungen | Untere Haelfte des Fensters ist leer (nur 4 Zeilen Inhalt), wirkt unfertig -> **Fenster kleiner oder Zeilen fuer UI-Groesse und Farbenblind-Modus ergaenzen** | M | behoben (Fenster 300 statt 350 hoch, PC gesehen B) | einstellungen_pc.jpg |
| M-0437 | UI-12 | Stil, Dock-Farben | Farbkarten sind einfarbige Klötze ohne Dock-Vorschau, nur Namen -> **kleine Dock-Zeichnung mit der Farbe** | M | behoben (kleine Dock-Zeichnung je Farbe, Handy gesehen B: handy_stil_dockzeichnung.jpg; PC nicht neu) | stil_pc_knopfbilder_ohne_ecken.jpg |
| M-0438 | UI-13 | Knopfbilder Pille und PremiumViolett | Hover-Bild fehlt (wegen rosa Ring nicht hochgeladen), Spiel bleibt beim Normal-Bild, Konsole meldet es -> **Hover neu bei Gemini (NACHBESSERUNG_02)** | K | offen | Konsole |
| M-0439 | UI-14 | Toasts (Meldungen) | Meldungen sind noch gezeichnet; Bild-Toast braucht gespiegelte Schrift in MainHud, dort gilt die 200-Local-Grenze und die Meldung hat 4 Groessen -> **eigenes Modul fuer Toast bauen, dann Bild** | M | Modul ToastView gebaut und im Handy-Spiel getestet: Bild ist SCHLECHTER (Text laeuft ueber den Rand, Kreis-Fassung links verdeckt Schrift, Platte zu flach bei 44 px) -> Aufruf in MainHud zurueckgenommen, Modul bleibt liegen; neuer Gemini-Prompt noetig: Toast ohne Kreis, 9-Slice, mindestens 64 px hoch. Beweis test_toast_bild_handy_ZURUECKGENOMMEN.jpg (B) | D |
| M-0440 | UI-15 | Rangliste | Es gibt im Client gar keine Rangliste (kein Fenster), obwohl Bild-Teile vorhanden -> **neues Fenster aus OrderedDataStore, Freunde und Global** | M | Es gibt schon eine 3D-Bestenliste im Hub (LeaderboardService). Neu: RankStatService schreibt Titan-Anzahl in leaderstats und einen OrderedDataStore fuer die Roblox-Spielerliste (D, ungetestet). Nutzer muss den Speicher im Creator Hub eintragen, Schritte in docs/ui-neubau/RANGLISTE.md | Code-Suche |
| M-0441 | UI-16 | Ladebildschirm | Es gab keinen: der Spieler sah beim Start die halbfertige Welt -> **LoadingCover: Szenenbild, Titel, Tipp, Balken, mindestens 2,2 s, hoechstens 12 s** | S | behoben (PC und Handy gesehen, B; Aufruf von Hand, der echte Start laeuft im Studio zu schnell fuer ein Foto) | ladebildschirm_pc.jpg, ladebildschirm_handy.jpg |
| M-0442 | UI-17 | Ladebildschirm | Szenenbild laedt 1 bis 3 s nach (Eigenmessung Studio); vorher nur dunkler Grund mit Titel. Jetzt weiches Einblenden, kein Aufspringen. Echte Ladezeit am Handy ungemessen -> **Nutzer-Test** | M | gebaut-ungeprueft | ladebildschirm_handy_bild_spaet.jpg |
| M-0443 | UI-18 | Ladebildschirm | Tipps nur Englisch und nur 5 Stueck, ohne Uebersetzung -> **in Translations.luau aufnehmen, 15 Tipps** | K | behoben (12 deutsche Tipps mit englischer Uebersetzung, englischer Tipp im Spiel gesehen B) | D |
| M-0444 | UI-19 | Ansage-Banner (Goldregen usw.) | Goldene Schrift lag ohne Platte frei auf der Welt, schwer lesbar -> **Bild-Platte BannerEvent, dunkle Schrift mit hellem Rand, 430 px breit** (PC gesehen B; Handy ungesehen). Platte wirkt blass und der Text sitzt ein paar Pixel hoch im Band | M | gebaut-ungeprueft | ansage_banner_pc_bild.jpg |
| M-0445 | UI-20 | Sieg-Tafel | Es gab keine Tafel nach dem Boss-Rush-Sieg -> **VictoryPanel: Gold-Hintergrund, gruenes Band, Satz, Knopf; schliesst per Klick oder nach 9 s** | M | behoben (PC gesehen und per Klick geschlossen, B; Handy: Lage danach geaendert, nicht neu gesehen) | siegtafel_pc.jpg |
| M-0446 | UI-21 | Niederlage-Tafel | Der Boss-Rush kennt keine Niederlage (nur Idle, Active, Victory), BannerNiederlage hat darum keinen Einsatz; Tod der Figur zeigt weiter nur Standard -> **Tod-Tafel mit Verlust-Hinweis planen, braucht Server-Zustand** | M | vom Nutzer so gewollt (21.12.2026: „Niederlage-Tafel weglassen“) | D |
| M-0447 | UI-22 | Sieg-Tafel | Alte Meldung "BOSS RUSH ABGESCHLOSSEN" steht gleichzeitig oben und doppelt den Inhalt; Satz "gets Season XP" nennt keine Zahl (Zahl liegt nur auf dem Server) -> **Zahl per Attribut senden, alte Meldung bei offener Tafel weglassen** | K | behoben zur Haelfte (Zahl +250 kommt per Attribut, Handy gesehen B; alte Meldung oben steht weiter doppelt) | siegtafel_pc.jpg |
| M-0448 | UI-23 | Offline-Verdienst, Gluecksrad | Nicht gebaut, bewusst: das Spiel speichert keinen Zeitpunkt des letzten Besuchs, ein neues Feld waere eine Aenderung am Spielstand (Schema ist eingefroren), und Gluecksrad braucht offene Wahrscheinlichkeiten plus Robux-Entscheidungen -> **Entscheidung des Nutzers noetig** | M | offen | Code-Suche DataService |
| M-0449 | UI-24 | Werkstatt Handy | Knopftext war auf etwa 11 px geschrumpft (TextScaled bei zwei Zeilen) -> **feste 15 px, Knopf 208 px breit, 4 px hoeher** | S | behoben (Eigenschaft TextSize=15 gemessen, B: handy_werkstatt_15px.jpg) | handy_werkstatt_15px.jpg |
| M-0450 | UI-25 | Handy Einstellungen, Talente, Buch, Karte | Gesehen im Simulator (Aussehen B): nichts abgeschnitten, Schliessen-Knopf rechts oben ragt aus dem Rahmen aber lesbar. Karte: Knopf "Home island" zeigt "You are here" in 11 px-Look; Buch: unterste Reihe schneidet am Pfeil -> **Karte-Text und Buch-Pfeil nachbessern** | M | offen | handy_karte.jpg, handy_buch.jpg |
| M-0451 | UI-26 | Sieg-Tafel Text | Nur englische Texte, die Zahl ist per string.format ohne Uebersetzung -> **Texte als deutsche Schluessel plus Translations-Eintraege, Zahl getrennt** | K | behoben (deutsche Schluessel plus Eintraege und Muster fuer die Zahl, englische Anzeige gesehen B: siegtafel_pc_uebersetzt.jpg; deutsche Anzeige ungesehen) | D |
| M-0452 | UI-27 | UiKit Test 36 | Neuer Lune-Test 36: jede Bild-Kennung in UiKitDaten hat eine Kennung in AsphaltPbrAssets, 13 im Code genannte Bildnamen werden gegen die Daten geprueft; vorher warnte nur die Benutzung im Spiel | K | behoben (Test laeuft, C) | tests/run_all.luau |
| M-0453 | UI-28 | Konsole, Kennung 203785492 | Vierte Suche (Spiel laeuft, Client, alle Dienste, 13 Eigenschaftsarten): 0 Treffer, Warnung kommt vermutlich aus Roblox selbst. Bleibt als bekannter Hinweis, Quelle weiter unbekannt | K | offen | Konsole, B |
| M-0454 | UI-29 | Shop, gesperrte Kaufknoepfe („need $...“) | Der Geld-Fortschritt war ein breiter gruener Block ueber dem Knopfbild (sah kaputt aus) -> **schmaler gruener Streifen unten im Knopf**; WindowKit.priceButton | M | behoben (B: shop_gruener_block_VORHER.jpg / shop_fortschrittsstreifen_NACHHER.jpg, nur PC) | WindowKit.luau |
| M-0455 | UI-30 | Shop, Gesperrt-Knopfbild | Schloss im Knopfbild liegt unter dem Text „need $252.7K“ und wird teils verdeckt -> **Gemini-Bild ohne Schloss in der Mitte oder Schloss ganz links klein** | K | offen | shop_fortschrittsstreifen_NACHHER.jpg |
| M-0456 | UI-31 | Gemini-Lieferung NACHBESSERUNG_03 | Nur 6 von etwa 20 Bildern geliefert: Pille-Hover, Violett-Hover, Balken Leer, Balken Fuellung Gruen, Dock-Vorschau Standard, Niederlage-Hintergrund (nicht gebraucht). Es fehlen: Titelband x4, Balken-Fuellung Amber/Cyan/Rot/Violett/Gelb, Dock-Vorschau Eisblau/Gold/Giftgruen/Violett -> **alle liegen im Eingang** | M | gebaut-ungeprueft (4 Bilder aufbereitet C, nicht hochgeladen) | docs/ui-neubau/05_fertig |
| M-0457 | UI-32 | tools/ui_hochladen_liste.py, Violett-Hover | Der Rosa-Pruefer meldet 120 Pixel am Rand des Violett-Hover-Knopfs, weil Violett (#BC68FF) dieselben Farbwerte hat wie Rosa; 44 davon sind halbdurchsichtige Randpixel. Pruefer bleibt unveraendert, Bild bleibt ausgeschlossen -> **Nutzer entscheidet, ob es trotzdem hoch darf** | K | offen | VOR_DEM_HOCHLADEN.md |
| M-0458 | UI-33 | Werkstatt, Zeilen ohne Slot-Rahmen und Symbol | Zeilen waren reine Textkaesten -> **Slot-Rahmen in Seltenheitsfarbe mit Teil-Symbol (Saege, Rucksack, Stiefel, Helm, Weste, Magnet)** | M | behoben (B: werkstatt_slots_pc.jpg, werkstatt_slots_handy.jpg; Aussehen, Touch C) | GearController.luau |
| M-0459 | UI-34 | Werkstatt, Slot „Leer“ | Der Slot fuer Teile auf Stufe 0 (Stiefel) sieht orange aus, wie ein Teil mit Seltenheit -> **Leer-Slot grau-blau (Gemini-Bild neu, Slot Leer)** | K | offen | werkstatt_slots_pc.jpg |
| M-0460 | UI-35 | Balken Leer/Fuellung Gruen 02 | Bilder hochgeladen und als Kennungen eingebaut (474). Noch kein Balken im Spiel nutzt sie: Aufgaben-Balken sind nur 12 px hoch, Bild braucht mindestens 20 px -> **Balken im Aufgaben-Fenster auf 20 px vergroessern und UiKit.bar anschliessen (Namen Balken_Leer_02 / Balken_Fuellung<Farbe>_02)** | M | behoben fuer Reiter Heute (B, PC: aufgaben_balken_bild_pc.jpg, Rahmenbild plus gruene Fuellung; Woche/Jagd und Handy ungesehen) | AsphaltPbrAssets.luau |
| M-0461 | UI-36 | Pille Hover (neu hochgeladen) | Hover-Bild eingebaut, am PC im Spiel nicht gesehen (Maus-Hover per Werkzeug nicht ausloesbar) -> **am PC pruefen oder Nutzer** | K | gebaut-ungeprueft (D) | AsphaltPbrAssets.luau |
| M-0462 | UI-37 | Rauchtest-Weg | Ein Rauchtest per `require` aus dem Testskript meldet falsch BOSS_SMOKE_FAIL (leere Kopie des Dienstes) -> **Rauchtest nur ueber die Dev-Konsole-Aktion smoke_run starten**; echter Lauf: alle PASS (B) | K | behoben (Weg dokumentiert in BEWEISE.md) | BEWEISE.md |
| M-0463 | UI-38 | Shop, Reiter Boosts | Boost-Karten waren flache dunkle Kaesten ohne Bild und Symbol, Text am Kartenrand abgeschnitten -> **Karte mit Bild, farbigem Kopf (Gold Geld, Rot Schneiden, Gruen Wachstum) und Symbol, Text eingerueckt, Karte 148 hoch** | M | behoben (B, PC; Seite per Skript eingeblendet, weil Klick auf den Reiter im Werkzeug nicht ging; Handy ungesehen: boosts_VORHER_pc.jpg / boosts_NACHHER_pc.jpg) | BoostPage.luau |
| M-0464 | UI-39 | Gamepass-Karten | Es gibt im Shop keine Gamepass-Karten, weil alle Kennungen 0 sind (noch nicht angelegt, Nutzer-Sache bei Roblox) -> **erst bauen, wenn Kennungen existieren; Nutzer entscheidet ueber Preise** | M | offen (wartet auf Nutzer) | ShopWindow.luau |
| M-0465 | UI-40 | Boss-Leiste (BossBarController) | Leiste war ein gezeichneter Streifen -> **Rahmenbild Balken_Leer_02 mit roter Fuellung und Phasenmarken** | M | behoben (B, PC, Boss per Skript hingestellt = C fuer den Ausloeser: boss_leiste_bild_pc.jpg; Handy ungesehen; Boss-Kopf-Bild fehlt noch) | BossBarController.luau |
| M-0466 | UI-41 | Neuling, CUT-Knopf unten rechts | Knopf ist eine flache orange Platte ohne Knopfbild, das Saege-Symbol schwebt links ausserhalb mit Luft dazwischen -> **Knopfbild (Pille) und Symbol im Knopf** (Knopf entsteht in MainHud, 200-Local-Grenze: nur per UiKit.skinExisting von aussen) | M | behoben (B, PC, Zustand bereit; Zustaende wartend/zu weit als Toenung gebaut, ungesehen; Handy ungesehen: cut_knopf_nachher_pc.jpg) | neuling_sekunde12_schnitt_pc.jpg |
| M-0467 | UI-42 | Neuling, Sekunde 0 | Neun Bedienelemente gleichzeitig (SHOP, MORE, MAP, GEAR, BOOK, FORGE, SELL, Bonus, Einstellungen, DEV) plus Hinweis; ein Zehnjaehriger weiss nicht, wohin zuerst -> **in den ersten 60 s nur SHOP, SELL und den Hinweis zeigen** | S | behoben (B, PC: neuling_ruhiger_start_pc.jpg; MAP, GEAR, BOOK erscheinen nach dem ersten besiegten Titan, Pruefung mit Titan-Zahl per Skript = C; Tasten M und H gehen weiter; Handy ungesehen) | neuling_sekunde0_pc.jpg |
| M-0468 | UI-43 | Neuling, Schnitt am Titan | Kamera steht so nah am Titan, dass die Figur klein und der Titan nur als Ausschnitt zu sehen ist; Titan-Lebensleiste oben rechts liegt ueber buntem Hintergrund und ist schwer lesbar -> **Kamera weiter weg beim Schneiden (Katalog „Naeher ran“), Leiste mit dunkler Platte** | M | behoben (B, PC: kamera_weiter_im_becken_pc.jpg gegen neuling_sekunde12_schnitt_pc.jpg; Kamera im Becken mindestens 28 Studs, ausserhalb zurueck auf 0,5 gemessen; die Titan-Leiste hat schon eine dunkle Platte, dort kein Fehler; Handy ungesehen, Spielgefuehl Nutzer) | neuling_sekunde12_schnitt_pc.jpg |
| M-0469 | UI-44 | MAP/GEAR/BOOK bei wiederkehrenden Spielern | Die Knoepfe erscheinen erst, wenn die Titan-Zahl in der Spielerliste geladen ist; wiederkehrende Spieler sehen sie einige Sekunden nach dem Beitritt statt sofort -> **Dauer messen, ggf. an die Spielstand-Daten statt an die Spielerliste koppeln** | K | gemessen (C): Spielerliste mit Titans-Wert ist im Studio unter 1 s da, Verzoegerung klein; echtes Beitreten am Handy ungeprueft, bleibt offen | UiTheme.luau |
| M-0470 | UI-45 | HUD oben rechts, Alte (1B Geld, Reichtum) | Gelbes Feld mit „WUES…“ am rechten Rand abgeschnitten, hinter dem DEV-Knopf; spaeter nicht mehr auffindbar -> **Quelle finden, Text kuerzen oder nach innen** | K | offen (Verdacht, E; Foto nur im Tool-Ergebnis) | Studio-Aufnahme alte_1 |
| M-0471 | UI-46 | Dev-Konsole titans_set | Erlaubt nur 0 bis 100, Alte mit 600 Titanen laesst sich nicht setzen; Rangliste (leaderstats) aktualisiert hoechstens 1x/60 s -> **Grenze auf 1000 angehoben** | K | behoben (C: 600 gesetzt, Buch zeigt 33 von 34 Teilen) | Studio-Aufnahme alte_buch |
| M-0472 | UI-47 | Erfolg-Meldung oben | Text „Goal: Abyssal-Lizenz! (+$5000, +3 SP, Titel <LEGENDE>)“: „SP“ unverstaendlich, spitze Klammern, „Goal“ statt Erfolg, zwei Zeilen -> **„Achievement: ... +3 points, title LEGENDE“, kuerzer, ohne Klammern** | S | gebaut-ungeprueft (C: Uebersetzung per Skript geprueft; Meldung im Spiel nicht ausgeloest) | AchievementService.luau, Translations.luau, Aufnahme alte_shop |
| M-0473 | UI-48 | Alte, Shop-Aufwertungen | Preise steigen sauber (Power: Stufe 1 $50, 5 $1.5K, 10 $75K, 15 $1M), aber nach Stufe 16 (Haendler/Tasche Stufe 7-8) ist Schluss: ein Spieler mit Milliarden Dollar hat im Shop nichts mehr zu kaufen -> **Endlos-Stufen oder Geldsenke fuer Reiche (Entwurf, keine Saveaenderung)** | M | offen (C, aus Konfiguration gerechnet; Neustart kostet 5K, 12K, 150K bei 5 und ab etwa 10 Neustarts unendlich, also ebenfalls begrenzt; Werkstatt: 6 Teile, nur Stufen 0 bis 4, teuerster Schritt $150K plus Materialien (bestaetigt: auch hier ist fuer Reiche schnell Schluss); Begleiter-Kosten nicht gelesen; Idee in RAND_IDEEN) | Upgrades.getNextCost |
| M-0474 | UI-49 | Hinweis unten „Kaufe jetzt: Tempo“ | Deutscher Text in der englischen Oberflaeche: alte Uebersetzungs-Schluessel beginnen mit Leerzeichen (frueher Symbol), Quelle hat keins -> **toEnglish probiert zusaetzlich mit fuehrendem Leerzeichen; betrifft alle aehnlichen Schluessel** | M | behoben (B, im laufenden Spiel „Buy now: Speed“ gelesen) | Translations.luau, Aufnahme hud_neu |
| M-0475 | UI-50 | Server-Meldungen (Toasts) | 23 deutsche Meldungen ohne englische Uebersetzung (Geschenk, Gadget, Rebirth braucht, Respec, Relikt, Katapult, Flugbahn, Season-Pass Tier, Boss-Rush, Mutation-Codex, Auto-Haul, Extrahiert, Kanone ab u.a.) -> **Muster in Translations.luau** | M | gebaut-ungeprueft (C: alle 17 Proben per Skript uebersetzt; im Spiel nicht einzeln ausgeloest) | Translations.luau |
| M-0476 | UI-51 | Uebersetzung allgemein | Kein Werkzeug, das deutsche Texte im Code findet, die toEnglish nicht uebersetzt -> **tools/uebersetzung_luecken.luau (Lune), Lauf: 18 weitere Muster ergaenzt (Luft-Serie, Wankt, Schaden, Prestige-Rang, Skill freigeschaltet, Duo geschafft u.a.)** | M | gebaut-ungeprueft (C, Skriptlauf; Rest der Liste sind Entwickler- und Testtexte) | tools/uebersetzung_luecken.luau |
| M-0477 | UI-52 | Fenster-Oeffnen, Barrierefreiheit | Fenster hüpften auch bei „Reduzierte Bewegung“ und „Wenig Effekte“ -> **sofort stehen, ohne Tween** | M | behoben (B: Fenstermassstab 0,03 s nach Oeffnen: normal 0,96 im Tween, reduziert 1,0; Studio, PC) | UiTheme.luau createModalShell |
| M-0478 | UI-53 | Preise in Fenstern (WindowKit.money) | 1.000.000.000 hiess „1000M“, 999.999 hiess „1000K“, es gab kein B und kein T -> **1B, 1M, 999,9B, 1T** | M | behoben (B: Funktion im laufenden Spiel mit 10 Werten aufgerufen; Fenster-Anzeige selbst nicht gesehen) | WindowKit.luau |
| M-0479 | UI-54 | Aufgaben, Reiter Woche (Handy) | Langer Balken zeigt das Bild nur als kurzes weisses Stueck in der Mitte (ScaleType Fit) und die Fuellung laeuft darunter weg -> **UiKit.skinBar dehnt das Bild nur in die Breite** | S | behoben (B, Handy-Simulator: q_phone_week VORHER, q_week_nachher NACHHER; Heute/Jagd/Code gesehen, Boss-Leiste nutzt dieselbe Funktion, nicht nochmal gesehen) | UiKit.luau skinBar, QuestWindow, BossBarController |
| M-0480 | UI-55 | Einstellungen, Reiter Bild (Handy) | Dritte Zeile „Calm visuals“ ragt unten aus dem Fenster -> **Fenster 340 statt 300 hoch** | S | behoben (B, Handy-Simulator: optionen_bild_handy_VORHER / NACHHER) | SettingsWindow.luau |
| M-0481 | UI-56 | Tagesgeschenk (Handy) | „Earns money!“ nur 11,8 px gross am Handy (Messlatte 14) -> **18 statt 15, Zeile hoeher** | M | behoben (B, Handy-Simulator, geometrisch gemessen: Text-Scan aller 7 Fenster danach nichts unter 12 px; Aufnahme geschenk_handy_nachher) | DailyWindow.luau |
| M-0482 | UI-57 | Alle Fenster am Handy | Schrift schrumpft mit dem Fenster (Massstab 0,78 bis 0,91): Boost-Texte, Tagesgeschenk u.a. unter 14 px -> **UiTheme._enforceMinText hebt beim Oeffnen jede Schrift auf mindestens 14 px auf dem Schirm (hoechstens +35 Prozent)** | M | behoben (B, Handy-Simulator iPhone 17 Pro quer: Boosts VORHER/NACHHER-Aufnahmen; Scan Shop/Aufgaben/Geschenk/Optionen/Skills/Stil: keine Schrift unter 13,9 px; Sammlung (Buch) hat eigene Huelle, nicht erfasst) | UiTheme.luau |
| M-0483 | UI-58 | Handy, Knoepfe unter 48 px | Aufgaben „Claim!“ 44 px, Talente „1 point“ 40 px, Neustart/Zuruecksetzen 35 bis 40 px auf dem Schirm -> **Hoehen 52 bis 54** | M | behoben (B, Handy-Simulator: Skills_phone_48; Scan aller sichtbaren Knoepfe in 6 Fenstern: nichts unter 46 px ausser den genannten; Berührung am echten Handy bleibt Nutzer-Test) | SkillWindow.luau, QuestWindow.luau |
| M-0484 | Stabilitaet | Start und Titan-Einschlag | Spieler faellt am Start durch die Welt (Boden noch nicht geladen, y bis -430) und bleibt unter dem einschlagenden Titan im festen Teil stecken, bis zum Neustart -> **Figur bleibt beim Erscheinen fest, bis Boden da ist, faellt sie unter die Welt kommt sie zurueck; wer beim Einschlag unter oder im Titan steht wird nach aussen gesetzt (sofort, nach 0,6 s und 1,8 s)** | Blocker | behoben (B, Studio: vorher y=-430, nachher tiefster Punkt 3,98; Test unter dem Titan: Z 0 -> 37,6; Nutzer-Beschwerde, echtes Geraet bleibt Nutzer-Test) | SpawnGuardController.luau, TitanSpawnerService.luau |
| M-0485 | UI-59 | Karte | Gebiets-Felder nur Farbe und Text, obwohl 10 Gebietsbilder (Icon_16_Zone...) vorliegen -> **jedes Feld zeigt sein Gebietsbild, gesperrte leicht abgedunkelt** | mittel | behoben (B, PC, karte_gebietsbilder_NACHHER.jpg; Handy-Ansicht noch nicht gemessen) | ZoneMapWindow.luau |
| M-0486 | UI-60 | Karte, Reaktorkern | Gebiet Reaktorkern hat kein Gebietsbild -> **Bild per Gemini nachliefern (GEMINI_PROMPTS_OFFEN.md)** | klein | offen | karte_gebietsbilder_NACHHER.jpg |
| M-0487 | UI-61 | alle Fenster | Messung im Spiel: nur 42 von 474 Bildern in Shop, Aufgaben, Geschenk, Optionen, Talente, Style, Buch benutzt (Rest: Material-Symbole, Begleiter, Zonen, Truhen, Rang, Boss-Koepfe, Slot-Karten, Toast-Rahmen, Knopf-Zustaende) -> **jedes Bild an seinem Platz** | schwer | in Arbeit (Karte erledigt) | INVENTUR_BILDER.md |
| M-0488 | UI-62 | Boss-Leiste | Boss-Leiste ohne Kopfbild obwohl 12 Boss-Koepfe vorliegen -> **Kopfbild links neben der Leiste** | mittel | behoben (B, PC, Boss Tiefen-Krake, boss_kopf_NACHHER.jpg; die anderen 11 Koepfe nicht einzeln gesehen, Handy nicht gemessen) | BossBarController.luau |
| M-0489 | UI-63 | Boss-Auftritt | Gelbes Welt-Schild (BillboardGui ueber dem Boss, BossService Zeile 847) liegt bei dieser Kamera hinter und ueber den Titel der Leiste "Deep Kraken - Tentacles" dem Titel der Leiste -> **Schild blendet sich aus, solange die Leiste steht** | mittel | gebaut-ungeprueft (C: Schild geht in Reichweite aus, ausserhalb wieder an; Vorher-Foto boss_schild_VORHER_ueberdeckt_titel.jpg, Nachher-Foto fehlt) | boss_kopf_NACHHER.jpg |
| M-0490 | UI-64 | Buch, Begleiter | Begleiter-Zeilen ohne Bild obwohl 8 Roboterkoepfe vorliegen -> **Roboterkopf links in jeder Zeile (nach Farbe zugeordnet)** | mittel | behoben (B, PC, buch_begleiter_NACHHER.jpg; nur die ersten 5 Zeilen gesehen) | CollectionController.luau |
| M-0491 | UI-65 | alle Knoepfe im Gesperrt-Zustand | Schrift lag auf dem Schloss des Gesperrt-Bildes -> **Schrift rueckt rechts neben das Schloss** | schwer | behoben (B, Buch-Reiter Begleiter, buch_begleiter_VORHER/NACHHER; Shop und andere Knoepfe mit Schloss nicht einzeln gesehen) | UiKit.luau |
| M-0492 | UI-66 | Buch Begleiter, Werkstatt | Knopf zeigt Schloss, obwohl nur Material fehlt (4,9 Mrd. Geld) -> **Schloss nur bei echter Sperre (Interactable aus); "noch nicht bezahlbar" = flacher dunkler Knopf mit runden Ecken** | mittel | behoben (B, Werkstatt: werkstatt_NACHHER_symbole_flach.jpg; Buch und Shop danach nicht erneut gesehen) | UiKit.luau |
| M-0493 | UI-67 | Werkstatt, Kopfzeile | Vorrat nur als Text "Gears: 1 Desert Steel: 1 ..." obwohl 4 Material-Symbole vorliegen -> **Symbol und Zahl je Material, in Reihenfolge der Konfiguration** | mittel | behoben (B, PC, werkstatt_NACHHER_symbole_flach.jpg; Handy nicht gemessen) | GearController.luau |
| M-0494 | UI-68 | Werkstatt, Knopf | Kostentext "5 Gears, 3 Desert Steel" ist lang, bricht am Handy in 3 Zeilen (in Pille-Knopf mit Schloss bei fruehem Fix wurde Zeile 3 abgeschnitten) -> **kuerzere Materialnamen oder feste Zeilenzahl** | klein | offen (am Handy ungemessen) | GearController.luau |
| M-0495 | UI-69 | Tagesgeschenk | Belohnungs-Symbole gezeichnet obwohl 10 Truhenbilder vorliegen -> **Truhe pro Tag (Stufe 1 bis 5), geschlossen, nach dem Abholen offen** | mittel | behoben (B, PC, geschenk_truhen_NACHHER.jpg; Handy nicht gemessen, Tag-7-Karte sitzt dicht am Abholen-Knopf) | DailyWindow.luau |
| M-0496 | UI-70 | Tagesgeschenk | Zustandstext "OK"/"TODAY" weiss auf hellblauem Streifen kaum lesbar -> **dunkle Umrandung** | mittel | behoben (B, geschenk_truhen_ZWISCHEN_kontrast_schwach.jpg gegen NACHHER) | DailyWindow.luau |
| M-0497 | Stabilitaet | Start, Ladebild | Figur steht am Start bis zu 14 s (Studio) fest, Ladebild war schon nach 2 s weg -> **Ladebild bleibt, bis die Figur Boden hat (hoechstens 10 s)**; Rest 4 s bleibt, weil Welt in Studio 14 s baut | schwer | gebaut-ungeprueft (C, Studio: Ladebild weg bei 10,6 s, Boden bei 14,3 s; echter Server baut die Welt vor dem Beitritt, Dauer dort ungemessen) | SpawnGuardController.luau, init.client.luau |
| M-0498 | UI-71 | Handy, Karte, Werkstatt, Geschenk | Messung iPhone 17 Pro quer: keine Schrift unter 13,5 px, kein Knopf unter 46 px in Karte, Werkstatt, Geschenk; Karte und Werkstatt mit neuen Bildern ohne Ueberlauf gesehen -> **bleibt so** | klein | behoben (B Aussehen, C Beruehrung; karte_handy_NACHHER.jpg, werkstatt_handy_NACHHER.jpg; Buch am Handy NICHT geprueft, Klick traf falschen Knopf) | Scan-Skript |
| M-0499 | UI-72 | HUD Handy | Ansagetext schrumpfte am Handy auf etwa 5 px (TextScaled in 44 px hoher Platte) und lag zu tief -> **feste Schrift 22, zwei Zeilen, Platte 64 hoch, direkt unter der Level-Leiste (IgnoreGuiInset)**; Weltschilder (FRIENDS) ueberdecken sie weiter | schwer | behoben (B Aussehen, Handy-Simulator; Weltschild-Ueberlappung bleibt offen) | hud_handy_ansage_ueber_muenzen.jpg |
| M-0500 | UI-73 | HUD links unten, Geld-Feld | Referenzbild zeigt Symbol-Kacheln (Bild oben, Wort darunter) und ein Muenzbild vor der Zahl; im Spiel waren es reine Schrift-Pillen -> **Kachel mit gemaltem Symbol (Karte, Ruestung, Buch), Muenzbild vor dem Geld** | mittel | behoben (B Aussehen: Handy-Simulator und PC; Beruehrung C: 62x58 px; Vorher ansage_handy_NACHHER.jpg, Nachher hud_muenze_kacheln_handy_NACHHER.jpg und _pc_) | Referenz REF_UI_028 |
| M-0501 | UI-74 | HUD rechts unten | Referenz: Schnitt-Knopf rund magenta mit Schere, Sprung rund grau mit Stiefel; im Spiel sind Schnitt (amber, Text wechselt je Zustand) und Sprung (Robloxs eigener Knopf) anders -> **nicht gebaut: Text-Zustaende von CutterController haengen am Knopf, Robloxs Sprungknopf ist nicht unser Bild** | mittel | offen | Referenz REF_UI_028 |
| M-0502 | UI-75 | Ladebild | Balken lief in 2 s auf 90 Prozent und stand dann bis zu 12 s still (wirkt eingefroren), kein Wort "Laedt", Tipp ohne Symbol -> **Balken kriecht weiter bis 98 Prozent, "Laedt..." mit laufenden Punkten, Hinweis-Symbol im Tipp** | mittel | behoben (B Aussehen Handy-Simulator, Uebersetzung EN geprueft; echte Ladezeit am Handy ungemessen) | ladebild_handy_NACHHER.jpg |
| M-0503 | UI-76 | Uebersetzung EN | Luecken-Werkzeug meldet 133 Texte ohne Uebersetzung; geprueft: fast alle sind Entwickler-/Testtexte (DevConsole, AdminTestService) oder Format-Texte, die schon per Muster uebersetzt sind -> **echte Spielertexte: nur "Skill freigeschaltet: X" fehlte, jetzt als Muster ergaenzt** | klein | gebaut-ungeprueft (D, Code und Test 36 gruen; im Spiel nicht ausgeloest) | Translations.luau |
| M-0504 | UI-77 | HUD-Kacheln breites Fenster | Kacheln nur klein und am Handy geprueft -> **bei 1508x636 gemessen: Kacheln 84x62 px, Symbol 34 px, Geldfeld mit "$24B" passt, nichts ueberdeckt; echtes Tablet (iPad) im Simulator nicht waehlbar (Geraet "ipad_pro_11" unbekannt)** | klein | behoben fuer breites Fenster (B), Tablet-Geraet ungeprueft | hud_kacheln_breit_1508x636.jpg |
| M-0505 | UI-78 | Start-Titan (Rost-Krake) gegen Referenzen 071/092/094 | Referenz-Titanen sind Roboter-Riesen mit Armen, Beinen und beschrifteten Kernen (Brust, Schulter, Knie, Ruecken); der Start-Titan ist ein Krake mit Augen und Fangarmen, nur ein leuchtender Brustkern sichtbar -> **Schwachstellen als markierte Kerne an mehr Stellen sichtbar machen (8 Teile mit weak/core im Namen sind da, im Nahbild ist nur 1 leuchtend zu sehen)** | mittel | behoben (B, PC): WeakpointController, pulsierende Kugel+Scheibe+Pfeil an 3 Teilen (2 Crit + Kern), Beweis schwachstellen_nachher_pc.jpg; Handy ungeprueft; Pulsieren aus bei LowVfxMode (B Aussehen) | titan_krake_nah_pc.jpg |
| M-0506 | UI-79 | Titan-Schadensstufen | Referenz 094 zeigt fuenf sichtbare Stufen (100/75/50/25/0 Prozent: Rost, Risse, offene Klappe, Explosion); im Spiel nicht gegen die Stufen geprueft -> **Titan bei 75/50/25 Prozent aufnehmen und mit 094 abgleichen** | mittel | offen (ungeprueft) | REF_BOSS_094 |
| M-0507 | UI-80 | Titan im Zustand "Kern offen" | Nach Befehl core_expose (C) zeigt das Spiel Leiste "CORE EXPOSED" und Schild "CORE OPEN!", aber der Titan selbst sieht aus wie vorher: keine Risse, keine offene Klappe, kein Rauch-Wechsel wie in Referenz 094 (25 Prozent) -> **Titan zeigt Schaden am Koerper: Rost/Risse bei 75, Teile fehlen bei 50, Klappe offen und Rauch bei 25** | mittel | offen (C Zustand, B Aussehen); Bestaetigt M-0506 | titan_kern_offen_pc.jpg |
| M-0508 | UI-81 | Titan-Schaden sichtbar (zu M-0506/M-0507) | Titan sah bei jedem Zustand gleich aus -> **neuer TitanDamageController: grauer Rauch unter 75, Funken unter 50, dichter Qualm und Glut unter 25 Prozent (max. 2 Quellen und 1 Licht je Titan, schlanke Stufe bei LowVfxMode, Aufraeumen beim Entfernen)** | mittel | gebaut, Stufe 25 Prozent im Bild gesehen (C Ausloesung per Attribut, B Aussehen); Stufen 75/50 und echter Kampf ungeprueft; Rauch ist dezent, nur Rauch-Pfahl, keine Risse am Koerper | titan_schaden25_rauch_NACHHER.jpg |
| M-0509 | Ton-1 | Geld und Teile einsammeln | Jeder Geld-Zuwachs ab 15 spielte den Verkaufs-Ton, jedes Teil im Rucksack einen Klick, dazu flogen bei jedem Zuwachs Muenzen und Zahlen auf (30 Zuwaechse in 6 s = 30 Toene, D) -> **gebuendelt: hoechstens 1 Verkaufs-Ton je 1,5 s, 1 Sammel-Ton je 1,0 s mit steigender Tonhoehe, 1 Muenzschwarm je 1,5 s, 1 Zahl je 1,2 s** | schwer (Beschwerde des Nutzers) | gebaut, gemessen 30 Geld-Zuwaechse in 6 s = 5 Toene (C); Hoeren nur durch den Nutzer (A offen) | Messung im Studio |
| M-0510 | Kampf-1 | Boss-Angriffe (Slam, Regen) | Warnkreis am Boden und "MOVE!", sonst nichts; Boss steht still (Beschwerde des Nutzers) -> **Geschoss fliegt im Bogen vom Boss zum Kreis und schlaegt dort mit Ring, Funken und Staub ein (alle Bosse mit slam/rain)** | schwer | gebaut: Flug gesehen (B Aussehen), Bogen gemessen (C); Boss selbst bewegt sich weiter nicht (offen), Treffer-Moment im Kampf mit Spieler ungeprueft | nachher_boss_geschoss.jpg |
| M-0511 | Kampf-2 | Boss-Koerper | Boss steht still, keine Angriffs-Haltung, keine Verwandlung je Phase -> **Auftakt-Animation (hochziehen, ausholen), Rueckstoss beim Wurf, sichtbarer Phasen-Wechsel** | schwer | gebaut-gemessen (C), Aussehen im Standbild; Bewegung nur gemessen: Y -11,2 bis -7,7, X/Z zittern; Beweis nachher_boss_bewegt.jpg | ist_boss_steht.jpg |
| M-0512 | UI-82 | Boss-Leiste | Boss-Name steht doppelt ("BOSS: Deep Kraken" und "Deep Kraken - Tentacles") -> **ein Name, Phase als kleine Marke** | klein | behoben (B): Ursache war SignController, der Enabled aller Schilder jeden Schritt ueberschrieb; Fix Attribut HudHidden. Beweis bossleiste_nachher_pc.jpg (Schild Enabled=false) | ist_boss_steht.jpg |
| M-0513 | Modell-1 | 3D-Erzeugung (Meshy Gratis-Tarif) | 100 Credits liegen bereit, aber Dateien (FBX/GLB) sind nicht herunterladbar ("Please upgrade plan to download models"); Probemodell Titan-Krake nur als Vorschau (docs/neubau-360/modelle/titan_krake/vorschau_meshy.png) -> **Nutzer entscheidet: bezahlter Tarif/Extra-Downloads oder anderer Erzeuger; sonst Eigenbau in Blender und Roblox-eigener Mesh-Erzeuger** | schwer | offen (Entscheidung des Nutzers) | vorschau_meshy.png |
| M-0514 | Boss-Phasenwechsel | BossAnimController | Phasen-Schuettelanimation ungeprueft (nur Code, D); Boss-Koerper bewegt sich nur als ganzes Modell, Tentakel einzeln nicht -> **Einzelteile mit eigenen Gelenken, sobald Rigg-Modelle da sind** | mittel | offen | - |
| M-0515 | Kampf-1 | Gegner-Auftakt (EnemyService, AttackFx) | Gegner standen im Auftakt still -> **Koerper duckt sich 0,9 Studs, lehnt zurueck, zittert, danach Einschlag-Burst**; gemessen SpringJumper: Y 3,0 auf 2,1 in 0,8 s, Sprung bis 11,9, Landung am Spieler (C). Foto fehlt (Kamera-Test scheiterte) | schwer | gebaut, gemessen C, Foto offen | Messwerte 23.12. |
| M-0516 | Kampf-1 | Spucker-Geschoss (EnemyService) | Spucker warf nur einen roten Kreis -> **Geschoss im Bogen zum Warnkreis, Einschlag** gebaut; im Spiel NICHT ausgeloest | schwer | gebaut-ungeprueft (D) | - |
| M-0517 | Kampf-1 | alle Gegner | Auftakt-Pose und Einschlag ignorieren LowVfxMode/DisableCameraShake (Server kennt Client-Einstellungen nicht) -> **Zittern und Partikel am Client drosseln** | mittel | offen | AttackFx.luau |
| M-0518 | Kampf-1 | Gegner 3 Angriffe je Typ | Jeder Typ hatte nur 1 Angriff -> **mindestens 3 Angriffe mit Auftakt**. Stand 23.12.: Nahkampf (chaser, tank) Schlag/Bodenschlag/Ausfallschritt und Spucker Einzelwurf/Dreifach-Salve/Grosswurf gebaut und im Spiel gemessen (Warnformen 19, 16, Linie 16; Ausfallschritt v ca. 32 alle ca. 6,7 s; Spucker 13, 3x9, 18). **Noch offen: charger, jumper, bloom, lurker, mender, thief, swarm** | schwer | teilweise behoben (B, ohne Foto) | Messwerte 23.12. |
| M-0519 | Kampf-1 | Gegner-Treffer und Tod (EnemyFxController) | Treffer ohne Rueckmeldung, Tod verschwindet sofort -> **Funken je Treffer, Tod zerfaellt in bis zu 8 Teile**; im Spiel per E-Taste: AnvilBrute HitSeq 2, 2 Funken-Effekte, 5 Teile, Modell weg (B, Foto fehlt) | schwer | behoben (B, ohne Foto) | Messwerte 23.12. |
| M-0520 | Kampf-1 | EnemyService Auftakt/Zustaende | Fehler aus Opus-Rat: Jumper nah rief Nahkampf mit gleichem Zustand "windup" auf (Sprung zum alten Ziel), Ausloesen blieb nach Aggro-Verlust stehen, Treffer- groesser als Warnflaeche -> **Nahkampf eigener Zustand swing, Abbruch bei Aggro-Verlust, Warnlinie 9 breit, Nahkampf-Ring range+1,5** | schwer | gebaut-ungeprueft (D), Spieltest nur SandSkitter/AnvilBrute | EnemyService |
| M-0521 | Kampf-1 | Mender, Bloom, Dieb | Eigene Zuege fehlen: Mender hat 0 Schaden (Beratung), Bloom bewegt sich nie, Dieb-Diebstahl haengt am Nahkampf -> **eigene Moves je Typ (slam, volley, Doppelring)** | mittel | offen | Opus-Bericht |
| M-0522 | UI-Bau | BillboardGui im Spiel | Eigene BillboardGui an Titan-Teilen (und Probe an einem freien Teil) wurden im Spiel NICHT gezeichnet, obwohl Enabled/Adornee stimmten; Spiel-Schilder zeichnen -> **Ursache offen; Marker deshalb als 3D-Teile gebaut**. Lock-on-Ringe in CombatVfxController koennten betroffen sein | mittel | offen (Verdacht) | Probe 23.12. |
