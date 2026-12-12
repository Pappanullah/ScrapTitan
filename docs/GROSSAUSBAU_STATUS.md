# Großausbau: Stand

Auftrag: `docs/AUFTRAG_GROSSAUSBAU.md`. Zweig: `overhaul-77`. Stapel: `docs/GROSSAUSBAU_BACKLOG.md`.

## Fertig
- Paket 0 Bestandsaufnahme:
  - 64 Welt-Standpunkte `docs/o77/p0/welt*`, alle 13 Fenster in 6 Auflösungen `docs/o77/p0/fenster/`
  - 15-Minuten-Testspiel (Testspieler-Skript) `docs/o77/p0/spielprotokoll.md`
  - Weltprüfung: 2267 sichtbare Teile, 751 schweben (40 Objekte), 56 versunken, 36 Durchdringungen, 67 Flacker-Stellen, 0 Löcher
  - Messwerte Studio PC: 8192 Teile (5663 in der alten Arena), 2560 Meshes, 2987 MB, Client geladen 0,8 s. Bildrate 15 und damit nicht belastbar (Fenster vermutlich im Hintergrund)
  - 331 Aufgaben im Stapel

## In Arbeit
- Paket 1 (nichts schwebt, nichts ist kaputt)

## Als Nächstes
1. Unsichtbare alte Welt parken (nach ServerStorage), Kampftest-Suche anpassen. Prüfbericht liegt vor, zweite Bestätigung offen
2. Fehler `Remotes.getEvent` (Drohnenstrahl tot)
3. Schwebendes und Durchdringungen, bis `tools/studio/welt_pruefung.luau` 0 meldet
4. Danach erste Scheibe: ein Gebiet, ein Titan, neue Oberfläche, neues Schneiden

## Offene Fragen an den Nutzer
- keine

## Noch nicht gemessen
- Bildrate und Ladezeit auf einem echten Handy
