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

# Vorfall_Vault_Zeilenversatz

TL;DR: Der erste Lauf der Inhalts-Notizen nannte bei Welt-Ereignissen und Ausruestung die Zeile des Vorgaengers.

## Symptom
Beim Gegenabgleich (1192 Wert-Zeilen gegen die Quelle) fielen 93 Zeilen auf: z. B. `Ereignis_BlackoutFog`, Feld `cashMultiplier`, Zeile 66 zeigte `1.0` des Vorgaengers statt `2.0` in Zeile 74.

## Ursache
Das Skript suchte ab drei Zeilen vor dem Eintrag und traf so die Felder des Vorgaenger-Eintrags.

## Behebung
Suche beginnt jetzt an der Zeile des Eintrags selbst. Nach dem Neulauf stimmten 1169 von 1192 Zeilen exakt, die 23 Abweichungen sind nur ASCII-Umschrift von Umlauten.

## Lehre
Erzeugte Notizen immer maschinell gegen die Quelle abgleichen, nicht nur ansehen. Zeilennummern sind Behauptungen.

## Beleg
Stufe C. Quelle: Beleg_Welle4_Stichproben. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Beleg_Welle4_Stichproben]], [[Content_Uebersicht]], [[Konfig_Uebersicht]]
