---
type: fehler
status: aktuell
beweisstufe: D
bereich: roblox
tags: [fehler, roblox/befund]
aliases: []
quelle: src/client/controllers/AnimationController.luau, EmoteController.luau; https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md (abgerufen 2026-12-24)
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-31
---

# Roblox_Befund_Motor6D_2027

TL;DR: Laut Roblox-Doku bekommen R15-Spielerfiguren ab 18.02.2027 AnimationConstraint statt Motor6D; Rutsch-Pose und Emotes schreiben `C0` von Motor6D-Gelenken und wuerden dann vermutlich still ausfallen (aus Code und Doku abgeleitet, im Spiel nicht ausprobiert, Stufe D).

## Befund (Stufe D, Code gelesen)
- `AnimationController.luau:87-96` (`_getJoint`): sucht per `FindFirstChild(jointName, true)` und prueft `IsA("Motor6D")`, merkt sich `found.C0`; Zeilen 139 bis 151 setzen `rightShoulder.C0`, `leftShoulder.C0`, `waist.C0` fuer die Rutsch-Pose (`slideAlpha`).
- `EmoteController.luau:33-60`: gleiche Bauweise, `_baseC0` und Pruefung `IsA("Motor6D")`.
- Bei AnimationConstraint-Gelenken liefert `IsA("Motor6D")` laut Roblox-Dokumentation `false`; `_getJoint` gibt dann `nil` zurueck. Der Code stuerzt nicht ab (die Aufrufer pruefen auf `nil`), aber Pose und Emote wirken nicht mehr.

## Was Roblox sagt
Ab 18. Februar 2027 bekommen alle R15-Spielerfiguren AnimationConstraint-Gelenke, ohne Abschaltmoeglichkeit. `C0`, `C1`, `Part0`, `Part1` sind dort schreibgeschuetzt. Posen werden ueber `joint.Transform` im Client-Handler an `RunService.PreSimulation` aufgesetzt.

## Warum die Pruefung frueher ansteht
Die Frist ist der 18.02.2027; deshalb steht `naechste_pruefung` auf 2027-01-31 statt 60 Tage (siehe Regel in [[00_Regeln]]).

## Nicht betroffen
`ExoCutterVisualService` und `EnemyAnimRig` erzeugen eigene `Motor6D`-Objekte an Teilen und Gegnern; `CutFeelController` zielt den Arm bereits ueber `IKControl`.

## Offene Fragen
- Ist `StarterPlayer.AvatarJointUpgrade` im Place gesetzt? Nicht per Skript lesbar (fehlende Berechtigung): im Studio unter StarterPlayer nachsehen.
- Spielt das Spiel die Rutsch-Pose und Emotes sichtbar ab (Stufe B)? Nicht ausgeloest, nur gelesen.

## Vorschlag
Umstellen auf `AnimationConstraint` mit `Transform`-Aufsatz und im Spiel pruefen, vor dem 18.02.2027. Entscheidung und Auftrag liegen beim Nutzer.

## Siehe auch
[[Roblox_Avatar_Joint_Upgrade]], [[Roblox_Uebersicht]], [[AnimationController]], [[EmoteController]], [[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]]
