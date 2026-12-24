---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/niedrig]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/workspace/streaming/slim.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_SLIM

TL;DR: Beta: SLIM zeigt fuer herausgestreamte Modelle und R15-Avatare ein guenstiges Stellvertreter-Modell mit mehreren Detailstufen. Braucht StreamingEnabled.

## Was es ist
Beta: SLIM zeigt fuer herausgestreamte Modelle und R15-Avatare ein guenstiges Stellvertreter-Modell mit mehreren Detailstufen. Braucht StreamingEnabled. Dies ist eine Beta-Funktion: sie ist moeglicherweise in diesem Place nicht aktiv.

## APIs
Model.LevelOfDetail, Enum.ModelLevelOfDetail.SLIM, Workspace.EnableSLIMAvatars

## Ersetzt (aelterer Weg)
`Enum.ModelLevelOfDetail.StreamingMesh`, verschwindende ferne Modelle, hoeherer StreamingTargetRadius, Handarbeit-LOD.

## Leitlinie von Roblox (zusammengefasst)
Auf statischen Modellen `LevelOfDetail = SLIM` setzen (in Models, nicht Folders); keine Modelle mit Humanoid, Animation oder Laufzeit-Aenderungen; veroeffentlichter Place mit Team Create noetig.

Doku: https://create.roblox.com/docs/workspace/streaming/slim.md

## Stand in SCRAP TITAN
- `LevelOfDetail` kommt im Code nicht vor (0 Treffer). `Workspace.StreamingEnabled = true` (Stufe B, Edit). Die Welt ist gross (zehn Zonen), SLIM waere ein Kandidat fuer ferne Inseln.

## Bewertung fuer das Projekt
Niedrig bis mittel (Leistung am Handy), Beta, nur durch den Nutzer aktivierbar.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[WorldBuilderService]], [[Zonen_Uebersicht]]
