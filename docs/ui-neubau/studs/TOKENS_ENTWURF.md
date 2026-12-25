# TOKENS_ENTWURF fuer src/client/ui/UiTheme.luau (Stand 25.12.2026, noch NICHT eingebaut)

Einbau erst in Phase 4 / Welle 1, nachdem Paket 1 bis 3 gemessen sind. Regel: nur dort, nie als Zahlen in Fenstern; neue Farben zuerst hier als Token.

Neue COLORS-Keys (alle bisherigen bleiben): DONE = #8C97B0, LOCKED = #5A5F70, STEEL = #8A96AE, STEEL_BLUE = #4B7BC8, INK = #14100C (Kontur der Bilder; OUTLINE im Code bleibt vorerst), WINDOW_INNER = #1B2038, GOLD_TEXT = #FFD23F (existiert als ACCENT_GOLD).
Neue Tabellen: UiTheme.EDGE = { WINDOW = 8, BUTTON = 6, BADGE = 4 } (Fasen in px), UiTheme.OUTLINE_PX = { NORMAL = 3, BIG = 4 }, UiTheme.SHADOW = { OFFSET = 4, PRESSED = 1, TRANSPARENCY = 0.45 }, UiTheme.GLOSS = { HEIGHT = 0.22, TRANSPARENCY = 0.62 }, UiTheme.GRID = 8, UiTheme.GAP_MIN = 12, UiTheme.TAP_MIN = 44, UiTheme.FONT_STEPS = { 14, 16, 18, 22, 28, 36 }.
Bewegung (Entwurf, wird BEWEGUNG.md): Pop 0,18 s Back-Easing Out, Slide 0,22 s Quad Out, Klick-Squash 0,08 s auf 0,94 dann 0,12 s Back Out, Glanzdurchlauf 0,6 s Linear alle 4 s (nicht bei LowVfxMode), Zahlen hochzaehlen 0,5 s Quad Out, Staffelung 0,04 s je Element.
Rarity-Tabelle: Farbe + Form-Name + Wort aus EIGENER_STIL.md, Abschnitt 5 (RARITY_COMMON und RARITY_SECRET existieren schon).
