---
type: moc
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [moc, fehler]
aliases: []
quelle: docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fehler_Uebersicht

TL;DR: Fehler-Museum: 809 Maengel aus der alten Liste (nach Kategorie ausgewertet) plus 12 Vorfaelle mit Ursache, Behebung und Lehre.

## Die Maengelliste in Zahlen (Stufe D)
Die Liste `docs/qualitaet/maengelliste.md` hat 809 Eintraege (hoechste Nummer 813; Nummern werden nie neu vergeben, die Liste wird nicht mehr gefuehrt).

| Schwere | behoben | gebaut (ungeprueft) | offen | widerlegt | sonstige |
|---|---|---|---|---|---|
| B | 5 | 1 | 0 | 0 | 0 |
| S | 74 | 27 | 53 | 3 | 1 |
| M | 175 | 45 | 156 | 5 | 6 |
| K | 94 | 36 | 112 | 6 | 1 |
| ? | 0 | 0 | 0 | 0 | 9 |

## Nach Kategorie
- [[Fehlerklasse_UI]] (UI-Bau und Anzeige): 117
- [[Fehlerklasse_Texte]] (Texte und Sprache): 114
- [[Fehlerklasse_HUD]] (HUD (Start-Anzeige)): 82
- [[Fehlerklasse_Knoepfe]] (Knoepfe und Bedienung): 37
- [[Fehlerklasse_Fenster]] (Fenster): 36
- [[Fehlerklasse_Studio]] (Studio, Messung, Konsole): 28
- [[Fehlerklasse_Modelle]] (Modelle, Animation, Bilder): 159
- [[Fehlerklasse_Prozess]] (Prozess, Pakete, Pruefung): 66
- [[Fehlerklasse_Sonstige]] (Sonstiges): 170

## Vorfaelle mit bekannter Ursache
- [[Vorfall_Rojo_nicht_verbunden]]
- [[Vorfall_OpenContractBoard_fehlt]]
- [[Vorfall_Gate_rot_durch_fremde_Dateien]]
- [[Vorfall_Agentenzahlen_falsch]]
- [[Vorfall_Vault_Zeilenversatz]]
- [[Vorfall_Alter_Vault_veraltet]]
- [[Vorfall_Zwei_Zonenlisten]]
- [[Vorfall_SignController_Enabled]]
- [[Vorfall_Billboard_AlwaysOnTop]]
- [[Vorfall_Vertexfarben_doppelt]]
- [[Vorfall_Clip_Sprung_im_Tod]]
- [[Vorfall_Generische_Teilnamen]]

## Offene schwere Punkte
[[Fehler_Offene_Schwere]]: 81 Eintraege, die als schwer oder blockierend gelten und offen oder ungeprueft sind.

## Wie man das Museum benutzt
- Bevor man ein Fenster, einen Knopf oder ein Modell baut: die passende Fehlerklasse lesen, die Messlatten gelten weiter.
- Wenn etwas im Spiel anders aussieht als im Code: [[Vorfall_Rojo_nicht_verbunden]].
- Vor jedem Bericht ueber Zahlen von Agenten: [[Vorfall_Agentenzahlen_falsch]].

## Siehe auch
[[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[00_Dashboard]], [[Beleg_Welle5_Stichproben]], [[Entscheidungen_Uebersicht]]
