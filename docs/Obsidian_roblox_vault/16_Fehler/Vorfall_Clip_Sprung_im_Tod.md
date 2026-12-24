---
type: fehler
status: aktuell
beweisstufe: C
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: docs/qualitaet/maengelliste.md M-0789, M-0811
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Clip_Sprung_im_Tod

TL;DR: In 3 von 12 gelieferten Modellen springt der Tod-Clip in einem Schritt von Koerperhoehe auf Boden-Null.

## Symptom
M-0789 und M-0811: SnowGolem `hip_plate` 3,60 Stud bei 1,00 s, `Boss_BogMother` `body` 3,79 Stud bei 1,30 s, `CamoStalker` `body` 2,32 Stud bei 1,00 s; die anderen neun Tod-Clips laufen stetig (Messung `glb_clips.py --messen`, Stufe C).

## Ursache
Erst vermutete ich die Abtastrate (10 Bilder je Sekunde) als Ursache; das war ein eigener Fehlschluss, denn auch mit 30 Bildern bleibt der Sprung. Die Keyframes der GLB selbst haben den Sprung. Vermutlich kommt es vom Prompt-Zug "Tod: platzt in Stuecke" (Stufe E).

## Behebung
Bei der naechsten Lieferung korrigieren lassen (M-0792). Die Messung ueber alle zwoelf Lieferungen steht in M-0811.

## Lehre
Erst die Rohdaten (Keyframes) ansehen, dann eine Ursache behaupten. Eine Messung ueber alle Modelle zeigt, ob ein Fehler Einzelfall oder Muster ist.

## Beleg
Stufe C. Quelle: docs/qualitaet/maengelliste.md M-0789, M-0811. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Gegner_Uebersicht]], [[Fehlerklasse_Modelle]], [[Schalter_Atlas]]
