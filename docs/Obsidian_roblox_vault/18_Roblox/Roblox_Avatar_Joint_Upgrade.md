---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/hoch]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Avatar_Joint_Upgrade

TL;DR: Ab 18. Februar 2027 bekommen alle R15-Avatare AnimationConstraint-Gelenke statt Motor6D, ohne Abschalten.

## Was es ist
Ab 18. Februar 2027 bekommen alle R15-Avatare AnimationConstraint-Gelenke statt Motor6D, ohne Abschalten.

## APIs
AnimationConstraint, AnimationConstraint.Transform, RunService.PreSimulation, Animator.EvaluationThrottled, BallSocketConstraint, IKControl, StarterPlayer.AvatarJointUpgrade, StarterPlayer.CharacterBreakJointsOnDeath

## Ersetzt (aelterer Weg)
Motor6D C0/C1 beschreiben, `IsA("Motor6D")`-Pruefungen, Ragdolls mit Motor6D-Austausch, RigAttachments verschieben.

## Leitlinie von Roblox (zusammengefasst)
Gelenke nach Klasse suchen; C0/C1/Part0/Part1 sind schreibgeschuetzte Aliase, Schreiben gibt Fehler. Posen ueber `joint.Transform = offset * joint.Transform` in einem Client-Handler an `PreSimulation`; fuer Blickrichtung `IKControl`; Ausrichtung als Attribut replizieren. R6 und gespeicherte Motor6D-Rigs bleiben unveraendert.

Doku: https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md

## Stand in SCRAP TITAN
- `AnimationController.luau` (Rutsch-Pose) und `EmoteController.luau` suchen Gelenke mit `IsA("Motor6D")` und schreiben `C0` (`rightShoulder.C0 = ...`, `waist.C0 = ...`). Beide geben `nil` zurueck, wenn das Gelenk keine Motor6D ist; sie stuerzen also nicht ab, aber die Posen wuerden still ausfallen (Stufe D, Code gelesen).
- `CutFeelController.luau:176` zielt den Arm bereits ueber `IKControl` ("keine Gelenke anfassen").
- `ExoCutterVisualService.luau`, `EnemyAnimRig.luau`: erzeugen eigene `Motor6D` an Objekten und Gegnern, das ist von der Umstellung nicht betroffen (sie gilt fuer R15-Spielerfiguren).
- Ob `StarterPlayer.AvatarJointUpgrade` im Place gesetzt ist, ist nicht lesbar (Skript ohne Berechtigung, Stufe: unbekannt). Im Studio unter StarterPlayer nachsehen.

## Bewertung fuer das Projekt
Hohe Prioritaet vor dem 18.02.2027: `AnimationController` und `EmoteController` auf `AnimationConstraint` oder `Transform` umstellen und im Spiel pruefen. Eintrag im Vorfall-Stil: [[Roblox_Befund_Motor6D_2027]].

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[AnimationController]], [[EmoteController]], [[CutFeelController]], [[Roblox_Befund_Motor6D_2027]]
