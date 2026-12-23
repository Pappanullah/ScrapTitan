# Gemini-Auftraege: so arbeitest Du sie ab

43 Auftraege, je ein Bild; 15 sind erledigt (01 bis 15). Reihenfolge der offenen: siehe `LUECKENMATRIX.md` (erst Prio, dann Nummer). Nachbesserungen (Fix-Texte) liegen in `nachbesserung/`. Nichts davon fuehre ich selbst aus (kein Konto, kein Zugriff).

## So geht es (5 Schritte)
1. Oeffne Gemini im Browser und starte einen neuen Chat.
2. Oeffne die Datei `01_...md` in diesem Ordner, kopiere den Text im grauen Kasten.
3. Fuege ihn in Gemini ein, sende ab, warte auf das Bild.
4. Speichere das Bild unter dem Namen aus der Ueberschrift der Datei in `docs\ui-neubau\04_ergebnisse\roh\musterspiel`.
5. Mach mit Datei 02, 03, ... weiter. Erkennbar, dass es klappt: der Dateiname steht im Ordner. Sag mir danach nur: `Neue Bilder`, dann katalogisiere ich sie.

## Wie viele pro Sitzung?
Ich kenne Dein Gemini-Limit nicht genau und rate nicht. Aus Deinen Angaben: Das 5-Stunden-Fenster lief um 14:18 ab, das Wochenlimit war bei etwa 25 Prozent und setzt sich am 26.12.2026 zurueck. Die 15 ersten Auftraege hast Du schon gemacht. Sag mir, um wie viele Prozent die Limit-Anzeige dabei gesprungen ist; dann rechne ich Dir aus, wie viele Bilder je Sitzung gehen, und sortiere die offenen neu.

## Regeln
- Kein Text im Bild verlangen: genau dort passieren die meisten Gemini-Fehler.
- Ein Bild je Auftrag, nicht mehrere in einem.
- Sound kann Gemini nicht liefern: Sound-Vorlagen fehlen bewusst in dieser Liste.

## GEMINI-SCHUTZREGELN (ergaenzt 23.12.2026, aus der Auswertung der 313 Bilder)

Quelle: `docs/neubau-360/00_BILDKATALOG_AUSWERTUNG.md`. Diese Regeln gelten fuer jeden neuen und jeden verbesserten Auftrag.

1. **Kein Text:** Letzte Zeile jedes Auftrags: `No text, no letters, no numbers, no labels, no watermarks anywhere; leave plates and banners empty.` Grund: 258 von 270 aelteren Bildern tragen Text, weil die alten Prompts Text verlangten; die 43 Auftraege ohne Textwunsch brachten 0 Bilder mit Text.
2. **Feste Teileliste:** Bei Figuren und Gegnern zuerst `exactly N legs, N arms, N eyes, ...`, dann die Ansichten. Grund: 30 Bilder zeigen pro Ansicht verschiedene Koerper.
3. **Ansichtenliste:** Jede Ansicht in einem eigenen Satz (front, side, back), dazu `all views show the exact same body, only rotated`.
4. **Stufen:** `same body and proportions in every stage, only the equipment changes` und Referenzbild anhaengen.
5. **Randabstand und Raster:** `leave a 5 percent empty margin on all sides`; Spalten mal Reihen nennen; keine Plaketten oder Symbole in Ecken ueber Kacheln. Grund: 27 Bilder haben abgeschnittene oder verdeckte Felder.
6. **Seitenverhaeltnis und Aufloesung** als erste Zeile; **Hintergrund** als Hex (`flat light grey #C9CED3 background`) bei Modellboegen.
7. **Originalitaet:** `original design, not resembling any existing character, mascot or logo`; keine Figuren- oder Spielnamen im Prompt.
8. **Namen** nur aus `BossConfig` und `EnemyConfig`; keine eigenen Bildnamen erfinden lassen.
9. **Ein Fix wird einmal versucht** (bleibt wie bisher), danach Ideenquelle statt Vorlage.

