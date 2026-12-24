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

# ClaimPassTier

TL;DR: RemoteEvent `ClaimPassTier`, Richtung Client -> Server. Sender (Client): [[SeasonPassModal]]. Empfaenger (Server): [[SeasonPassService]]. 

## Richtung
Client -> Server. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("ClaimPassTier")`.

## Sender und Empfaenger
- Server sendet: keiner ermittelt
- Client sendet: [[SeasonPassModal]]
- Server empfaengt: [[SeasonPassService]]
- Client empfaengt: keiner ermittelt


## Payload
Kein gleichnamiger Typ in Remotes.luau gefunden: unbekannt, Fundstelle ist der Sender.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
- [[SeasonPassService]]: createLimiter ja, isAlive nein, isWithinDistance nein, logViolation ja

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
