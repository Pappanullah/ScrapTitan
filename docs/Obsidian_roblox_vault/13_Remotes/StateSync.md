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

# StateSync

TL;DR: RemoteEvent `StateSync`, Richtung Server -> Client. Sender (Server): [[PlayerDataService]]. Empfaenger (Client): [[AnimationController]], [[CombatVfxController]], [[ComboBannerHud]], [[DroneWindow]], [[FeedbackController]], [[FtueGuideController]], [[GadgetController]], [[MainHud]], [[MinimapHud]], [[NextGoalPill]], [[Overhaul72Hud]], [[StartHud]], [[TutorialController]]. 

## Richtung
Server -> Client. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("StateSync")`.

## Sender und Empfaenger
- Server sendet: [[PlayerDataService]]
- Client sendet: keiner ermittelt
- Server empfaengt: keiner ermittelt
- Client empfaengt: [[AnimationController]], [[CombatVfxController]], [[ComboBannerHud]], [[DroneWindow]], [[FeedbackController]], [[FtueGuideController]], [[GadgetController]], [[MainHud]], [[MinimapHud]], [[NextGoalPill]], [[Overhaul72Hud]], [[StartHud]], [[TutorialController]]


## Payload
Kein gleichnamiger Typ in Remotes.luau gefunden: unbekannt, Fundstelle ist der Sender.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
Kein Server-Empfaenger ermittelt (Client-Remote oder Server sendet nur).

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
