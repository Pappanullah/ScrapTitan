# Großausbau: Stand

Auftrag: `docs/AUFTRAG_GROSSAUSBAU.md`. Zweig: `overhaul-77`. Stapel: `docs/GROSSAUSBAU_BACKLOG.md`.

## Fertig
- Paket 0 Bestandsaufnahme: Bilder `docs/o77/p0/`, Testspiel `docs/o77/p0/spielprotokoll.md`, 331 Aufgaben
- Paket 1, sichtbar besser:
  1. Alte unsichtbare Welt liegt geparkt in ServerStorage.LegacyWorld (Client-Teile 8192 -> rund 2550)
  2. Dock-Kräne, Pulte, Warnleuchten und Schmelzer stehen auf den Docks
  3. Helfer-Drohne: sichtbarer Strahl; sechs tote `Remotes.getEvent`-Aufrufe repariert
  4. Drohnenstation und Ballons sind am Boden festgemacht
  5. Geister-Hologramme und schwebende Bestenlisten-Figuren weg
  6. Hügel ragen nicht mehr in die Docks
  7. Flackern an Werkzeugkiste, Dockecken, Rasenflecken, Zahnradspeichen, Drohnengarage behoben
  8. Schild VERKAUF vom Start aus lesbar
  9. Titan: Brustluke hängt an Scharnieren statt zu schweben
  10. Titan-Kanone landet am Boden statt in der Luft
  11. Schild-Hinweis nennt keine nicht vorhandenen Railguns mehr
  - Kampftest 36/36, Gate 25/25

## Offen aus Paket 1
- Weltprüfung: 2 Objekte "schwebend" (fliegende Drohne ohne Rotor; Deko-Inseln im Hintergrund, kommen mit Paket 2)
- Rund 21 Flacker-Stellen, meist innerhalb der Titan-Modelle (mit den neuen Titanen, Paket 3) und im Hangar-Terminal
- Durchdringungen an Geländerstößen, Trichter und Titan-Gelenken prüfen (bauartbedingt, noch nicht bewertet)
- Deshalb noch NICHT nach main übernommen

## In Arbeit
- Erste Scheibe: ein Gebiet (Schrotthafen), ein Titan, neue Oberfläche, neues Schneiden in Endqualität

## Als Nächstes
1. Lageplan große Welt (Heimatinsel + 6 Gebiete)
2. Stil-Bibel (Farben, Fasen, Materialien), damit alle Bauleute gleich bauen
3. Erste Scheibe bauen, Bilder zeigen, weitermachen

## Offene Fragen an den Nutzer
- keine

## Noch nicht gemessen
- Bildrate und Ladezeit auf einem echten Handy

## Hilfsmittel
- `tools/studio/welt_pruefung.luau` läuft im Spiel als temporäres ModuleScript `ReplicatedStorage.TmpWeltPruefung` (vor Paketende aus dem Place entfernen)

## Angefangen, noch nicht gesichert (Stand 13.12.)
- Neues Zerlegen (CUT_V2): gebaut, im Spiel nur die Anzeigen gesehen (3D blieb dunkel)
- Neue Rostkrake: 19 Modelle hochgeladen und in AssetRegistry eingetragen; Einbau beim Limit abgebrochen, Stand unter src/ prüfen (Anleitung docs/o77/rostkrake.md)
- Schrotthafen: src/server/world/areas/ beim Limit abgebrochen, unvollständig, noch nicht eingebunden
