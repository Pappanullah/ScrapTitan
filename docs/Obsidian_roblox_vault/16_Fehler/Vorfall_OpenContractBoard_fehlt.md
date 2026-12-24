---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [fehler/vorfall]
aliases: []
quelle: Vault Welle 2 (Beleg_Welle2_Stichproben), Studio-Messung 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_OpenContractBoard_fehlt

TL;DR: Der Code sendet `OpenContractBoard`, aber das Remote stand nicht in `REMOTE_NAMES`. Behoben am 24.12.2026 (Eintrag nachgetragen, im Studio gemessen). Die Anzeige selbst bleibt offen: kein Client-Empfaenger, Terminal liegt geparkt.

## Symptom
`WorldBuilderService.luau:4413` ruft `Remotes.get("OpenContractBoard"):FireClient(player)`. Im laufenden Studio hat der Remote-Ordner 94 Remotes, `OpenContractBoard` ist nicht dabei (Stufe B, Server-Ansicht, 24.12.2026).

## Ursache
`Remotes.get` wartet per `WaitForChild` auf ein Remote, das nie angelegt wird, weil es nicht in `REMOTE_NAMES` (`src/shared/network/Remotes.luau`) steht. Die Folge im Spiel (Prompt tut nichts, Handler wartet endlos) wurde nicht ausgeloest (Stufe D).

## Behebung
Behoben am 24.12.2026 mit Ja des Nutzers: `"OpenContractBoard"` als letzter Eintrag in `REMOTE_NAMES` (`src/shared/network/Remotes.luau`), eine Zeile. Gate gruen (38 von 38, Remote-Namen 94 auf 95 in `docs/ZAHLEN.md`).

Messung im Studio nach der Aenderung (Stufe B, Server-Ansicht, Play-Test): der Ordner hat 95 Remotes, `OpenContractBoard` ist ein RemoteEvent, `FireClient` an den Testspieler warf keinen Fehler. Nicht gemessen: das Antippen des Prompts am Terminal. Grund: mit `FeatureFlags.NEW_ISLAND` an liegt `BlackMarketHub` samt `HubContractTerminal` und seinem Prompt im geparkten `ServerStorage.LegacyWorld`, nicht im Workspace (Stufe B: 0 Treffer fuer den Prompt im Workspace, Treffer in ServerStorage). Ausserdem hat `src/client` keinen Empfaenger fuer `OpenContractBoard` (Suche ohne Treffer, Stufe D). Die Reparatur beseitigt also die Endlos-Wartezeit des Handlers, schaltet aber keine sichtbare Anzeige frei.

## Lehre
Neue Remotes muessen in `REMOTE_NAMES` stehen. Ein Skript, das alle `Remotes.get`-Namen gegen die Liste prueft, fehlt als Test.

## Beleg
Stufe B. Quelle: Vault Welle 2 (Beleg_Welle2_Stichproben), Studio-Messung 24.12.2026. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Remotes_Uebersicht]], [[Remotes]], [[WorldBuilderService]], [[Beleg_Welle2_Stichproben]]
