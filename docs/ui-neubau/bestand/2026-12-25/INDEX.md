# Bestandsaufnahme UI, 25.12.2026 (Stufe B: im Spiel gesehen)

Aufnahme: Studio-Play-Test, Test-Speicher. PC = Studio-Fenster 1423 x 414 (nicht 1920 x 1080; Fenstergroesse laesst sich per Werkzeug nicht aendern, 1920 x 1080 folgt von Hand). Handy = Simulation iphone_17_pro quer, 750 x 381.
Nicht herstellbar ohne Spielverlauf, noch ohne Bild: Handel (Schalter aus), Tod-/Respawn-Ansicht, Boss-Leiste, Kampfzahlen, Combo-Banner, Tutorial-Hinweise, Ladebild, Kauf-Bestaetigung, Offline-/Verbindungs-Hinweis, Zustand "gedrueckt" im Spiel.

## Gesamtbild
- hud_normal_pc / hud_normal_handy: Geldkarte, Beutel, Titan-Leiste, SHOP, MORE, MAP, GEAR, BOOK, DEV, Zahnrad, Bonus, Kaufknopf. Maengel: Titan-Leiste = duenne Schrift in schwarzer Pille, sieht nach Platzhalter aus; Welt-Schilder WUES (am Rand abgeschnitten, ASCII-Umlaut), SUEMPFE, DRONES wirken wie ein anderes Spiel; Bonus-Pille und DEV/Zahnrad ohne gemeinsame Form; Knopfreihe unten links 5 verschiedene Formen/Farben ohne System; Handy: Schilder FRIENDS/Y hinter der Geldkarte.
## Fenster (PC und, wo vorhanden, Handy)
- shop_upgrades_*: Kartenecken mit goldenen Klammern doppelt zum Fensterrahmen; Kopfleiste = grosser Verlaufsbalken mit kleiner Schrift links, viel Leerraum; Kartenkoepfe in Vollfarbe ohne Rahmen; Zahlenzeile "360 >> 440" in Schrift mit hartem Strich.
- shop_boosts_*: Kartenkoepfe umbrechen ("2x money, 30 / minutes"), Beschreibung am Rand abgeschnitten ("Everything pays double"), "FREE TEST" auf allen vier Karten gleich, Pfeil-Hinweis ueberdeckt Karte.
- sammlung_teile/kerne/farben_pc, sammlung_teile_handy: flache dunkle Karten ohne Rahmenstil (anders als Shop), Zaehlerpunkt oben rechts, "Found: 33 of 34" ohne Fortschrittsbalken, grosse Leerflaeche unten bei Kerne/Farben.
- aufgaben_heute/woche/jagd/code_*: Reiter schoen, aber Karte "Open" als grauer Balken (wirkt gesperrt); Woche: Fortschrittsbalken voll, Knopf "Claim!" anderer Stil; Jagd: leeres Kopffeld mit Schraube; Code: grosse Leerflaeche.
- talente_sammeln/tricks/geld/rebirth_*: Karten flach navy, "Owned" gelb ohne Zustandsform, kein Unterschied gekauft/gesperrt/leistbar; Rebirth-Seite Textwand ohne Bild.
- stil_dock/titel_*: Dock-Vorschau gut, Titel-Karten nur Text (7 Stueck ohne Bild), Farben pastell.
- geschenk_*: Truhenkarten mit goldenen Eckklammern, "TODAY" winzig unter dem Betrag, Claim-Balken riesig.
- einstellungen_ton/bildschirm_*: Schalter und Regler brauchbar, aber halbe Flaeche leer, zwei Schalterformen (OFF rosa, ON gruen), Kopfleisten-Zahnrad doppelt zum Fensterrahmen.
- pass_forge_*: eigener Stil (flache Zeilen, anderes Reiterbild), Texte deutsch im englischen Spiel (ABHOLEN, RELIKT-SCHMIEDE, MAX TIER ERREICHT), Zahnrad als Symbol fuer den Pass.
- drohnen_*: gut lesbar; Karten zu hoch, grosse Leere zwischen Text und Knopf.
- karte_*: Namen in zwei Zeilen und unterschiedlich ausgerichtet, Schloss-Symbole winzig, Geld-Pillen verschieden breit, Fusszeile "Tap an island." einsam.
- werkstatt_*: Kopfleiste mit Waehrungen sehr klein, Zeilen zwei Stile (graue Balken mit Zahlen vs gruener Knopf), Pfeil unten ueberdeckt Zeile.
- mehr_menue_*: sechs Kacheln, Schrift mit hartem Strich, Zierstifte unten in den Kacheln, Zaehlerpunkte unterschiedlich.
- schaufenster_leer_pc: Fenster fast leer (ein Satz), riesige blaue Leerflaeche.
## Meldungen
- toast_und_titan_banner_pc, toast_handy, toast_ueber_werkstatt_pc: Toast = grosse Schrift in schwarzem Balken, ohne Rahmen/Symbol, Farbe nur der Text; deutsch im englischen Spiel; "NEW TITAN"-Banner ebenfalls ohne Rahmen. Das Kit hat Toast-Rahmen (Rahmen_ToastErfolg, Fehler, Info, Warnung, Belohnung), sie werden hier nicht benutzt.
- seltener_fund_*: dunkler Kasten mit goldenem Rand, aber kein Symbol, keine Staffelung nach Seltenheit.
- siegestafel_*: flaches orangenes Rechteck mit Text, keine Banner-Grafik (Rahmen_BannerSieg existiert ungenutzt); Handy: deckt Bildschirm.
## Kit-Tafeln (alle 474 Bilder des heutigen UiKit, mit Namen)
- icons_tafel_1..4_pc: 255 Symbole. Einzeln stimmig (gleicher gemalter Stil, Strichstaerke), aber Stil ist "gemalt", die Fenster darum "flach": Bruch. Viele Varianten (Rucksack x4, Cutter x9, Abzeichen x8, Truhen x12) die im Spiel nie vorkommen.
- kit_knoepfe_1..4_pc: 115 Knopfbilder, 5 Zustaende je Knopf. Wird im Spiel nur zum Teil benutzt (Pille, Primaer Gruen, Tab); Radio/Rebirth/Gold-Kauf/Max/Minus kaum.
- kit_karten_1_pc, kit_rahmen_1_pc, kit_leisten_1_pc: Rahmen, Titelbaender, Toast- und Banner-Rahmen, Leisten (Leben, XP, Combo). Viele fertige Teile, die das Spiel nicht einsetzt.
