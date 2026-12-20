# Vorher: Messung und Befunde (19./20.12.2026, Studio-Play, Test-Speicher)
Format: Studio-Viewport 1314x420 (breit, entspricht ca. 1920x477-Verhaeltnis). Beweisstufe B (im laufenden Spiel gesehen, Shop per Taste B geoeffnet), Hochformat/Handy-Simulation und 1920x1080 stehen noch aus.

## Zahlen (HUD, Ruhezustand)
- FPS 60.5 im Studio (Desktop, **nicht** Handy; Handy-FPS offen, nur Du kannst echt messen).
- GUI-Instanzen gesamt: 5322 (MainHud 3071, CollectionGui 805, DevConsoleGui 1092, GearGui 109 ...). DevConsole 1092 Instanzen im Hintergrund ist teuer fuer Handy (Befund B-01).
- Top-Level-Elemente MainHud: TitanBossFrame 440x38, StartMoneyCard 222x72, StartMenuRow 228x52, StartSettingsBtn 52x52, NextGoalPill 270x48.

## Bilder
- `hud/hud_breit_1643x525.jpg`, `shop/shop_breit_1643x525.jpg`

## Befunde HUD (B)
- H-01 Mehrere gelbe Kreise (Muenz-/Marker-Punkte) schweben ueber der Oberflaeche, ohne Bezug (links neben der Geldkarte, am Beutel-Symbol).
- H-02 Menuekacheln MAP / GEAR / BOOK / DEV: flach, ohne Symbole, unterschiedliche Groessen, DEV im Spiel sichtbar fuer normale Spieler?
- H-03 Zahnrad oben rechts ist jetzt gezeichnet (gut), aber ohne Beschriftung und sehr dunkel hinterlegt.
- H-04 "Kaufe jetzt: Tempo" Leiste nutzt viel Platz unten Mitte.

## Befunde Shop (B)
- S-01 Gelbe Kreise sind `FlyingCoin` aus `ScrapTitanFeedbackGui` (Muenz-Flug zum Geld, per Abfrage im laufenden Spiel bestaetigt, B). Sie fliegen **ueber** dem Fenster (Anzeigereihenfolge hoeher). Gewollter Effekt, aber im Fenster stoerend; Loesung: waehrend offenem Fenster ausblenden oder hinter Fenster legen. Gelbe Kreise liegen **auf** dem Fenster und verdecken "UPGRADE" und den Beutel.
- S-02 Karte "Bag": "480 MAX Kilos to carry" ueberlagern sich, Schrift unlesbar.
- S-03 Schliessen-Knopf zeigt ein kleines "x" (Buchstabe) statt gezeichnetem Kreuz, Ecke ragt aus dem Fenster.
- S-04 Karten nur 4, Titelband blau mit goldenem Strich, keine Hinweise auf Seltenheit/Preis-Staffelung.
- S-05 Englisch/Deutsch gemischt ("Kilos to carry", "Level 8", "Bag").
- S-06 Hintergrund der Welt scheint durch, Fenster ohne Abdunklung.

## Korrekturen und erste Fixes (Stufe B, Bild `shop_nachher/shop_breit_nachher1.jpg`)
- **S-05 war falsch:** Die Mischung Deutsch/Englisch kommt vom Uebersetzungssystem (Studio lief auf Englisch: `Translations.luau` "Kilo tragen" -> "Kilos to carry"). Kein Fehler im Fenster, aber "Level"/"Stufe" ist ein Hinweis auf Sprachabhaengigkeit.
- S-01 behoben: Muenzflug startet nicht, solange ein Fenster offen ist (Spieler-Attribut `UiWindowOpen`, gesetzt in `UiTheme._trackOpenWindow`, gelesen in `FeedbackController._flyCoins`). Im Bild keine gelben Kreise mehr (eine Aufnahme, bei offenem Fenster).
- S-02 behoben: MAX steht in goldener Stufenzeile ("Level 7 - MAX"), kein ueberlappendes Feld mehr.
- S-03 behoben: Schliessen-Knopf mit gezeichnetem weissen Kreuz (zwei gedrehte Balken) statt Buchstabe. Ecke ragt weiterhin ueber den Rand (offen).
- Nicht geprueft: Handy-Hochformat, Beruehrung, andere Fenster, `/smoketest`. Konsole sauber bis auf bekannte Warnungen (rbxassetid 203785492 Typfehler, WaitForChild ScrapTitanArena) - **vorher schon vorhanden? nicht verglichen**.

