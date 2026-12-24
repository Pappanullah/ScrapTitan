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

# TitanCollapseFinisher

TL;DR: RemoteEvent `TitanCollapseFinisher`, Richtung Server -> Client. Sender (Server): [[SalvageService]], [[TitanSpawnerService]]. Empfaenger (Client): [[AudioEngineController]], [[CombatVfxController]], [[MainHud]], [[TitanRigAnimator]]. 

## Richtung
Server -> Client. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("TitanCollapseFinisher")`.

## Sender und Empfaenger
- Server sendet: [[SalvageService]], [[TitanSpawnerService]]
- Client sendet: keiner ermittelt
- Server empfaengt: keiner ermittelt
- Client empfaengt: [[AudioEngineController]], [[CombatVfxController]], [[MainHud]], [[TitanRigAnimator]]


## Payload
Typ `TitanCollapseFinisherPayload` in `src/shared/network/Remotes.luau:291`.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
Kein Server-Empfaenger ermittelt (Client-Remote oder Server sendet nur).

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
