# Phase 5: Design-System (Figma) – Zwischenstand 15.12.2026

Figma-Datei: https://www.figma.com/design/gqH5Nyftaud7teffn5pTMn (Seite „Design-System“). Schrift: Fredoka Bold (wie `Enum.Font.FredokaOne` im Spiel).

## Fertig in Figma (Stufe B: Bilder angesehen)
- Variablen `Farben` (14, 1:1 aus `UiTheme.COLORS`, Code-Name als Web-Syntax hinterlegt) und `Masse` (Ecken 8/12/14/Pille, Striche 1/1,5/2, Abstände 4–24, Berührfläche 48, Mindestschrift 14).
- 4 Textstile (Titel 24, Knopf 18, Text 16, Klein 14).
- Bausteine: Knopf (6 Zustände: Normal, Gedrückt, Gesperrt, Wartet, Neu, Fertig), Fenster, Belohnungs-Karte, Balken, Meldung.
- 6 Handy-Entwürfe quer (844x390), je 2 Varianten: HUD, Starterpaket, Tagesgeschenk.

## Noch offen (Phase 5/6)
Entwürfe für Shop, Game Pässe, Sammlung, Aufgaben, Tausch, Talente, Stil, Optionen, Sieg, Niederlage, Ladebildschirm, Tutorial, Freunde. Symbole, 9-Slice-Rahmen, Banner, Abzeichen (Upload nur nach Erlaubnis, nur kostenlos). Werbung (Spiel-Symbol, 5 Vorschaubilder, Store-Texte) in Figma/Canva. Federn, Klick, Leuchten und fliegende Belohnungen sind Roblox-Code (Phase 6).

## Messlatte aus dem Code (Ausgangswert für Phase 6)
- 77 von 140 `TextSize`-Zeilen in `src/client` sind kleiner als 14 (MainHud 52, SeasonPassModal 7, Overhaul72Hud 5, TradeModal 4). Vieles davon steckt im versteckten alten HUD.
- Das Figma-MCP „figma“ lieferte am 15.12. dauerhaft „overflow“-Fehler; der zweite Zugang (Connector 22a4ea1e) ging.
