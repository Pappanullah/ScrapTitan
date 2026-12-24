---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/hud/DevConsoleWindow.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DevConsoleWindow

TL;DR: Entwickler-Konsole (nur fuer den Besitzer, siehe DevConsoleController): das Fenster. Alle Knoepfe schicken nur einen Aktionsnamen an den Server. Der Client setzt nie selbst Werte.

## Datei
`src/client/ui/hud/DevConsoleWindow.luau` (1183 Zeilen), Schicht: Client-UI-Fenster. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[UiTheme]]
- [[WindowKit]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers`
- Erwaehnt in Lune-Test(s): 28

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
