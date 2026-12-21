# UI-Neubau: Beweise (Stand 21.12.2026)

Stufen: A echtes Gerät vom Nutzer, B im laufenden Spiel gesehen, C Simulation oder Testskript, D nur Code. Fotos liegen in `docs/ui-neubau/06_im_spiel/`. Handy = Studio-Simulator iPhone 17 Pro quer: Aussehen zählt als B, Berührung nur C. Echtes Handy: noch nichts von Dir bestätigt, also nirgends A.

| Fenster / Anzeige | Zustand | PC-Foto | Handy-Foto | Stufe |
|---|---|---|---|---|
| Start-Leiste (SHOP, MORE, MAP, GEAR, BOOK) | normal | startleiste_pc_nach_textrand | startleiste_handy_quer_mit_bildern | B / B (Aussehen) |
| Shop | normal, MAX | fensterhaut_shop_pc | fensterhaut_shop_handy | B / B |
| Aufgaben | normal | fensterhaut_aufgaben_pc | fensterhaut_aufgaben_handy | B / B |
| Geschenk | Tag 7, TODAY | geschenk_pc_tag7_korrigiert | handy_geschenk | B / B |
| Karte | normal | fensterhaut_karte_pc | handy_karte | B / B |
| Werkstatt | normal, 15 px | werkstatt_pc_knopfbilder | handy_werkstatt_15px | B / B |
| Einstellungen | normal | einstellungen_pc_kompakt | handy_einstellungen | B / B |
| Talente | normal | talente_pc | handy_talente | B / B |
| Stil | Dock-Zeichnung | stil_pc_knopfbilder_ohne_ecken (alt) | handy_stil_dockzeichnung | B (PC alt) / B |
| Buch | normal | buch_pc | handy_buch | B / B |
| Ladebildschirm | von Hand aufgerufen | ladebildschirm_pc | ladebildschirm_handy | C (Aufruf von Hand) |
| Ansage-Banner | Goldregen | ansage_banner_pc_bild | fehlt | B / fehlt |
| Sieg-Tafel | Zustand von Hand gesetzt, mit XP-Zahl | siegtafel_pc | handy_siegtafel_mit_xp | C / C |
| Toast mit Bild | getestet, schlechter, zurückgenommen | fehlt | test_toast_bild_handy_ZURUECKGENOMMEN | B (negativ) |
| Rangliste (Spielerliste) | leaderstats "Titans" = 52 | n/a | n/a | C (Skript), Reiter ungesehen |

Nicht gesehen: Zustände Hover, Gedrückt, Gesperrt der Knöpfe im Spiel (im Simulator klicken Berührungen nicht); Gear-Slots, Gamepass-Karten, Boss-Leiste, Saison-Pass (Schalter aus).
Konsole: nur die drei bekannten Hinweise zur Kennung 203785492 (M-0453, Quelle nicht gefunden).

Nachtrag 21.12.2026
- Rauchtest (echter Lauf im Spiel ueber die Dev-Konsole, Aktion smoke_run): DEV, ENEMY, BOSS (12 Bosse), O32 bis P10 alle PASS, kein SMOKE_FAIL. Stufe B. Hinweis: Ein Aufruf per `require` aus einem Testskript baut eine leere Kopie des Dienstes und meldet faelschlich „Arenen fehlen“; dieser Weg taugt nicht.
- Werkstatt mit Slot-Rahmen und Symbolen: werkstatt_slots_pc, werkstatt_slots_handy (B, Aussehen).
- Aufgaben-Balken mit Bild: aufgaben_balken_bild_pc (B, PC, Reiter Heute).
- Sieg-Tafel ohne Doppelmeldung: siegtafel_ohne_doppelmeldung (B/C).
- Kampftest per Hand (Titan zerlegen, Verkauf): nicht in diesem Lauf wiederholt, Konsole zeigt nur FIRST_CUT, FIRST_UPGRADE und Verkaeufe.
