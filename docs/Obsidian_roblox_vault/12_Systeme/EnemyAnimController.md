---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/EnemyAnimController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EnemyAnimController

TL;DR: Spielt die Animationen der Gegner-Modelle (Claude Design) am Client ab. Nur aktiv, wenn FeatureFlags.ENEMY_ANIMATIONS an ist. Der Server haengt die Teile per Motor6D (Name AnimJoint) an eine Kette und markiert das Modell mit dem Tag EnemyAnim und dem Attribut AnimId. Hier wird nur Motor6D.Transform gesetzt (wie bei...

## Datei
`src/client/controllers/EnemyAnimController.luau` (298 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
