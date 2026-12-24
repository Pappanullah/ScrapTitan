---
type: remote
status: aktuell
beweisstufe: D
bereich: netzwerk
richtung: "unbekannt (nur indirekt benutzt)"
tags: [remote]
aliases: []
quelle: src/shared/network/Remotes.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# HazardDeathFx

TL;DR: RemoteEvent `HazardDeathFx`, Richtung unbekannt (nur indirekt benutzt). Weitere Nutzung ohne ermittelte Richtung: [[AdminTestService]], [[WorldHazardBoundaryService]].

## Richtung
unbekannt (nur indirekt benutzt). Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("HazardDeathFx")`.

## Sender und Empfaenger
- Server sendet: keiner ermittelt
- Client sendet: keiner ermittelt
- Server empfaengt: keiner ermittelt
- Client empfaengt: keiner ermittelt
- Richtung nicht ermittelt (Variable oder indirekter Zugriff): [[AdminTestService]], [[WorldHazardBoundaryService]]

## Payload
Typ `HazardDeathFxPayload` in `src/shared/network/Remotes.luau:321`.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
Kein Server-Empfaenger ermittelt (Client-Remote oder Server sendet nur).

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
