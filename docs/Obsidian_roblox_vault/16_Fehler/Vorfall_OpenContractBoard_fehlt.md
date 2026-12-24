---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: Vault Welle 2 (Beleg_Welle2_Stichproben), Studio-Messung 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_OpenContractBoard_fehlt

TL;DR: Der Code sendet `OpenContractBoard`, aber das Remote steht nicht in `REMOTE_NAMES`: der Vertrags-Terminal kann nichts oeffnen.

## Symptom
`WorldBuilderService.luau:4413` ruft `Remotes.get("OpenContractBoard"):FireClient(player)`. Im laufenden Studio hat der Remote-Ordner 94 Remotes, `OpenContractBoard` ist nicht dabei (Stufe B, Server-Ansicht, 24.12.2026).

## Ursache
`Remotes.get` wartet per `WaitForChild` auf ein Remote, das nie angelegt wird, weil es nicht in `REMOTE_NAMES` (`src/shared/network/Remotes.luau`) steht. Die Folge im Spiel (Prompt tut nichts, Handler wartet endlos) wurde nicht ausgeloest (Stufe D).

## Behebung
Nicht behoben. Vorschlag: den Namen in `REMOTE_NAMES` aufnehmen und im Spiel testen. Entscheidung offen.

## Lehre
Neue Remotes muessen in `REMOTE_NAMES` stehen. Ein Skript, das alle `Remotes.get`-Namen gegen die Liste prueft, fehlt als Test.

## Beleg
Stufe B. Quelle: Vault Welle 2 (Beleg_Welle2_Stichproben), Studio-Messung 24.12.2026. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Remotes_Uebersicht]], [[Remotes]], [[WorldBuilderService]], [[Beleg_Welle2_Stichproben]]
