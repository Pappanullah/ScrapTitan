---
type: remote
status: aktuell
beweisstufe: D
bereich: netzwerk
richtung: "Client -> Server"
tags: [remote]
aliases: []
quelle: src/shared/network/Remotes.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ClaimDailyReward

TL;DR: RemoteEvent `ClaimDailyReward`, Richtung Client -> Server. Sender (Client): [[DailyWindow]]. Empfaenger (Server): [[DailyRewardService]]. 

## Richtung
Client -> Server. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("ClaimDailyReward")`.

## Sender und Empfaenger
- Server sendet: keiner ermittelt
- Client sendet: [[DailyWindow]]
- Server empfaengt: [[DailyRewardService]]
- Client empfaengt: keiner ermittelt


## Payload
Kein gleichnamiger Typ in Remotes.luau gefunden: unbekannt, Fundstelle ist der Sender.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
- [[DailyRewardService]]: createLimiter ja, isAlive nein, isWithinDistance nein, logViolation nein

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
