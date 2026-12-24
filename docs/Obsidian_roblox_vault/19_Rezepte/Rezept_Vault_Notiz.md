---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: docs/Obsidian_roblox_vault/10_Gehirn/00_Regeln.md Abschnitte 3, 4, 7
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Vault_Notiz

TL;DR: Jede Notiz hat Properties, eine TL;DR-Zeile, mindestens fuenf Wikilinks und eine Beweisstufe; Fakten nur aus Code, Messung oder Quelle.

## Wann
Bei jeder neuen oder geaenderten Notiz im Vault.

## Voraussetzungen
Regeln in [[00_Regeln]]; Vorlagen in `90_Templates/Vorlage_*.md`.

## Schritte
1. Vorlage passend zum Typ kopieren (gesetz, system, remote, konfig, content, entscheidung, fehler, roblox, rezept, beleg, sitzung, glossar, moc).
2. Properties ausfuellen: `type`, `status`, `beweisstufe`, `bereich`, `tags`, `aliases`, `quelle`, `geprueft_am`, `naechste_pruefung` (60 Tage).
3. Zeile 1 nach dem Frontmatter: `TL;DR:` mit 1 bis 3 Saetzen. Mindestens 5 sinnvolle Wikilinks.
4. Dateiname vault-weit eindeutig (Wikilinks loesen nach Dateiname auf), ASCII-Umlaute, keine Glyphen oder Emojis. In Tabellen keinen Alias mit senkrechtem Strich benutzen (der Strich bricht die Zelle), sondern Verweis, Leerzeichen und Anzeigename in Klammern.
5. Behauptung per `grep` gegen `src/` pruefen; keine Zahl ohne Fundstelle; keine Schluessel, nie `.env`.
6. Sitzungsende: 3 bis 5 neue oder verbesserte Notizen.

## Pruefung
Pruefskript `lune run tools/vault/pruefen.luau` (nur lesend, meldet Waisen, tote Links, fehlende Properties, TL;DR, zu wenige Links, Nicht-ASCII, faellige Pruefungen) und `lune run tools/docs_zahlen_schreiben.luau` (zaehlt Vault-Notizen).

## Verlinkte Skills
Skill `obsidian:obsidian-markdown`.

## Wenn es schiefgeht
Verbotene Belegsaetze: 'passt schon', 'sieht gut aus', 'sollte funktionieren'. Widerspricht eine Notiz dem Code, gewinnt der Code, die Notiz bekommt `status: veraltet`.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[00_Regeln]], [[00_Dashboard]], [[Vorfall_Vault_Zeilenversatz]]
