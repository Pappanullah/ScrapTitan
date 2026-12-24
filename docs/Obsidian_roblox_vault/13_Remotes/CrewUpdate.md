---
type: remote
status: aktuell
beweisstufe: D
bereich: netzwerk
richtung: "Server -> Client"
tags: [remote]
aliases: []
quelle: src/shared/network/Remotes.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CrewUpdate

TL;DR: RemoteEvent `CrewUpdate`, Richtung Server -> Client. Sender (Server): [[CrewService]]. Empfaenger (Client): [[MainHud]]. 

## Richtung
Server -> Client. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("CrewUpdate")`.

## Sender und Empfaenger
- Server sendet: [[CrewService]]
- Client sendet: keiner ermittelt
- Server empfaengt: keiner ermittelt
- Client empfaengt: [[MainHud]]


## Payload
Typ `CrewUpdatePayload` in `src/shared/network/Remotes.luau:258`.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
Kein Server-Empfaenger ermittelt (Client-Remote oder Server sendet nur).

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
