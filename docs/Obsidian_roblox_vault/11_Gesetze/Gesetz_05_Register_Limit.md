---
type: gesetz
status: aktuell
beweisstufe: D
bereich: ui
gesetz: 5
tags: [gesetz]
aliases: [Register-Limit]
quelle: CLAUDE.md Abschnitt 2, src/client/ui/MainHud.luau:2473
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 5: 200-Local-Register-Limit

TL;DR: In MainHud.init() keine neuen aeusseren locals, in CombatVfxController neue Bloecke in eine sofort aufgerufene Funktion kapseln. Kein Test dafuer.

## Text
- `src/client/ui/MainHud.luau`: in `MainHud.init()` (ab Zeile 2473) keine neuen aeusseren `local`-Variablen oder `local function`. Hilfen kommen als Modul-Funktionen oberhalb von `init()`.
- `src/client/controllers/CombatVfxController.luau`: neue Top-Level-Bloecke in `;(function(): () ... end)()` kapseln.

## Warum
Luau erlaubt je Funktion nur 200 lokale Variablen. Beide Dateien sind riesig (MainHud 6683 Zeilen, CombatVfxController 10847 Zeilen, Stand 24.12.2026). Genauer Fehlertext beim Ueberschreiten: unbekannt, nicht geprueft.

## Pruefbefehl
- **Kein Test.** Studio meldet beim Laden einen Fehler. Nach jeder Aenderung an beiden Dateien Play starten und die Ausgabe lesen (Skill `studio-pruefung`).
- Anzahl der Locals in `init()`: unbekannt (nicht gezaehlt).

## Fundstellen im Code
- Beispiel fuer ausgelagerten Helfer: Kommentar `O42: Gekapselter Helper ausserhalb MainHud.init()` in `src/client/ui/MainHud.luau:39`
- Das Kapselmuster `;(function` kommt in `CombatVfxController.luau` derzeit 0 Mal vor (grep 24.12.2026)

## Bekannte Verstoesse und Luecken
M-0439: Der Bild-Toast sollte in MainHud entstehen, dort gilt die 200-Local-Grenze. Deshalb entstand das eigene Modul ToastView; der Aufruf wurde zurueckgenommen (Bild war schlechter), das Modul liegt ungenutzt. UI-Paket 1 (Commit 955f5a5) hat in `MainHud.init()` nur bestehende Werte geaendert, keine neuen Locals.

## Siehe auch
[[Gesetze_Uebersicht]], [[MainHud]], [[CombatVfxController]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Fallstricke]]
