---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/UiKit.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# UiKit

TL;DR: Phase E: das eine Bild-Kit. Fenster bauen Knoepfe, Rahmen, Karten, Slots, Balken und Symbole nur noch hier. FeatureFlags.UI_BILDER aus oder Bild fehlt: es kommt die gezeichnete Version (WindowKit / ShopIcons) und bei einem fehlenden Bild steht EINMAL eine Warnung in der Konsole. Nie ein leeres Feld.

## Datei
`src/client/ui/UiKit.luau` (685 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[AsphaltPbrAssets]]
- `FeatureFlags` (Konfig, Notiz folgt in Welle 3)
- [[UiKitDaten]]
- [[UiTheme]]

## Genutzt von
- [[BoostPage]]
- [[DailyWindow]]
- [[GearController]]
- [[LoadingCover]]
- [[QuestWindow]]
- [[StartHud]]
- [[ToastView]]
- [[VictoryPanel]]
- [[WindowKit]]
- [[ZoneMapWindow]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
