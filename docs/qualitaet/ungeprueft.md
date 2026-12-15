# Ungeprüft (gebaut, aber nicht auf Stufe B)
Mehr als 10 offene Punkte = Sperre: nichts Neues bauen.

| Nr. | Was | Stufe | Warum ungeprüft | Nächster Schritt |
|---|---|---|---|---|
| U-01 | Speichern der Goldschrauben über einen Neustart | D | Studio hat keinen DataStore-Zugriff | nach Veröffentlichen, siehe Nutzer-Tests |
| U-02 | Team-Ziel und Roboter-Freunde mit zwei Spielern | E | kein zweiter Spieler | Mehrspieler-Testlauf in Studio |
| U-03 | Rosa Roboter-Freund (Stufe 2) | D | nie angesehen | im Spiel ansehen |
| U-04 | Angebotskarte nach Umbau der Meldungs-Warteschlange | D | nicht ausgelöst | im Spiel auslösen |
| U-06 | Tageswechsel um Mitternacht | D | Zeit nicht abgewartet | Zeit im Testskript verstellen |
| U-07 | Fenster außer Shop am Handy-Format nach Joystick-Korrektur | D | nicht angesehen | alle öffnen |
| U-08 | Einnahmen aller neuen Geldquellen zusammen | E | nie gemessen | $/Minute messen |
| U-10 | Gamepad B und R2 mit echtem Gamepad | B | nur Tastendruck in Studio | Nutzer mit Gamepad |
| U-14 | Versorgungskiste mit Abstandsprüfung (M-0177) | D | Kiste ist abgeschaltet | erst beim Wiedereinschalten |
| U-15 | Schnellreise-Limit und Schutz unlesbarer Stände (M-0178, M-0179) | D | nicht auslösbar ohne Testwerkzeug | Lune-Test ergänzen |
| U-17 | Zielzeile ohne Meterangabe (M-0152) | D | Testprofil ist über das Tutorial hinaus | frisches Profil spielen |
| U-18 | Fehlerschutz der Dauerschleifen (M-0180) | D | kein Fehler zum Auslösen | Lune-Test ergänzen |
| U-20 | Beute schiebt die Figur nicht mehr (M-0278) | C | Tod per Testskript | normal spielen, mit voller Tasche sterben |
| U-21 | Meldung weicht Fenster und Sieg-Tafel aus (M-0276, M-0277) | C | per Testbefehl ausgelöst | nach echtem Titan-Sieg ansehen |
| U-23 | Schild-Hinweis nur noch einmal (M-0280), neue Farb-Meldung (M-0281) | C | per Testskript | im normalen Kampf und beim Farbkauf ansehen |
| U-24 | Rucksack-Balken weich, Kampf-Meldung über der Bonus-Leiste, „SCHILD WEG“, neue Schild- und Kanonen-Meldung (M-0292, M-0295 bis M-0298) | D | nach der Änderung nicht ausgelöst | im Kampf ansehen |
| U-20 | Anzeigen vor Speichern (M-0313) | D | nicht einzeln ausgelöst | Quest und Kauf im Spiel ansehen |
| U-21 | Meldung beim Tagesgeschenk (M-0314) | D | heute schon abgeholt | Test-Profil mit altem Datum |
| U-23 | Banner rückt unter „VOLLTREFFER“ (M-0345, M-0339) | D | nicht ausgelöst | im Kampf abwarten |
| U-24 | Effekt-Scheiben, Säure-Meldung, „AB!“-Höhe, Team-Ziel-Text, Volle-Tasche-mit-Kern (M-0334/0344/0349/0354/0355/0356) | D | nach dem Umbau nicht erneut ausgelöst | ein Titan-Kampf am Handy |
| U-25 | Vereinfachte Meldungen, Tausch-Reiter, Reiter-Schrift, Titan-Grube-Text (M-0363 bis 0365, 0369, 0373, 0374) | D/C | Meldungen brauchen die jeweilige Situation | im Spiel auslösen |
| U-26 | Wegpfeile blau, Spring-Treffer-Text, schmalere Sieg-Tafel, Balken ab 10 %, „Freigeschaltet“ größer (M-0346, 0189, 0357, 0361, 0377) | D | nicht einzeln angesehen | Tutorial, Sprung und Sieg am Handy |

## Verlauf 2026-12-15 (nur Stufe C, deshalb bleiben die Zeilen oben stehen)

