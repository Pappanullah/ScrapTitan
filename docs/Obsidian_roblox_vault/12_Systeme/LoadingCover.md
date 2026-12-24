---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/LoadingCover.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# LoadingCover

TL;DR: Ladebildschirm: Szenenbild, Titel-Schriftzug, Balken und ein Tipp. Deckt den Start ab, bis der Client bereit ist (mindestens MIN_SECONDS, hoechstens MAX_SECONDS). Fehlt das Bild, bleibt ein einfarbiger Hintergrund; der Rest funktioniert trotzdem.

## Datei
`src/client/ui/LoadingCover.luau` (242 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[UiKit]]
- [[UiTheme]]

## Genutzt von
- [[Client_Init]]

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
