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
