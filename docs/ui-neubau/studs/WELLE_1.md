# Studio-Welle 1: Haupt-HUD und Kampf (Stand 25.12.2026)

## Erledigt
- Vorher-Fotos vor der ersten Aenderung (Beweis B): docs/neubau-360/fotos/ui_welle1_vorher_pc.jpg und ui_welle1_vorher_handy.jpg (iPhone 17 Pro, Querformat). Gesehen: das heutige HUD ist hell und bunt (Kacheln MAP, GEAR, BOOK, SHOP, MORE, Beutel-Anzeige), kein Schrottwerk-Stil.
- Tokens in src/client/ui/UiTheme.luau eingebaut (Beweis C: stylua, selene 0/0/0, Tests 38 von 38, Gate bestanden): COLORS DONE, LOCKED, STEEL, STEEL_BLUE, INK, WINDOW_INNER, RARITY_RARE, RARITY_EPIC, RARITY_LEGENDARY, RARITY_MYTHIC; Tabellen RARITY_SHAPES, EDGE, OUTLINE_PX, SHADOW, GLOSS, GRID, GAP_MIN, TAP_MIN, FONT_STEPS. Noch von keinem Fenster benutzt, also keine sichtbare Aenderung.

## Upload-Stand: 12 von 33 hochgeladen (HUD-Teile und Leisten, siehe ASSETS.md); offen sind Slots, Symbole, Skills, Joystick-Marker (21 Bilder)

## Urspruengliche Liste (Regel: Hochladen nur nach "Upload jetzt <Dateiname>")
Das neue HUD und der Kampf brauchen diese 33 Bilder aus docs/ui-neubau/studs/material/ in Roblox (Gesetz 2: die rbxassetid-Nummern gehoeren danach nur in AsphaltPbrAssets.luau):
- HUD-Teile (6): studs_hud_knopf_eckig_v, studs_hud_knopf_rund_gruen_v, studs_hud_medaillon_v, studs_hud_pill_waehrung_v, studs_hud_pill_zeit_v, studs_hud_platte_breit_v
- Leisten (6): studs_leiste_01 bis 04, 09, 10
- Slots (4): studs_slot_02 bis 05
- Menuesymbole (8): studs_sym_menue_01 bis 08
- Waehrung und Waffen (5): studs_sym_wk_01, 02, 03, 05, 08
- Faehigkeiten (3): studs_sym_skill_01, 03, 05
- Joystick-Marker (1): studs_sym_selten_01
Gemini-Nutzungsbedingungen sind noch nicht geprueft (M-1026): vor dem Upload klaeren.

## Einbauregeln fuer Welle 1
- Fenster und Leisten als ImageLabel mit SliceCenter (1 Knoten je Teil, M-1024); Masse aus den messung.json-Dateien, fuer die HUD-Teile erst messen.
- Alles ueber UiTheme-Tokens, keine Zahlen in MainHud (Gesetz 5: keine neuen aeusseren locals in MainHud.init(), nur Modul-Helfer darueber).
- Tippflaechen mindestens 44 px, Abstand 12 px, Schrift mindestens 14 px, Kontrast 4,5:1; LowVfxMode = statisch, keine Dauerschleifen in RenderStepped.
- Nachher-Foto vom selben Standpunkt, /smoketest, Bildrate (PC 60, Handy-Simulation 30), Knoten- und Speicherzahl.

## Einbau Schritt 1 (25.12.2026): 5 der 12 Bilder sitzen im HUD
Neues Modul src/client/ui/StudsUi.luau (Haut auf bestehende Flaechen; fehlt ein Bild oder ist UI_BILDER aus, bleibt der alte Look). Kennungen aus AsphaltPbrAssets.StudsUi.
- Geld-Karte (StartHud): hud_pill_waehrung (Muenze im Sockel, Betrag im Kanal). PC 200x67, Handy 138x46.
- Taschen-Leiste unter der Karte: leiste_01 leer, leiste_02 gruen, leiste_10 rot ab 85 Prozent voll. PC 200x28, Handy 138x20.
- Zahnrad-Knopf oben rechts: hud_knopf_eckig (52x52).
- Bonus-Anzeige oben rechts (PlaytimeGiftHud): hud_pill_zeit (180x44, Schrift 16).
- Handy: Menuereihe SHOP/MEHR rueckt 12 px nach unten (STUDS_TOUCH_SHIFT), sonst Abstand unter 12 px.
- Noch ohne Platz im HUD: hud_knopf_rund_gruen, hud_medaillon, hud_platte_breit, leiste_03, 04, 09 (siehe M-1031, M-1032).

