---
type: fehler
status: aktuell
beweisstufe: C
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: Beleg_Welle4_Stichproben
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Zwei_Zonenlisten

TL;DR: `EconomyConfig.ZONE_PROFILES` nennt sechs Zonen, `WorldConfig` zehn, nur `ReactorCore` ist gemeinsam.

## Symptom
`ZONE_PROFILES` hat `AbyssalGraveyard`, `DeepPit`, `MoltenFoundry`, `ReactorCore`, `RustCanyon`, `SalvageCitadel`. `WorldConfig.ZONE_LIST` hat `Harbor`, `GearDesert`, `AcidSwamp`, `IceFactory`, `LavaForge`, `SkyArchipelago`, `AbyssWreck`, `NeonRuins`, `ReactorCore`, `SecretIsles` (geladene Module, Stufe C).

## Ursache
Vermutung (E): `EconomyConfig` stammt aus der Zeit vor dem Welt-Ausbau mit zehn Inseln und wurde nicht mitgezogen.

## Behebung
Nicht behoben. Wie `getZoneWreckMultiplier` und `getZoneExtractionMultiplier` mit unbekannten Zonen umgehen, ist nicht geprueft.

## Lehre
Bei neuen Zonen alle Konfig-Dateien nach Zonen-Namen durchsuchen; ein Test koennte die Namen-Mengen vergleichen.

## Beleg
Stufe C. Quelle: Beleg_Welle4_Stichproben. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Zonen_Uebersicht]], [[EconomyConfig]], [[WorldConfig]], [[Beleg_Welle4_Stichproben]]
