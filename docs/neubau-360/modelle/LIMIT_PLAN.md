# Limit-Plan Claude Design (24.12.2026)

## Was belegt ist
- Claude Design hat **kein eigenes Wochenlimit mehr**; alles zaehlt zu denselben Limits wie der Rest von Claude (Hilfeseite "Get started with Claude Design", von mir gelesen am 24.12., Stufe D). Das heisst: **Claude Code (diese Sitzung mit mir) und Claude Design teilen sich einen Topf.**
- Es gibt ein 5-Stunden-Limit und ein Wochenlimit; Restanzeige unter **Settings > Usage** (claude.ai/settings/usage) laut Hilfeseite "Usage limit best practices".
- Verbrauchstreiber laut Seite: Nachrichtenlaenge, Dateigroesse, Gespraechslaenge, Tool-Nutzung, Modellwahl, Effort-Level, Artefakte, Mehrschritt-Aufgaben. Zahlen dazu stehen **nicht** auf der Seite.
- Ob Claude Design einen Modellwaehler hat: **unbekannt**. Sicht nachsehen: in Claude Design unter dem Nachrichtenfeld nach einem Modellnamen schauen.
- Dein Plan und die Groesse der Fenster: **unbekannt** (Du traegst sie ein, siehe unten).

## Was gemessen ist (Stufe C)
| Messwert | LavaSlug | SnowGolem | CamoStalker |
|---|---|---|---|
| Ergebnisseite HTML | 340 KB (v2-Seite) | nicht abgelegt | 512 KB |
| GLB | 414 KB | 476 KB | 601 KB |
| Prompt je Lauf (voll) | 22,9 KB Text | 22,5 KB | 22,5 KB |
Daraus: Der Prompt ist klein gegen die erzeugte Seite. Gross ist die **Ausgabe** (mehrere hundert KB Code je Modell). Grobe Schaetzung 85.000 bis 150.000 Zeichen-Tokens je Seite (Stufe E, aus Dateigroesse bei 3,5 bis 4 Zeichen je Token; keine Messung).

## Rechenmodell (Platzhalter bis zur Messung)
`p` = Prozentpunkte des Wochenlimits je Modell (aus MODELLVERGLEICH). Modelle je Woche = 100 / p.
| Fall | p | Modelle je Woche | 77 fehlende Modelle brauchen |
|---|---|---|---|
| guenstig | 3 | 33 | 3 Wochen |
| erwartet | 6 | 16 | 5 Wochen |
| schlecht | 12 | 8 | 10 Wochen |
Diese drei p-Werte sind **Rechenbeispiele, keine Messungen**. Sie werden durch die echten Werte aus Lauf 1 bis 6 ersetzt. Fuer das 5-Stunden-Fenster gilt dieselbe Rechnung mit der Sitzungszahl.

## Sparen (nach Wirkung sortiert, Wirkung ungemessen ausser Punkt 1)
1. **Nicht parallel Claude Code benutzen**, wenn ein Design-Lauf laeuft: gleicher Topf (belegt).
2. Je Modell ein **frischer Chat** mit PROMPT.md; nie einen langen Chat weiterfuehren (Verbrauchstreiber "Gespraechslaenge").
3. **Schlanker Prompt** (`PROMPT_schlank.md`): streicht Audio, Effekte, grosse Oberflaeche, Fuzz-Test; Hypothese, dass die Ausgabe deutlich kleiner wird. Messung Lauf 4.
4. Korrekturen nur als **eine** kurze Nachricht mit **einer** Aenderung ("Rename base_or_stem to shell_base, change nothing else").
5. Grossansichten 301/302: Hilfe oder nicht, ungemessen. Nur ein A/B an einem Paket (SpringJumper mit und ohne), nicht flaechig.
6. Varianten (Elite, Mutation, Farbe) **nicht** neu bauen, sondern im Spiel per Hex-Tabelle und Skalierung (Randidee 66).
7. Teure Modelle (Bosse) bei frischem Wochenstart, kleine Gegner als Auffueller am Ende der Woche.

## Reihenfolge der Wellen (hinter `FeatureFlags.ENEMY_MODELS`, alte BB_-Modelle bleiben bis zur Freigabe)
Begruendung aus `WorldConfig` (targetHoursToReach: Wueste 1 h, Moor 2,5 h, Eis 5 h, Lava 8 h, Wolken 12 h, Abgrund 18 h, Neon 26 h, Reaktor 40 h): Was ein Spieler zuerst sieht, kommt zuerst.
| Welle | Inhalt | Anzahl | davon fertig |
|---|---|---|---|
| 1 | Gegner Wueste und Moor (10 meistgesehene) | 10 | 0 |
| 2 | Bosse Hafen, Wueste, Moor (RustKraken, ClockworkSphinx, BogMother) | 3 | 0 |
| 3 | Begleiter (8) | 8 | 0 |
| 4 | Gegner Eis, Lava, Wolken | 12 | 2 (SnowGolem, LavaSlug) |
| 5 | Bosse Eis, Lava, Wolken (FrostForeman, MagmaSmith, StormAdmiral) | 3 | 0 |
| 6 | Gegner Abgrund, Neon, Reaktor | 18 | 1 (CamoStalker) |
| 7 | restliche Bosse (LeviathanBell, GridWarden, CoreSovereign, SkyWhale, GoldColossus, SlagHeart) | 6 | 0 |
| 8 | Titanen (erst nach Entscheidung M-0698) | 20 | 0 |
Hafen-Gegner (RustMouse, ScrapCrab, GullDrone, BoltHopper) fehlen als Paket und stehen vor Welle 1 an (M-0699).

## Notfallplan bei knappem Limit (ohne Geld)
1. Pause bis zum Reset; Reset-Zeit steht auf Settings > Usage.
2. Waehrenddessen ohne Design-Topf: Importe und Messungen in Studio, Foto im Spiel, `lauf_messen.py`, Gemini-Stapel (anderer Dienst, anderer Topf), Prompts und Anleitungen vorbereiten.
3. Kleine Modellklasse statt Boss, wenn nur noch wenig Prozent uebrig sind.
4. Nichts bezahlen; Usage-Credits nur, wenn Du es selbst einschaltest (nicht mein Entscheid).
