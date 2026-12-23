# Modellplan und Beratungs-Protokoll

Teil 0 geprueft am 23.12.2026 (claude-code-guide, Quellen: code.claude.com/docs/en/advisor.md, sub-agents.md, model-config.md, desktop.md).

## Was es gibt
- `/advisor opus` existiert (auch Desktop-App ab v2.1.260), ist aber als veraltet markiert: Abschaltung fuer Abos am 5. Januar 2027. Berater muss gleich stark oder staerker sein als das Hauptmodell (Sonnet baut, Opus berät: dokumentiertes Paar).
- Dauerhaft belastbar: Subagent mit `model: opus` (Frontmatter) oder Agent-Aufruf mit `model: "opus"`. Umgesetzt als `.claude/agents/berater.md`.
- Modellwahl der Sitzung: Desktop-App, Picker rechts unten unter dem Eingabefeld; Strg+Shift+I oeffnet das Modellmenue.

## Regeln
- Sonnet (ich) baut und prueft im Spiel. Opus (berater) nur Rat/Plan/Review, hoechstens 3 pro Paket, Auftrag hoechstens 15 Zeilen, Antwort hoechstens 40 Zeilen. bauer fuer klare Bauaufgaben, sucher zum Lesen, pruefer gegen Gesetze. Nie zwei Agenten in einer Datei.
- Spar-Modus (nur Sonnet und sucher), wenn das Limit knapp wird; vorher melden.

## Protokoll
| Datum | Paket | Modell | wofuer | Aufwand |
|---|---|---|---|---|
| 2026-12-23 | Teil 0 | claude-code-guide | Advisor-Modus pruefen | klein (6 Abrufe) |
| 2026-12-23 | Teil 1 | 7x bauer (sonnet) | je ca. 29 Bilder katalogisieren | mittel (Bilder) |
| 2026-12-23 | Gegner-Angriffe | berater (opus) | Plan der Drei-Angriffe-Vorlage gegenlesen; fand Zustandsfehler, Pool- und Fairness-Risiken | klein (3 Dateien gelesen, 48 s) |
