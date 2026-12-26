# Studio-Welle 9: Karten und Zeilen in Talente, Drohnen, Stil, Pass, Buch (Stand 26.12.2026)

## Vorher (Beweis B)
ui_welle9_<name>_vorher_{pc,handy}.jpg sind die Nachher-Fotos der Welle 8 (gleicher Code-Stand).

## Umgesetzt
- StudsUi.inset(card, px): Inhalt einer Karte nach innen ruecken, damit nichts auf dem Metallrahmen liegt.
- StudsUi.cardButton(button, ink, hit): Knopf auf dem goldenen Schild unten in karte_01; durchsichtige Tippflaeche, dunkle Schrift, Zustandsfarben des Fensters werden zurueckgesetzt.
- Talente: karte_01 auf alle Karten, Knopf auf dem Schild (Tippflaeche 54 px).
- Drohnen: karte_01 auf die vier Karten, Inhalt nach innen.
- Stil: karte_01 auf die fuenf Dock-Karten; "Aktiv" in dunkler Schrift auf dem Schild. Titel-Seite: Scrollbereich mit festen Kartenhoehen (126 px), Knoepfe 54 px (M-1078 behoben). Titel-Karten bleiben im alten Look (Seitenverhaeltnis passt nicht zu karte_01).
- Pass: zeile_01 auf alle 30 Tier-Zeilen; noch nicht freigeschaltete Zeilen abgedunkelt.
- Buch: zeile_01 auf alle Listenzeilen, Text rueckt hinter den Ring.
- M-1081 geklaert: die leeren Zeilen im Buch waren ein Testfehler (Fenster per Skript eingeblendet, ohne das Oeffnen-Programm). Beim echten Oeffnen stehen Namen, Stufen und Preise da.

## Testweg (neu)
Fenster ohne QAOpenModal (Buch): GuiService.SelectedObject auf den Oeffnen-Knopf setzen, dann Taste Return (user_keyboard_input). Das loest Activated wirklich aus. Stil-Titel-Seite: Scrollbereich per Skript einblenden.

## Messung (Beweis B, Studio Test-Kopie, nicht gespeichert)
- PC: Bildrate 74, /smoketest PASS 40 / FAIL 0 / Fehler 0.
- iPhone 17 Pro quer: Skalierung 0,86 bis 0,92, kleinste Tippflaeche in Talente und Stil 47,8 px, Buch 44,2 px, Drohnen und Pass 47,8 px, keine Schrift unter 12 px, Bildrate 75.
- Fotos: ui_welle9_<name>_{vorher,nachher}_{pc,handy}.jpg (Stil-Titel nur PC).

## Offen
M-1083 bis M-1085.
