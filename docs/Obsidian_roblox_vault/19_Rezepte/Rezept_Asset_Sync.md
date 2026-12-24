---
type: rezept
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: CLAUDE.md Gesetz 12; Gate-Lauf 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Asset_Sync

TL;DR: Bei neuen oder geaenderten `.fbx`, `.png`, `.ogg`: Sync-Skript laufen lassen und `AssetRegistry.luau` synchron halten (Test 1 prueft FBX-Paritaet).

## Wann
Immer, wenn ein FBX, PNG oder OGG hinzukommt oder sich aendert.

## Voraussetzungen
Gesetz 12 und Gesetz 2: `rbxassetid://` nur in `AsphaltPbrAssets.luau` und `AsphaltAudioAssets.luau`.

## Schritte
1. `tools/sync_all.ps1` oder `tools/sync_fbx_assets.ps1` ausfuehren (die Dateien selbst nicht von Hand aendern).
2. `AssetRegistry.luau` und `FbxAssetIds.luau` auf Gleichstand pruefen; Test 1 vergleicht AssetRegistry mit den FBX-Dateien.
3. Im Studio (Edit) `ReplicatedStorage.Assets` hydratisieren und `save_place`: nur nach dem Satz 'Speichere die Place'.
4. Hochladen nur nach 'Upload jetzt <Dateiname>'.
5. [[Rezept_Release_Gate]].

## Pruefung
Test 1 gruen (Zahl der FBX 188 laut Gate-Zeile vom 24.12.2026, Stufe C).

## Verlinkte Skills
Skill `modell-pipeline`.

## Wenn es schiefgeht
Test 1 meldet 189 gegen 188: eine Datei fehlt in einer Liste, meist von einer Parallelsitzung; nicht anfassen, sondern klaeren: [[Vorfall_Gate_rot_durch_fremde_Dateien]].

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Gesetz_02_Asphalt_Whitelist]], [[Gesetz_12_Release_Gate]], [[AssetRegistry]], [[FbxAssetIds]], [[Rezept_Release_Gate]]
