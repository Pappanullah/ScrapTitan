---
type: remote
status: aktuell
beweisstufe: B
bereich: netzwerk
richtung: "Server -> Client"
tags: [remote]
aliases: []
quelle: src/shared/network/Remotes.luau, src/server/services/WorldBuilderService.luau:4413, Studio-Messung 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# OpenContractBoard

TL;DR: RemoteEvent `OpenContractBoard`, Richtung Server -> Client. Sender: [[WorldBuilderService]] (Prompt am Auftrags-Terminal). Empfaenger im Client: keiner ermittelt. Seit 24.12.2026 in `REMOTE_NAMES`.

## Richtung
Server -> Client. Zugriff ueber `Remotes.get("OpenContractBoard")`. Der Server feuert es an den Spieler, der den Prompt "Auftraege oeffnen" am `HubContractTerminal` ausloest, nach `SecurityAudit.isAlive`, Rate-Limit und `isWithinDistance(..., 16, "ContractTerminal")`.

## Sender und Empfaenger
- Server sendet: [[WorldBuilderService]] (Zeile 4413).
- Client empfaengt: keiner ermittelt (Suche in `src/client` ohne Treffer, Stufe D).

## Stand
- Im Studio gemessen (Stufe B): Remote existiert, `FireClient` ohne Fehler.
- Der Prompt selbst wurde nicht ausgeloest: mit `NEW_ISLAND` an liegt das Terminal im geparkten `ServerStorage.LegacyWorld`.
- Vorgeschichte und Messung: [[Vorfall_OpenContractBoard_fehlt]].

## Payload
Keine Daten, nur das Signal.

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Rezept_Remote_Absichern]], [[SecurityAudit]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[00_LIES_MICH_ZUERST]]
