# Studio-Welle 2: Shop (Stand 25.12.2026)

## Erledigt
- Vorher-Fotos vor der ersten Aenderung (Beweis B): docs/neubau-360/fotos/ui_welle2_shop_vorher_pc.jpg und ui_welle2_shop_vorher_handy.jpg (iPhone 17 Pro, Querformat). Gesehen: Shop-Fenster mit blauem Rahmen, orangem Titelband, Reitern UPGRADES und BOOSTS, vier bunten Karten (Power, Bag, Speed, Magnet) mit gruenem Preis-Knopf. Am Handy liegt Robloxs Werkzeugleiste ueber der rechten Karte und dem X-Knopf (Roblox-Seite, M-1047).

## Bilder, die Welle 2 braucht (alle fertig in docs/ui-neubau/studs/material/, noch NICHT hochgeladen)
Regel: Hochladen nur nach "Upload jetzt <Dateiname>".
- studs_fenster_01_v.png (524x380): Fenster mit Titelband oben, dunkle Einsatzflaeche, Nieten (Rahmen)
- studs_xknopf_01_v.png (433x432): roter X-Knopf
- studs_tab_01_v.png (505x206): Reiter aktiv (orange); studs_tab_04_v.png (505x207): Reiter ruhend (braun)
- studs_karte_01_v.png (372x527): Upgrade-Karte, Hochformat mit Namensplakette unten
- studs_knopf_01_v.png: gruener Preis-Knopf (Zuordnung Nummer zu Farbe beim Upload per Bild pruefen)

## Einbauplan
- StudsUi bekommt die Masse (PARTS) und Ecken je Bild, gemessen aus den messung.json-Dateien.
- ShopWindow/ShopModal: Rahmen und Titelband mit fenster_01 (SliceCenter), X-Knopf mit xknopf_01, Reiter mit tab_01 und tab_04, Karten mit karte_01, Preis-Knopf mit knopf_01; Rueckfall auf den heutigen Look, wenn ein Bild fehlt (wie Welle 1).
- Mindestmasse: Tippflaechen 44 px, Abstand 12 px, Schrift 14 px; 1920x477, 1080p, Handy.

## Upload-Stand (25.12.2026, nach "Ja, lade die sechs Bilder fuer den Shop hoch"): 6 von 6 hochgeladen
fenster_01, xknopf_01, tab_01, tab_04, karte_01, knopf_01 (gruen, am Bild geprueft). Kennungen in AsphaltPbrAssets.StudsUi und ASSETS.md; alle sechs laden in Studio (Status Success, Beweis B). Moderationsstatus fuer andere Spieler weiter unbekannt (M-1033). Noch in keinem Fenster benutzt.

## Shop umgebaut (25.12.2026, nach "Ja, bau den Shop mit den sechs Bildern um")
Umgesetzt (nur im Shop, alle anderen Fenster unveraendert):
- StudsUi: neue Masse (PARTS) fuer die sechs Bilder, Slice-Raender jetzt auch rechts und unten (r, b); neue Helfer strip, skinWindow, skinTab, skinPrice.
- UiTheme.createModalShell gibt zusaetzlich header, title, closeBtn zurueck (Handle-Typ erweitert).
- ShopWindow: Rahmen mit Titelband (fenster_01), X-Knopf (xknopf_01, 52 px), Reiter (tab_01 aktiv, tab_04 ruhend), Karten (karte_01), Preis-Knopf (knopf_01, gruen; bei zu wenig Geld grau getoent). Fehlt ein Bild, bleibt der alte Look (studsWindow/studsCard-Pruefung).
- Fenster waechst um den dickeren Rahmen (+42 x +11 px), Inhalt rueckt nach innen (Body ab 33/52).

Messung (Beweis B, Studio Test-Kopie, nicht gespeichert):
- PC 1809x632: Preis-Knopf 113x44, Reiter 322x54, X-Knopf 52x52, kleinste Schrift 14.
- iPhone 17 Pro Querformat (750x381, Fenster-Skalierung 0,88): Preis-Knopf 99,9x44,2, Reiter 284,5x47,7, X-Knopf 46x46, keine Schrift unter 14 px; Bildrate 87 (Simulator, 3 s).
- /smoketest: SMOKE_PASS 40, SMOKE_FAIL 0, Fehler 0.
- Fotos: docs/neubau-360/fotos/ui_welle2_shop_nachher_pc.jpg und ui_welle2_shop_nachher_handy.jpg.

Offen: Boosts- und Robux-Seite nicht angesehen (eigene Karten, noch alter Look); Preis-Knopf im Zustand "zu wenig Geld" ungesehen; Kontrast der grauen Stufen-Texte auf der dunklen Karte nicht gemessen; Robloxs Werkzeugleiste deckt am Handy weiter einen Teil der rechten Karte (M-1047, der X-Knopf ist jetzt frei).
