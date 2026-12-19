---
name: fenster-bauen
description: Ein neues Fenster oder eine Anzeige fuer SCRAP TITAN planen und bauen (Figma-Entwurf nach Roblox-Code), mit den festen Regeln fuer Schrift, Knoepfe, Farben, Register-Grenze.
---

# Fenster bauen

1. Entwurf zuerst in Figma (Datei `gqH5Nyftaud7teffn5pTMn`, Seite "Design-System"): Bausteine `Knopf`, `Fenster`, `Belohnungs-Karte`, `Balken`, `Meldung`, Farben/Masse als Variablen. Mindestens 2 Varianten, Handy quer (844x390) zuerst. Schrift Fredoka.
2. Regeln: Schrift mindestens 14 px, Knopf mindestens 48 px, Anzeigen hoechstens 20 % des Bildes, immer genau ein klares naechstes Ziel, nichts ueberlappt oder wird abgeschnitten.
3. Code: neue Fenster als eigene Datei in `src/client/ui/hud/` mit `WindowKit` (Rahmen, Kopf, Schliessen-Knopf). Nie neue aeussere `local`s in `MainHud.init()` (200-Register-Grenze), nur Modul-Hilfen oberhalb. Nur `UiTheme.COLORS`-Schluessel, keine Glyphen und keine Emojis (Symbole als gezeichnete Bilder, `ShopIcons.draw`), `LightInfluence = 0` auf jedem SurfaceGui/BillboardGui.
4. Freischaltung ueber `src/shared/config/Unlocks.luau` (neue Fenster nicht im ersten Spielminuten-Bild).
5. Pruefen mit Skill `studio-pruefung`: Fenster per `QAOpenModal` oeffnen, alle Texte messen (`TextBounds`, Schrift >= 14, `TextFits`), Knopfgroessen messen, Bild ansehen.
6. Danach `stylua`, `selene`, `release-pruefung`.
