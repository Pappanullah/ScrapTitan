---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/fenster-bauen/SKILL.md, .claude/skills/roblox-ui-polish/SKILL.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Fenster_Bauen

TL;DR: Entwurf zuerst in Figma, dann eine eigene Datei in `src/client/ui/hud/` mit `WindowKit`; nie neue aeussere Locals in `MainHud.init()`.

## Wann
Fuer jedes neue Fenster oder jede neue Anzeige.

## Voraussetzungen
Figma-Datei `gqH5Nyftaud7teffn5pTMn` (Seite Design-System), Schrift Fredoka; Gesetze 5, 8 und 9.

## Schritte
1. Entwurf in Figma mit den Bausteinen Knopf, Fenster, Belohnungs-Karte, Balken, Meldung; mindestens zwei Varianten, Handy quer (844 x 390) zuerst.
2. Regeln: Schrift mindestens 14 px, Knopf mindestens 48 px, Anzeigen hoechstens 20 Prozent des Bildes, immer genau ein klares naechstes Ziel, nichts ueberlappt oder wird abgeschnitten.
3. Code als eigene Datei in `src/client/ui/hud/` mit `WindowKit` (Rahmen, Kopf, Schliessen-Knopf). Neue HUD-Bloecke als Modul-Hilfe oberhalb von `MainHud.init()`, dort nur ein Aufruf.
4. Nur echte `UiTheme.COLORS`-Schluessel, keine Glyphen oder Emojis, `LightInfluence = 0` auf jedem `SurfaceGui` und `BillboardGui`, `%%` in `string.format`.
5. Freischaltung ueber `src/shared/config/Unlocks.luau`; neue Fenster nicht im Bild der ersten Spielminuten.
6. Pruefen: Fenster per `QAOpenModal` oeffnen, Texte messen (`TextBounds`, Schrift mindestens 14, `TextFits`), Knopfgroessen messen, Bild ansehen. Danach `stylua`, `selene` und [[Rezept_Release_Gate]].

## Pruefung
Messwerte statt Augenmass: Schriftgroesse und Knopfgroesse per Skript, Bild fuer das Aussehen.

## Verlinkte Skills
Skills `fenster-bauen` und `roblox-ui-polish`.

## Wenn es schiefgeht
`MainHud.init()` steht am 200-Register-Limit: ein neuer aeusserer Local bricht das Spiel beim Laden ([[Gesetz_05_Register_Limit]]). Tofu-Kaesten im Text: Glyph benutzt ([[Gesetz_08_Keine_Glyphen]]).

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Gesetz_05_Register_Limit]], [[Gesetz_08_Keine_Glyphen]], [[Gesetz_09_UiTheme_Farben]], [[MainHud]], [[UiTheme]], [[Rezept_Release_Gate]]