Messung in Studio (Test-Kopie der Skripte, Play, iPhone 17 Pro quer, Beweis B/C):
- Abstand Tasche-Leiste zu Menuereihe 18,5 px, Menuereihe zu MAP-Kachel 12,5 px (Soll 12). PC: Karte bei y=8, nichts ueberlappt (Bild).
- Schrift: Betrag 24 px, Tasche-Text 14 px (TextBounds 13). Zahnrad 52 px Tippflaeche.
- Bildrate Handy-Simulation 90 bis 92 pro Sekunde (Soll 30); PC-Messung steht aus.
- /smoketest: SMOKE_PASS 40, SMOKE_FAIL 0, Server-Fehler 0, Client-Fehler 0. GUI-Knoten 5288 (Vergleichswert vorher nicht erhoben).
- Fotos: docs/neubau-360/fotos/ui_welle1_nachher_pc.jpg und ui_welle1_nachher_handy.jpg (PC-Foto: Ansicht ohne Handy-Anpassung).
- Fuellung der Tasche-Leiste mit 60 Prozent von Hand gesetzt und gesehen (Bild); echter Spielstand mit Beute nicht getestet.

Wichtig: Das Rojo-Plugin ist in diesem Studio nicht verbunden; die drei geaenderten Skripte und StudsUi wurden nur als Test-Kopie in die offene Place geschrieben (nicht gespeichert). Die Quelle ist das Repo.

## Einbau Schritt 2 (25.12.2026): Titan-Leiste und Ziel-Pille
- Titan-Leiste (MainHud, eine Zeile ueber StudsUi.titanBar, 0 neue Locals): Rahmen leiste_09, Fuellung leiste_10 rot, bei Kern offen leiste_04 cyan; die Fuellbilder sind auf die ganze Leiste gedehnt und im Kanal zugeschnitten (StudsUi.fitBar). Hoehe bleibt 38 px, darunter verschiebt sich nichts. Schrift im Kanal, Tier-Plakette im Kanal rechts.
- Ziel-Pille unten (NextGoalPill, 330x48): leiste_03 als leere Leiste, leiste_02 grün als Fortschritt.
- StudsUi laedt alle Bilder beim Start vor (ContentProvider:PreloadAsync); ohne das fehlte die Fuellung auf dem ersten Bild.
- Gemessen/gesehen in Studio (Test-Kopie, Beweis B): PC und iPhone 17 Pro quer, Fuellung 55 Prozent zeigt sauber, Schrift 357 px in 424 px Feld, Foto docs/neubau-360/fotos/ui_welle1_titanleiste_nachher_handy.jpg.
- Grenze: MainHud.luau ist fuer Studio-Skripte zu gross (ueber 200000 Zeichen); die echte Zeile ist nicht in Studio gelaufen (M-1036).
- Noch ohne Platz: hud_knopf_rund_gruen, hud_medaillon, hud_platte_breit (sie gehoeren in Fenster und Skill-Leiste, spaetere Wellen), leiste_04 nur als Kern-offen-Fuellung, leiste_09 als Titan-Rahmen.

## Upload-Stand (25.12.2026, nach "Ja, lade die 21 fehlenden Bilder hoch"): 33 von 33 hochgeladen
Alle 21 restlichen Bilder (Slots 02 bis 05, Menuesymbole 01 bis 08, Waehrung und Waffen 01, 02, 03, 05, 08, Faehigkeiten 01, 03, 05, Joystick-Marker) sind hoch und stehen in AsphaltPbrAssets.StudsUi und ASSETS.md. Noch nicht in einem Fenster benutzt. Der Moderationsstatus fuer andere Spieler ist weiter unbekannt (M-1033).

