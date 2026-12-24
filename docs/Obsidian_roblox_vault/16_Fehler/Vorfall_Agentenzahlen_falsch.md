---
type: fehler
status: aktuell
beweisstufe: C
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: Beleg_Welle3_Stichproben, Beleg_Welle4_Stichproben
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Agentenzahlen_falsch

TL;DR: Billige Lese-Agenten meldeten Zahlen, die nicht stimmten (FbxAssetIds 121 statt 188, AchievementConfig 8 statt 253).

## Symptom
In Welle 3 meldete ein Agent `FbxAssetIds.IDS` mit 121 Eintraegen und `AchievementConfig.LIST` mit 8 Erfolgen. Nachzaehlen ergab 188 (deckt sich mit `FBX_COUNT=188` im Gate) und 253 (aus dem geladenen Modul).

## Ursache
Die Agenten lasen nur den Anfang der Dateien und schaetzten die Zahl; bei grossen Tabellen stimmt das nicht.

## Behebung
Beide Zahlen wurden nachgezaehlt und in den Notizen korrigiert; die Zweck-Saetze aller Agenten gelten als Daten und werden stichprobenhaft geprueft.

## Lehre
Zahlen aus Agentenberichten nie ungeprueft uebernehmen. Zahlen aus dem geladenen Modul oder einem Skript holen, Agenten nur fuer Zweck-Saetze nutzen.

## Beleg
Stufe C. Quelle: Beleg_Welle3_Stichproben, Beleg_Welle4_Stichproben. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Beleg_Welle3_Stichproben]], [[Beleg_Welle4_Stichproben]], [[FbxAssetIds]], [[AchievementConfig]]
