---
type: fehler
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: Beleg_Welle2_Stichproben
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Alter_Vault_veraltet

TL;DR: Die automatisch erzeugten Notizen von Overhaul 64 beschrieben 18 Remotes und 4 Module, die es nicht mehr gibt, und kannten 26 Dienste nicht.

## Symptom
Phase 0 der Vault-Pruefung (Stufe D): 26 von 86 Diensten ohne Notiz, 18 Remote-Notizen zu entfernten Remotes (z. B. `AuctionBid`, `RequestSpin`, `PickupScrap`), 4 Notizen ohne Quelldatei (`ContractService`, `CrateRouletteModal`, `FastTravelModal`, `SabotageController`), Dashboard nannte 73 Services und Stand 15.12.

## Ursache
Die Notizen wurden einmal von einem Skript erzeugt und danach nie gegen den Code geprueft; der Code wurde weiter umgebaut.

## Behebung
Welle 2 erzeugte die 12_Systeme- und 13_Remotes-Notizen neu aus dem Code, die alten Ordner liegen archiviert in `_archiv\2026-12-24\vault_ersetzt`. Jede Notiz hat jetzt `geprueft_am` und `naechste_pruefung`.

## Lehre
Notizen, die Code beschreiben, muessen ein Prueftdatum tragen und per Skript gegen `src/` abgleichbar sein.

## Beleg
Stufe D. Quelle: Beleg_Welle2_Stichproben. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Beleg_Welle2_Stichproben]], [[Systeme_Uebersicht]], [[Remotes_Uebersicht]], [[00_Regeln]]
