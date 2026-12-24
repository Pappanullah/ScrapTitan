---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: Gate-Laeufe 24.12.2026, Commits 99ec5c0 und 09ffc18
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Gate_rot_durch_fremde_Dateien

TL;DR: Das Release-Gate war zweimal rot, obwohl der eigene Commit sauber war: Dateien einer parallelen Sitzung waren halb fertig.

## Symptom
Test 37 meldete `Titan17_WolkenKite.glb: nur 0 Clips (8 erwartet)`; spaeter Test 1 `AssetRegistry` 189 Namen gegen 188 Modelle (`BB_Titan15_NeonNarr`); Test 27 `ZAHLEN.md veraltet`.

## Ursache
Eine zweite Claude-Sitzung arbeitet im selben Ordner an der Modell-Pipeline. Ihre noch nicht committeten Dateien (`docs/neubau-360/modelle/claude_design/*`, `AssetRegistry.luau`, `FbxAssetIds.luau`) liegen im Arbeitsordner und fliessen in die Gates ein.

## Behebung
Eigene Commits nur mit gezielten Pfaden (`git add <Pfad>`, nie `git add -A`), den Fehler im Bericht benennen und fremde Dateien nicht anfassen. Nach Abschluss der anderen Sitzung wurde das Gate gruen (24.12.2026, 38 von 38).

## Lehre
Bei rotem Gate zuerst `git status` und die Test-Meldung lesen, bevor man den eigenen Code verdaechtigt. Ein rotes Gate durch fremde Dateien nie durch Aendern oder Committen dieser Dateien loesen.

## Beleg
Stufe B. Quelle: Gate-Laeufe 24.12.2026, Commits 99ec5c0 und 09ffc18. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Gesetz_12_Release_Gate]], [[Beleg_Welle3_Stichproben]], [[Beleg_Welle1_Stichproben]]