- Sieg-Tafel per Testskript ausgeloest (Remote RaidMvpBanner, Studio 1643x519): Tafel „TITAN DOWN! / Your share: 100% · +$250“ steht mittig ueber der Figur, verdeckt weder Schneide-Knopf noch Titan-Leiste, verschwindet nach ca. 3 s, 0 Skriptfehler. Betrifft U-21, U-23, U-26. Offen: Handy-Breite (350) und echter Sieg.
- Echter Kampf bis Kern per Testskript: Schnitt, „CORE EXPOSED!“, „CORE! Take it to your Dock · +$250“, „New Titan in 2s...“ gesehen (B), 0 Fehler. Roter Knopf „GO AROUND!“ erscheint, wenn die Figur zu weit vom Arm steht.
- Nummern U-20, U-21, U-23, U-24 kommen doppelt vor; bei der naechsten Pflege neu durchnummerieren.
- Sieg-Tafel in Handy-Breite (iPhone 7, 667x375, Handy-Simulation, Aussehen = B, Ausloesung per Testskript = C): Tafel passt komplett auf den Bildschirm, Text „TITAN DOWN! / Your share: 100% · +$250“ lesbar, liegt zwischen Steuerkreuz links und Sprung-Knopf rechts, verdeckt weder Titan-Leiste noch Tasche noch Shop-Knopf, 0 Fehler. Betrifft U-26 (schmalere Tafel). Mit Titan im Bild (Schneide-Knopf rechts unten) nicht gleichzeitig gesehen.
- Sieg-Tafel mit Titan und Schneide-Knopf im Bild (iPhone 7, 667x375): VORHER klebte die Tafel am Schneide-Knopf (Abstand ca. 7 px, Saege-Symbol beruehrte den Rand). Aenderung in MainHud.luau (_showMvpBanner): auf schmalen Schirmen 40 px nach links. NACHHER Abstand ca. 30 px, Steuerkreuz bleibt frei, laengerer Text „+$12500“ passt. Aussehen = B, Ausloesung per Testskript = C. Rauchtest 37 PASS, 0 FAIL, 0 Fehler; Release-Gate EXIT 0 (27/27). U-26 „schmalere Sieg-Tafel“ gilt damit fuer das Aussehen als geprueft, bleibt wegen Stufe C und echtem Sieg trotzdem in der Liste.
- Gleichzeitige Meldungen (iPhone 7, Testskript: Sieg-Tafel + 3 Toasts): Waehrend die Tafel steht, bleiben Toasts weg (B). MANGEL gefunden und behoben: zwei Toasts kurz nacheinander ueberschrieben sich, „AB! +$250 Kern-Bonus“ ging verloren (nur „Neue Farbe...“ blieb). Aenderung in MainHud.luau (_showToast): laufende Meldung bleibt, bis zu 3 weitere warten in Reihe, „+Teil“-Meldungen entfallen waehrend einer wichtigen. Beleg: Mitschnitt der Label-Aenderungen 0.3 s AB! -> 2.9 s Neue Farbe -> 5.4 s Talent-Punkt, je 2.5 s, nichts verloren, nichts uebereinander (B, Ausloesung C). Rauchtest 37 PASS/0 FAIL/0 Fehler, Release-Gate EXIT 0. Betrifft U-21, U-23; echter Sieg mit echten Meldungen bleibt offen.
- U-03 Roboter-Freund Stufe 2 (rosa) und Stufe 3 (gold): im laufenden Spiel angesehen (Spielstand-Anzeigewert „Screws“ nur auf dem Client gesetzt = C, Aussehen = B; Server und Spielstand unberuehrt). Rosa: runder Koerper, Visier mit zwei cyan Augen, weisser Bauch, dunkle Haende und Fuesse, folgt rechts hinter der Figur. Gold: gleicher Koerper in Gelb mit roter Krone. Von vorn und hinten gesehen, 0 Fehler in der Konsole. U-03 damit auf Aussehen erledigt; offen bleibt nur, ob er nach 6 echten Goldschrauben erscheint (echter Spielverlauf).
- U-04 Angebotskarte (ContextOffer, iPhone 7, per Testskript ausgeloest = C, Aussehen = B): Karte erscheint und verschwindet nach der eingestellten Zeit, 0 Fehler. MAENGEL gefunden und behoben (ContextOfferHud.luau): (1) Schrift nur 11 bis 13 px, (2) Schliessen-X nur 20x20 px, (3) laengerer Text wurde mit „...“ abgeschnitten. Neu am Handy: Karte 310x80, Titel 17 px, Text 14 px, X 40x40, Text reicht bis zum X, wenn kein Kaufknopf da ist. Erste Fassung (380 breit) deckte den SHOP-Knopf ab und wurde auf 310 verkleinert; jetzt Abstand zu SHOP links und Schneide-Knopf rechts. Karten mit Kaufknopf bleiben bis zu einer echten Artikel-Nummer unsichtbar (Code, D). PC-Fassung unveraendert (Code, D). Rauchtest 37 PASS/0 FAIL/0 Fehler.
- U-07 Fenster in Handy-Breite (iPhone 7, Fenster per QA-Attribut geoeffnet = C, Aussehen = B). Neu angesehen: Tausch & Team, Drohnen, Pass & Schmiede, Pokale; Sammlung (Teile) erneut. Klicks auf Reiter gehen in Studio nicht durch (bekannt), darum Sammlung Kerne/Farben, Aufgaben Woche/Jagd, Talente-Reiter und Optionen-Reiter NICHT gesehen. MAENGEL behoben: (1) Tausch-Fenster war leer, ohne Text -> jetzt „Noch niemand da zum Tauschen. Lade Freunde ein!“ (mit englischer Uebersetzung); (2) Reiter-Schrift in Tausch und Pass nur 14 px (am Handy ca. 10 px) -> 18 px am Handy. MAENGEL offen: Drohnen-Fenster zeigt bei drei freien Drohnen nur ein „✓“ ohne Wort (unklar, ob man tippen soll) und alle vier Symbole sind derselbe weisse Diamant; Pokale-Fenster zeigt ohne Ziel dauerhaft „Loading dock showcase...“ in leerer blauer Flaeche; Tausch und Pass sind abgeschaltet (Flaggen), ob Spieler sie ueberhaupt erreichen, ist ungeklaert. Rauchtest 37 PASS/0 FAIL/0 Fehler.
