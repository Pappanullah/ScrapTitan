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
