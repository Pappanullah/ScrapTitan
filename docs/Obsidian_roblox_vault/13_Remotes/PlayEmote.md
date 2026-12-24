---
type: remote
status: aktuell
beweisstufe: D
bereich: netzwerk
richtung: "beide Richtungen"
tags: [remote]
aliases: []
quelle: src/shared/network/Remotes.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# PlayEmote

TL;DR: RemoteEvent `PlayEmote`, Richtung beide Richtungen. Sender (Server): [[EmoteService]]. Sender (Client): [[EmoteController]]. Empfaenger (Server): [[EmoteService]]. Empfaenger (Client): [[EmoteController]]. 

## Richtung
beide Richtungen. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("PlayEmote")`.

## Sender und Empfaenger
- Server sendet: [[EmoteService]]
- Client sendet: [[EmoteController]]
- Server empfaengt: [[EmoteService]]
- Client empfaengt: [[EmoteController]]


## Payload
Kein gleichnamiger Typ in Remotes.luau gefunden: unbekannt, Fundstelle ist der Sender.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
- [[EmoteService]]: createLimiter ja, isAlive nein, isWithinDistance nein, logViolation ja

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
