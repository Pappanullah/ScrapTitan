# Anleitung Claude Design fuer 3D-Modelle (Stand 24.12.2026)

## Ablauf je Modell (10 bis 15 Minuten, 5 Schritte)
1. Neues Design in Claude Design oeffnen (nie einen alten Chat benutzen).
2. Alle Bilder aus dem Paketordner anhaengen, in der Reihenfolge der `ANLEITUNG.md` des Pakets (zuerst Grossansichten, wenn vorhanden).
3. `PROMPT.md` (oder nach dem Messversuch `PROMPT_schlank.md`) ganz kopieren, einfuegen, abschicken.
4. Warten bis "Download GLB" und der Spec-check-Bereich da sind. Rote Zeile? Schick mir die Zeile, nicht neu starten.
5. GLB nach `claude_design\ausgabe\<Id>.glb`, Manifest als `<Id>_manifest.json` daneben. Sag "<Id> ist da". Ich messe mit `lauf_messen.py`, Test 37, Silhouette und importiere in Studio.

## Kosten
Claude Design hat kein eigenes Kontingent mehr, es zaehlt zu den gemeinsamen Limits (Hilfeseite, gelesen 24.12.). Zusaetzliche Kosten durch Design selbst: **unbekannt**; nachsehen unter claude.ai/settings/usage. Ich schalte nichts frei und bezahle nichts.

## Grenzen (belegt oder gemessen)
- Export in der Hilfeseite: HTML, PDF, PNG, ZIP, kein GLB. Das GLB kommt aus **unserer** Seite (Knopf "Download GLB" im Master-Prompt). Fehlt der Knopf, sag es mir.
- Keine Versionshistorie in Design (Hilfeseite): jede gute Seite sofort als HTML und GLB speichern.
- Ein Modell: 340 bis 512 KB Seite, 414 bis 601 KB GLB (gemessen). Lange Laeufe sind normal.

## Stolperfallen (gemessen in Studio, Stufe B)
Importer 1 Einheit = 1 Stud. Blick im Import +Z, im Spiel -Z, 180 Grad drehen. Flache Materialfarben gehen beim Import verloren, Vertexfarben kommen an; MeshPart-Color auf Weiss. Hex-Suffix `__RRGGBB` im Teilnamen. `ArtDirectionService` loescht Texturen. Vor Fotos im Spiel 20 Sekunden warten. Clips kommen als KeyframeSequences mit Loop = true (Loop-Flags je Clip siehe Paket 5).

## Fehlerbilder aus echten Laeufen und Gegenmassnahme
| Fehlerbild | Fund | Gegenmassnahme |
|---|---|---|
| generische Teilnamen (base_or_stem, top_shell_or_petals) | LavaSlug, 2 von 21 Teilen | Teiletabelle zuerst (V3 L4); Fix-Nachricht "Rename X to Y, nothing else" |
| Box 5,7 Prozent zu breit | erster Lauf (PROMPT_ZUSATZ) | 2-Prozent-Regel und Selbsttest (V3 L2, L5) |
| keine Clips, keine extras | erster Lauf | Selbsttest verlangt 10 Clips und extras (L3, L5) |
| Widerspruch 5 Prozent gegen 2 Prozent, attack1 gegen attack im Master v2 | Master v2 Zeilen 15, 47, 72, 118 | V3 L2 und L3 setzen die Gewinner fest |
| Text im Referenzbild wird nachgebaut | Gemini-Fehler Nr. 1 (258 von 270 alten Bildern) | kein-Text-Regel im Gemini-Auftrag; nur Bilder aus `nachbesserung2` verwenden, sobald da |
| Glow in Studio nicht Neon | M-0654 offen | Leuchtfarben nur aus `MESH_GLOW`-Liste (Regel F) |

## Verbesserungen am Master (Vorher/Nachher, Kandidat v3, noch ungemessen)
| Punkt | Vorher (v2) | Nachher (`PROMPT_schlank.md`) | Begruendung |
|---|---|---|---|
| Umfang | Audio, Effekte, Oberflaeche, Fuzz-Test, Zufallsregler, Roster | nur Modell, Rig, 10 Clips, Export, Selbsttest, schlichte Ansicht | Ausgabe kleiner, Limit sparen (Hypothese) |
| Toleranz | 5 und 2 Prozent | 2 Prozent | Widerspruch aufgeloest |
| Clipnamen | attack1 | attack, attack2 | Spiel und Test 37 nutzen attack |
| Schleifen | alle | nur idle, walk | Studio macht sonst alles zur Schleife |
| Teile | "4 bis 8 selbst benennen" | Teiletabelle mit Hex und Glow vor dem Code | generische Namen vermeiden |
| Selbsttest | breit, ohne Abbruch | muss vor der Antwort alle FAIL beheben | spart Hin und Her |
| Silhouette | 64 und 32 px | 96 px Hoehe | ein Handy zeigt Gegner etwa so hoch |
Pruefung: Lauf 4 im `MODELLVERGLEICH.md`. Bis dahin bleibt `PROMPT.md` das Mass der Dinge (eingefroren).

## Ablage und Annahme (ab 24.12.2026, alles unter `claude_design\`)
| Ordner | Inhalt |
|---|---|
| `eingang\` | Briefkasten: hier hinein GLB, HTML, Manifest (auch unbenannt); wird bei der Annahme geleert (Dateien wandern nach `_archiv\<Datum>\eingang_angenommen\`) |
| `ausgabe\` | angenommene Hauptfassung `<Id>.glb`, `<Id>_manifest.json`, `<Id>_spielnamen.glb` (so liest Test 37 sie) |
| `seiten\` | HTML je Lieferung `<Id>_v<N>.html`, nie ueberschrieben |
| `fassungen\<Id>\v<N>\` | alle Versionen mit `lauf.json` |
| `renders\<Id>\` | Ansichten, Silhouetten, `vergleich.jpg` |
| `bericht\<Id>.md` | Pruefbericht mit Fix-Nachrichten |
| `INDEX.md` | Tabelle aller 80 Modelle |
Befehle (Claude fuehrt sie aus): `annehmen.py` (Eingang annehmen), `annehmen.py --suche <Ordner>` (nur lesend, z. B. Downloads), `--kopiere <Ordner>` (Kopie in den Eingang, Quelle bleibt), `--neu` (Ampel ueber alle), `--zurueck <Id>` (Vorversion), `wache.py` (beobachtet den Eingang).
**Dein Teil:** die Dateien in `eingang\` werfen (oder "liegt in Downloads, hol sie") und mir sagen "<Id> ist da". Den Rest macht Claude. Zwingend Du: das Absenden in Claude Design, und jede Freigabe zum Hochladen.
