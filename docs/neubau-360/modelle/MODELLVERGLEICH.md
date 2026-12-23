# Modellvergleich Claude Design (Messblatt, 24.12.2026)

Zweck: herausfinden, ob Opus 5.6 fuer alle Klassen noetig ist oder Sonnet reicht. **Stand: noch kein Lauf gemessen.** Alles unten ist vorbereitet, die Zellen fuellt Claude nach Deiner Abgabe mit `tools/referenzen/lauf_messen.py`.

## Was schon gemessen ist (Stufe C, Skript)
Drei gelieferte GLB (erste Fassung, voller Master v2, **eingestelltes Modell unbekannt**: Frage am Ende des Berichts):
| Datei | Dreiecke | Teile | Clips | Namen sprechend | extras | Glow-Teile | Box gegen Ziel | Urteil Skript |
|---|---|---|---|---|---|---|---|---|
| LavaSlug | 2472 von 2500 | 21 | 10 | nein (2 generisch: base_or_stem, top_shell_or_petals) | 21 von 21 | 7 | 0,0 Prozent | ROT (nur Namen) |
| SnowGolem | 2486 von 2500 | 35 | 10 | ja | 35 von 35 | 3 | 0,0 Prozent | GRUEN |
| CamoStalker | 2410 von 2500 | 37 | 10 | ja | 37 von 37 | 9 | 0,0 Prozent | GRUEN |
Gemessen am 24.12. mit `lauf_messen.py`. Korrektur an einer frueheren Aussage: Das Glow-Flag ist **nicht** ueberall false, sondern an Leuchtteilen gesetzt (7, 3, 9). Ob die Teile im Spiel Neon werden, ist ungemessen (M-0654).
Was die Skriptzeile **nicht** sagt: ob das Modell dem Referenzbild gleicht (Silhouette: `silhouette.py`, Auge: Beweisstufe D, Foto im Spiel: B).

## Versuchsplan (stufenweise, Abbruch sobald Limit knapp)
Messkoerper (gleiche Prompts, gleiche Bilder, je Lauf **neuer Chat**):
- einfach: `01_Wueste/SandSkitter` (TARGET 3.5 x 3.6 x 5.4)
- mittel: `11_Begleiter/Zahni` (2.4 x 2.4 x 2.6)
- gross: `09_Bosse/Boss_RustKraken` (12 x 14 x 12)

| Lauf | Paket | Modell | Prompt | Vorher fragen |
|---|---|---|---|---|
| 1 | SandSkitter | Opus 5.6 | PROMPT.md (voll) | |
| 2 | SandSkitter | Sonnet | PROMPT.md (voll) | nur wenn die Modellwahl in Claude Design existiert |
| 3 | SandSkitter | Haiku | PROMPT.md (voll) | Hypothese; Abbruch ohne weitere Pruefung, wenn kein GLB mit Teilen und Clips kommt |
| 4 | SandSkitter | das beste aus 1 bis 3 | PROMPT_schlank.md | misst, ob der schlanke Prompt Limit spart |
| 5 | Zahni | Opus 5.6 und Sonnet (zwei Laeufe) | je nach Ergebnis aus 4 | nur wenn Sonnet bei SandSkitter gruen war |
| 6 | Boss_RustKraken | Opus 5.6 (und Sonnet nur, wenn 5 Sonnet gruen) | | |

Vor und nach **jedem** Lauf: claude.ai/settings/usage oeffnen, die Prozentzahlen **Sitzung (5 Stunden)** und **Woche** notieren. Claude Code in dieser Zeit nicht benutzen (gleicher Topf, siehe `LIMIT_PLAN.md`), sonst ist die Messung unbrauchbar.

## Messtabelle (leer, wird gefuellt)
| Lauf | Modell | Nachrichten bis brauchbar | Sitzung vorher/nachher % | Woche vorher/nachher % | Dauer min | Dreiecke | Teile | Clips | Test 37 | Silhouette IoU | Blick | Unterkante | Glow | Namen | Vertexfarben | Urteil Kind (Ja/Nein) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | | | | | | | | | |
| 2 | | | | | | | | | | | | | | | | |
| 3 | | | | | | | | | | | | | | | | |
| 4 | | | | | | | | | | | | | | | | |
| 5a | | | | | | | | | | | | | | | | |
| 5b | | | | | | | | | | | | | | | | |
| 6 | | | | | | | | | | | | | | | | |

## Regel je Klasse
Bosse, Titanen, grosse Gegner, kleine Gegner, Begleiter, Varianten: **unbekannt, weitere Messung noetig**. Entscheidungsregel, die ich vorab festlege: Sonnet gilt fuer eine Klasse als ausreichend, wenn es im selben Paket ALLES GRUEN erreicht (Skript) und Du "Ja" auf die Kinder-Frage sagst und es weniger Prozentpunkte kostet als Opus. Sonst Opus.

## Anleitung fuer Dich (Modell umstellen und Limit lesen, 5 Schritte)
1. Oeffne in Claude Design ein **neues Design** (nicht in einem alten Chat weitermachen).
2. Schau unter das Nachrichtenfeld: Gibt es dort einen **Modellnamen** zum Anklicken? Wenn ja, waehle das Modell aus der Tabelle. Wenn nein, schreib mir "kein Modellwaehler" (dann ist die Modellfrage in Design nicht Deine Entscheidung; laut Hilfeseite steht dort nichts dazu).
3. Oeffne in einem zweiten Browser-Tab **claude.ai/settings/usage**. Du siehst zwei Balken (Sitzung 5 Stunden, Woche). Schreib beide Prozentzahlen auf.
4. Haenge die Bilder an, fuege den Prompt ein, schick ihn ab, warte bis "Download GLB" da ist, speichere die Datei unter `ausgabe\<Id>.glb`.
5. Lade die Usage-Seite neu, schreib die beiden Zahlen noch einmal auf und gib mir alle vier mit dem Wort "Lauf 1" (usw.).
**Erkennungszeichen:** zwei Fortschrittsbalken mit Prozentzahl.
