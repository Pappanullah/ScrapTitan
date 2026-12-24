---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/BazaarHubAnimator.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BazaarHubAnimator

TL;DR: Animiert den Bazaar-Hub: NPC-Figuren an den Stationen Forge, Gadgets und Fusion, Holo-Baugruppen und Dock-Trophaeen; gelesen nur der Typ-Kopf bis Zeile 80.

## Datei
`src/client/controllers/BazaarHubAnimator.luau` (1842 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
