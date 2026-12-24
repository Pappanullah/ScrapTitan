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

# WorldEventPulse

TL;DR: RemoteEvent `WorldEventPulse`, Richtung Server -> Client. Sender (Server): [[DockService]], [[TitanSpawnerService]], [[WorldEventService]]. Empfaenger (Client): [[AudioEngineController]], [[CombatVfxController]], [[FeedbackController]]. 

## Richtung
Server -> Client. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("WorldEventPulse")`.

## Sender und Empfaenger
- Server sendet: [[DockService]], [[TitanSpawnerService]], [[WorldEventService]]
- Client sendet: keiner ermittelt
- Server empfaengt: keiner ermittelt
- Client empfaengt: [[AudioEngineController]], [[CombatVfxController]], [[FeedbackController]]


## Payload
Typ `WorldEventPulsePayload` in `src/shared/network/Remotes.luau:219`.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
Kein Server-Empfaenger ermittelt (Client-Remote oder Server sendet nur).

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
