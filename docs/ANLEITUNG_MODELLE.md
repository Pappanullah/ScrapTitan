# Anleitung: Chef-Modell und Helfer-Modelle (Limit sparen)

Stand 19.12.2026. Die drei Helfer liegen in `.claude/agents/`:
- **sucher** (Haiku): nur lesen und suchen, billig.
- **bauer** (Sonnet): setzt klare Bau-Auftraege um.
- **pruefer** (Sonnet): sucht Fehler, aendert nichts.

## Einschalten (5 Schritte)
1. Unten ins Eingabefeld tippen: `/model` und Enter. Du siehst eine Liste. Notiere, ob Opus dabei ist.
2. Ist Opus dabei: `opusplan` waehlen (Opus plant, Sonnet baut). Ist Opus NICHT dabei: Sonnet waehlen.
3. Ein neues Gespraech beginnen (Helfer werden beim Start geladen).
4. Tippe `/agents`. Du siehst `sucher`, `bauer`, `pruefer`.
5. Teste: "Nutze den sucher und finde, wo SCHEMA_VERSION steht." Antwort muss `DataService.luau` nennen.

## Wichtig
- NICHT die Einstellung `CLAUDE_CODE_SUBAGENT_MODEL` setzen: Sie kann die Modelle in diesen Dateien ueberstimmen (Drittquelle, ungeprueft).
- `opusplan` kann laut einer Fehlermeldung das Modell in Agenten-Dateien ignorieren (unbestaetigt). Pruefen: Nach einem Sucher-Auftrag `/usage` oder die Modellanzeige ansehen.
- Zurueck: Die Dateien in `.claude/agents/` loeschen oder umbenennen. Nichts anderes ist geaendert.

## Woran Du merkst, dass es wirkt
Gleiche Arbeit, eine Woche lang: `/usage` am Anfang und am Ende ansehen. Sinken die Prozent, wirkt es.
