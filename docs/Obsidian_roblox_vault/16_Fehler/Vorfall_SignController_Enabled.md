---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: docs/qualitaet/maengelliste.md M-0512
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_SignController_Enabled

TL;DR: Der Boss-Name erschien doppelt, weil `SignController` das Feld `Enabled` aller Schilder in jedem Schritt ueberschrieb.

## Symptom
M-0512: Boss-Leiste zeigte "BOSS: Deep Kraken" und "Deep Kraken - Tentacles" gleichzeitig.

## Ursache
Der `SignController` setzte `Enabled` aller Schilder jeden Schritt neu und machte damit das Ausblenden der Boss-Leiste unwirksam (laut Liste Stufe B).

## Behebung
Neues Attribut `HudHidden` steuert die Sichtbarkeit; Beweis `bossleiste_nachher_pc.jpg` (Schild `Enabled=false`).

## Lehre
Wenn zwei Skripte dieselbe Eigenschaft setzen, gewinnt das spaetere: Sichtbarkeit ueber ein Attribut steuern, nicht ueber `Enabled`.

## Beleg
Stufe B. Quelle: docs/qualitaet/maengelliste.md M-0512. Datum: 2026-12.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Fehlerklasse_UI]], [[MainHud]]
