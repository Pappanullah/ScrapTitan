---
type: gesetz
status: aktuell
beweisstufe: C
bereich: ui
gesetz: 8
tags: [gesetz]
aliases: [Glyph-Verbot]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:883, docs/qualitaet/maengelliste.md M-0758
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 8: Keine Glyphen und keine Emojis

TL;DR: Keine Glyphen und keine Emojis in Spieltexten. Symbole sind gezeichnete Bilder. Test 14 prueft nur src/client.

## Text
Keine Sonderzeichen-Glyphen und keine Emojis in UI- oder Welttexten (auch nicht Haken, Pfeile, Sterne, Blitz, Quadrate). Nur Buchstaben, Ziffern, gewoehnliche Satzzeichen. Symbole als gezeichnete Bilder (`ShopIcons.draw` oder `ImageLabel`).

## Warum
Nutzerentscheidung: Glyphen wirken billig. Dazu Tofu-Kaesten, wo die Schrift ein Zeichen nicht hat.

## Pruefbefehl
- Test 14 (0 verbotene Glyphen in 94 Client-Dateien; 24.12.2026, Stufe C)

## Fundstellen im Code
- Pruefer: `tests/run_all.luau:883`, Suchbereich `src/client/`
- Server und Shared (z. B. Konfigtexte) sind **nicht** abgedeckt

## Bekannte Verstoesse und Luecken
M-0758: Der Store-Text `docs/o76/p8/store_text.md` hatte 11 Zeichen aus den verbotenen Bereichen. Status laut Maengelliste: offen (vor der Veroeffentlichung ersetzen). Dokumente und Store-Texte pruft kein Test.

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_09_UiTheme_Farben]], [[Gesetz_04_String_Format]], [[UiTheme]], [[Fallstricke]]