## Bildrahmen (Gemini) im Shop, Stufe B (1 Aufnahme, `shop_nachher/shop_breit_nachher2_bildrahmen.jpg`)
- 5 Bilder hochgeladen (4 Fenster-Farben + Koerper-Ausschnitt), IDs in `AsphaltPbrAssets.UiFrames`. Genutzt wird bisher nur `BodyFrame` (9-Slice, getoent) hinter dem Fensterinhalt, Schalter `FeatureFlags.UI_FRAME_SKIN`.
- Wirkung klein: Der Bildrahmen ist nur am Rand und an den unteren Nieten sichtbar, der Inhalt deckt fast alles. Kein "Wow". Die Titelband-Bilder (Amber/Gruen/Cyan/Violett) sind noch ungenutzt, weil Ring und Kreuz fest im Bild sitzen.
- Offen: Handy-Hochformat, andere Fenster, Titelband aus Bild.

## Weg 1: Rahmen aus Formen (Stufe B, 1 Aufnahme `shop_nachher/shop_breit_nachher3_formen.jpg`)
- Alle Fenster ueber `createModalShell`: silberner Rand (7 px), 4 Kupfer-Nieten mit Glanzpunkt, Titelband in der Akzentfarbe des Fensters (Shop = Amber) statt immer Hellblau.
- Nur der Shop im Spiel gesehen. Andere Fenster (Gear, Quests, Index, ...) NICHT gesehen: Akzentfarbe kann dort weiss-auf-hell-Kontrast verschlechtern (offen, Kontrastpruefung fehlt).
- Neuer Befund S-07: schwebender Geld-Text "+$184" liegt ueber dem offenen Shop, ueberdeckt "Level 7 - MAX".
- Neuer Befund S-08: Der Titel "SHOP" auf Amber hat nur duenne Kontur; Kontrast nicht gemessen.

## Weitere Fenster mit neuem Rahmen (Stufe B, je 1 Aufnahme, `fenster_nachher/`)
- OPTIONEN (Cyan-Band): sauber, Schalter und Text lesbar.
- WERKSTATT (Amber-Band): Rahmen ok; Zeilen waren leer, weil ich das Fenster per Skript sichtbar geschaltet habe (Inhalt baut sich beim echten Oeffnen auf). **Kein Beleg fuer den Inhalt**, nur fuer den Rahmen.
- S-07 behoben (Code): schwebende "+$"-Zahl erscheint bei offenem Fenster nicht mehr. Im Spiel noch nicht gegengeprueft.
- Nicht gesehen: Karte, Sammlung, Aufgaben, Talente, Geschenk, Pass, Stil, Pokale, Starterpaket, Drohnen.

