# Aufraeum-Plan (Stand 22.12.2026, Branch aufraeumen)

Sicherheitsnetz: Tag `backup-vor-aufraeumen-2026-12-22` (gepusht), Branch `aufraeumen`. Bisher wurde NICHTS verschoben oder geloescht. Dies ist die Analyse.

## Zahlen vorher
| Ordner | Groesse | Dateien |
|---|---|---|
| docs | 803 MB lokal (davon 596 MB `ui-neubau/04_ergebnisse`, ignoriert, nicht im Git) | 1875 (1453 im Git) |
| assets | 55 MB | 759 (474 UI-Bilder, 213 fbx) |
| src | 3,7 MB | 245 |
| tools | 0,7 MB | 55 |
| Git-Paket | 78 MB | |

## Befunde
1. **596 MB Rohdaten** in `docs/ui-neubau/04_ergebnisse/{eingang,roh,blaetter}` sind per `.gitignore` aus dem Git. Sie belegen Platz auf der Platte, aber nicht im Repo. Vorschlag: nach dem naechsten Upload auf externe Platte oder ZIP, dann erst loeschen (nur mit Deinem Wort „Endgueltig loeschen“).
2. **Bilder:** alle 474 Dateien in `assets/asphalt/ui` haben Asset-IDs und stehen in `UiKitDaten`. Im Spiel gemessen benutzt: 52 von 474 (Shop, Aufgaben, Geschenk, Optionen, Talente, Style, Buch, Karte). Kein Bild ist Muell, sie sind **noch nicht eingebaut** (siehe INVENTUR_BILDER.md, M-0487). Nichts aussortiert.
3. **Sonstige Assets:** 35 Dateien tauchen nicht per Dateiname im Code auf, sind aber benutzt: PBR-Texturen und `sfx_*.ogg` laufen ueber Asphalt-Schluessel, `assets/badges/*.png` wird von `tools/badges/zeichne_abzeichen.py` erzeugt. Kein Kandidat fuer Verschieben.
4. **Doppelte Wahrheit in docs/:** `docs/ui-neu/referenzen` (0,4 MB) und `docs/ui-referenzen` (26 MB) und `docs/referenzen` (99 MB) sind drei Referenz-Ordner. Vorschlag: zusammenlegen unter `docs/referenzen/`, Verweise reparieren (Kategorie D). Noch nicht geprueft, welche Dateien sich ueberschneiden (Hash-Vergleich offen).
5. **Alte Auftraege im Wurzelordner docs/** (AUFTRAG_BILDERBUCH, _WELTAUSBAU, _GROSSAUSBAU, _GNADENLOS2, GROSSAUSBAU_*): Kandidaten fuer `docs/archiv/` (Kategorie C). Verweise darauf stehen in Skill `endlos-ausbau`, Memory und Tools; Verschieben nur mit Reparatur aller Verweise. Noch nicht gemacht.
6. **o76/o77:** `docs/o76`, `docs/o77` gehoeren nach `docs/archiv/`, sobald die Stilbibel-Verweise (Skill endlos-ausbau nennt `docs/o77/stilbibel.md`) repariert sind.
7. **Obsidian-Vault:** nur `08_Generiert` wird vom Werkzeug erzeugt, Nutzerdateien nicht anfassen. Nichts zu tun.
8. **Packages (143 Dateien, 0,9 MB):** per `.gitignore` aus dem Git, Rokit/Wally erzeugt sie neu. Unbenutzte Pakete nicht geprueft (offen).

## Vorschlaege fuer Regeln (CLAUDE.md und settings.json werden NICHT geaendert)
- Skill `endlos-ausbau` nennt feste Ordner (`docs/o77/...`): bei jedem Verschieben mitpflegen, sonst tote Links.
- Gesetz 12 verlangt `tools/sync_all.ps1` bei Asset-Aenderung, andere Regeln verbieten es von Hand: widerspruechlich, bitte klaeren.
- Mangelliste hat keine Spalte fuer den Branch: bei zwei Branches (andere-liga, aufraeumen) droht Verwechslung. Vorschlag: aufraeumen nach Abschluss in andere-liga mergen.

## Offene Schritte (naechster Block)
1. Hash-Vergleich der drei Referenz-Ordner.
2. Verweis-Pruefung (Grep) fuer jede geplante Verschiebung, dann nach `docs/archiv/<Datum>/<Grund>/` verschieben.
3. Gate, Tests, Studio, smoke_run.

## Ergebnis Hash-Vergleich (22.12.2026)
Die drei Referenz-Ordner enthalten 1 + 105 + 218 Dateien, aber nur **eine** doppelte Datei (0,4 MB: `ui-neu/referenzen/eingang/01_nutzer_ui_uebersicht.webp` = `ui-referenzen/00_eigene-vorlagen/fensterraster.webp`). Zusammenlegen spart fast nichts und riskiert tote Verweise: **nicht gemacht**. Nichts verschoben, nichts geloescht.

## Stand 23.12.2026: Bestandsaufnahme und erster Schritt
Messung (tools/datei_inventar.py und Hash-Vergleich): 3.520 Dateien, 903 MB (ohne .git, 454 MB). Groesste Ordner: docs/ui-neubau 711 MB, docs/referenzen 96 MB, assets/asphalt 31 MB, docs/ui-referenzen 25 MB. Doppelte Dateien (SHA1, ab 20 KB): 619 Gruppen, 285 MB, davon 259 MB in docs/ui-neubau/04_ergebnisse.

Erledigt (verschoben, nicht geloescht): 202 Dateien aus docs/ui-neubau/04_ergebnisse/eingang (261 MB), jede byte-identisch in 04_ergebnisse/roh. Ziel: _archiv/2026-12-23/duplikat_eingang/, Liste in _archiv/2026-12-23/INHALT.md. `_archiv/` steht in .gitignore (sonst wuerden 261 MB im Git landen).

Bewusst NICHT bewegt:
- 04_ergebnisse/roh und musterspiel (201 aktive Referenzen, nicht im Git: einzige Kopie!), blaetter (tools/ui_icons_schneiden.py liest sie), eingang selbst (Ablageordner fuer neue Gemini-Bilder, 1 Datei ohne Kopie).
- assets/asphalt/ui gegen docs/ui-neubau/05_fertig (19 MB doppelt): gewollte Kopie fuer den Upload.
- assets/blender/bilderbuch gegen exports (4 MB): vom Sync-Werkzeug gelesen.

Offen: Verweis-Suche fuer unbenutzte Dateien (tools/datei_inventar.py --refs), veraltete Doku, tote tools-Skripte, Zielstruktur docs/ORDNERPLAN.md.
