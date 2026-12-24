---
type: gesetz
status: aktuell
beweisstufe: C
bereich: ui
gesetz: 9
tags: [gesetz]
aliases: [Farb-Token]
quelle: CLAUDE.md Abschnitt 2, src/client/ui/UiTheme.luau:33, tests/run_all.luau:813
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 9: Nur echte UiTheme.COLORS-Schluessel

TL;DR: Nur Schluessel, die in UiTheme.COLORS stehen. CLAUDE.md nennt 15, der Code hat 24; Test 13 gilt.

## Text
Farben kommen aus `UiTheme.COLORS.<SCHLUESSEL>`. Keine erfundenen Namen.

## Warum
Ein falscher Schluessel liefert `nil` und damit eine unsichtbare oder fehlerhafte Farbe zur Laufzeit.

## Pruefbefehl
- Test 13 (671 Verweise in 94 Client-Dateien, alle gueltig; 24.12.2026, Stufe C)

## Fundstellen im Code
- Tabelle: `src/client/ui/UiTheme.luau:33` (`table.freeze`)
- Im Code vorhanden (24 Schluessel): BG_VOID, BG_DARK, BG_PANEL, BG_ELEVATED, BG_CARD, BG_GLASS, OCHRE, ACCENT_AMBER, ACCENT_GOLD, CYAN, ACCENT_CYAN, RED, ACCENT_DANGER, GREEN, ACCENT_SUCCESS, PURPLE, ACCENT_MAGENTA, TEXT_MAIN, TEXT_DIM, OUTLINE, RARITY_COMMON, RARITY_SECRET, METAL_COPPER, METAL_BRASS

## Bekannte Verstoesse und Luecken
Widerspruch Doku gegen Code: `CLAUDE.md` listet 15 Schluessel (ohne OCHRE, CYAN, RED, GREEN, PURPLE, RARITY_*, METAL_*). Der Code gewinnt. Die Schluessel mit Farbnamen sind vermutlich Kurzformen der ACCENT-Schluessel (Stufe E, nicht verglichen).

## Siehe auch
[[Gesetze_Uebersicht]], [[UiTheme]], [[Gesetz_08_Keine_Glyphen]], [[Gesetz_05_Register_Limit]], [[Fallstricke]]