## Kontrast Titelband und Glyph-Platzhalter (20.12.2026)
- Messung (Unteragent, Python, Stufe C): weisser Titel auf allen 17 Fensterbaendern unter 4.5:1 (Amber 2.2, Gold 1.7, Cyan 2.3, Gruen 2.2, Magenta 3.7).
- Fix: `_kitFrame` rechnet den Kontrast; unter 4.5 wird der Titel dunkel (OUTLINE-Farbe, 5.0 bis 10.9:1 gerechnet). Im Spiel gesehen: DROHNEN (Cyan) und AUFGABEN (Gruen) lesbar (Stufe B, je 1 Aufnahme `fenster_nachher/`). Shop/Optionen/Gold/Magenta nach dem Fix noch nicht gesehen.
- Platzhalter: Shop/Drohnen/Quests nutzen gezeichnete Symbole (Unteragent, Stufe D); DROHNEN im Spiel gesehen (Symbole vorhanden, Stufe B). Quest-Symbole in der Kopfzeile nicht gesehen.
- AUFGABEN-Aufnahme: Code-Eingabe und Redeem-Knopf liegen ueber Schrottjagd-Text. Ob echt oder weil ich das Fenster per Skript eingeblendet habe (alle Reiter-Seiten sichtbar), ist ungeklaert -> beim echten Oeffnen und Reiterwechsel pruefen.
## Fehlende Fenster (Unteragent, nur Code gelesen, D)
Nicht im Code: Gluecksrad, Offline-Verdienst, Update-Log, Ladebildschirm, eigener Todes-/Sieg-Bildschirm als Fenster, eigener Kauf-Bestaetigungsdialog (Roblox-Dialog). Rangliste nur als Welt-Tafeln im Hub, kein Fenster. Vorhanden: Tauschen (TradeModal), Tagesgeschenk, Dev-Konsole (F9), Zwei-Klick-Bestaetigung (WindowKit.confirmClick), Tutorial, Toasts/Banner, Gefahrentod-Overlay, Sieg-Banner.

## Handy Hochformat (Geraete-Simulation iPhone 17 Pro, Viewport 401x778, Stufe B fuer Aussehen, C fuer Beruehrung/Leistung)
Bilder: `handy_hochformat/hud_401x778.jpg`, `shop_401x778.jpg` (Shop per Taste B geoeffnet).
- P-01 (schwer): Die gruene Leiste "Kaufe jetzt: Tempo" liegt ueber den Knoepfen SHOP und MORE und verdeckt sie fast ganz.
- P-02 (schwer): Joystick (links) und Sprungknopf (rechts) liegen auf SHOP/MORE bzw. auf der Leiste; Hauptmenue-Zeile MAP/GEAR/BOOK/DEV mitten im Bild verdeckt die Spielfigur.
- P-03 (schwer): Im Shop sind Texte winzig (Level, UPGRADES, Preise ca. 7 bis 9 px bei 401 px Breite), Regel ist >= 14 px. Fenster wird zum Passen stark verkleinert (UIScale).
- P-04 (mittel): Geldkarte, Bonus-Pille und Boss-Leiste ueberlappen oben; "+$184"-Zahl schwebt ueber der Figur; gelbe Punkte-Muenzen um die Figur.
- P-05: Beim Einblenden per Skript (ohne Oeffnen) war das Fenster beidseitig abgeschnitten; beim echten Oeffnen (Taste B) passt es. Kein Fehler, nur Hinweis, dass nur das echte Oeffnen zaehlt.
- Studio-Geraetesimulation danach zurueckgesetzt (StopSimulationAsync).

## Korrektur und Fix Handy Hochformat (Simulator VOR dem Start gesetzt, Stufe B fuer Aussehen)
- **P-01 war falsch**: SHOP/MORE lagen nur deshalb unter der Kaufleiste, weil der Simulator erst nach dem HUD-Aufbau auf Handy gestellt wurde. Beim echten Start stehen sie unter der Geldkarte.
- P-02 bearbeitet: MAP/GEAR/BOOK stehen hochkant unter SHOP/MORE, die Kaufleiste liegt ueber Stick/Sprungbereich (`UiTheme.placeByOrientation`). Bild `handy_hochformat/hud_nachher.jpg`. Beruehrung nicht geprueft (C).
- Offen: P-03 (winzige Shop-Schrift), P-04 (Ueberlappung Geld/Bonus/Boss oben, "TEAM GOAL" ragt links hinein), Muenzen und "+$" um die Figur.