## Einbau Schritt 3 (25.12.2026): Menuesymbole
- Gadget-Leiste (MainHud, GadgetHotbar) ist im Start-HUD ausgeblendet (StartHud HIDDEN_NAMES) und wird deshalb in dieser Welle nicht umgebaut; ihre Slots (slot_02 bis 05) bleiben fuer die Kampf-Welle.
- Eingebaut (StudsUi.icon und StudsUi.swapTileIcon, eigene Bilder Fit im bestehenden Platz): Shop-Knopf sym_menue_01, Zahnrad sym_menue_05, Kacheln Karte sym_menue_04, Werkstatt sym_menue_02, Buch sym_menue_06, im Mehr-Fenster Sammlung 06, Aufgaben 03, Geschenk 07.
- Ohne passendes Symbol (bleiben gezeichnet): Mehr-Knopf, Stil, Talente, Freunde, sym_menue_08 (Fahne, gehoert zum Pass).
- Gemessen in Studio (Beweis B): PC 62 Bilder/s im Handy-Simulator, Symbole 32 px (Kacheln Handy), 55 px (Mehr-Fenster), Rauchtest 40 bestanden, 0 durchgefallen, Server- und Client-Fehler 0.
- Fotos: docs/neubau-360/fotos/ui_welle1_menuesymbole_nachher_handy.jpg und ui_welle1_mehrfenster_nachher_pc.jpg.
- Gefundener Fehler: Die Kachelhaut liegt auf ZIndex 35 und deckt die Halo (34) zu; das Symbol sitzt deshalb in einem eigenen Halter auf der Kachel.

## Einbau Schritt 4 (25.12.2026): Kampf-Knopf
- Das Kampf-HUD des Start-HUDs besteht nur aus dem Schneiden-Knopf (CutButton, erscheint nahe am Titan) und der Titan-Leiste (Schritt 2). Magnet, Boost und Gadget-Leiste sind ausgeblendet.
- Schneiden-Knopf: Saegeblatt-Symbol sym_wk_05 (eigenes Bild, Fit, 36 px) statt des gezeichneten Symbols; Haut und Faerbung je Zustand bleiben (CutterController).
- Ohne Platz im sichtbaren HUD, bleiben fuer Fenster und Talente: sym_wk_01 (Muenze), 02 (Zahnrad), 03 (Kristall), 08 (Bombe), sym_skill_01, 03, 05, Slots 02 bis 05, sym_selten_01 (Joystick-Marker; der Stick kommt von Roblox).
- Gemessen in Studio (Beweis B), Handy-Simulator: Bildrate in drei Messungen 74, 53, 40 (Ziel 30); PC-Foto und Handy-Foto in docs/neubau-360/fotos/ui_welle1_kampf_nachher_pc.jpg und _handy.jpg. Knopf von Hand sichtbar gemacht (kein Titan in Reichweite getestet).

## Einbau Schritt 5 (25.12.2026): Schneiden-Knopf am Handy verschoben
- StartHud: auf kleinen Handys (kuerzere Seite bis 500) sitzt der Knopf 318 px vom rechten Rand statt 174, damit Robloxs Werkzeugleiste (Kamera-Knoepfe) ihn nicht mehr verdeckt. Gemessen (Beweis B, Handy-Simulator 750x381): Knopf x 432 bis 592, Leiste beginnt ca. 604, Abstand ca. 12 px; Ziel-Pille y 269 bis 317, Knopf y 153 bis 221, kein Ueberlappen. Foto: docs/neubau-360/fotos/ui_welle1_kampf_knopf_verschoben_handy.jpg.
- Grenze: Die Lage der Roblox-Leiste ist von Roblox bestimmt; auf echtem Geraet ungeprueft (M-1044).
