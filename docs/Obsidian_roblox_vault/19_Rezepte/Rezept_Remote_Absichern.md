---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: src/shared/network/Remotes.luau:499,599-630; src/server/services/SecurityAudit.luau:35-117
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Remote_Absichern

TL;DR: Jeder Remote braucht einen Eintrag in `REMOTE_NAMES`, Argumentpruefung, Rate-Limiter mit Aufraeumen beim Verlassen und, wo es um Orte geht, Lebend- und Distanzpruefung.

## Wann
Immer, wenn Client und Server eine neue Nachricht tauschen.

## Voraussetzungen
`src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`, `Remotes.initServer`, `Remotes.get`), `SecurityAudit`.

## Schritte
1. Namen in `REMOTE_NAMES` eintragen. `Remotes.initServer` legt nur Remotes der Liste an (`for ... in ipairs(REMOTE_NAMES)`); was fehlt, existiert nicht ([[Vorfall_OpenContractBoard_fehlt]]).
2. Server-Handler: Argumente pruefen mit `SecurityAudit.isValidFiniteNumber` und `SecurityAudit.isValidString` (Laenge begrenzen), nie dem Client glauben.
3. Limiter anlegen: `SecurityAudit.createLimiter("<Tag>", maxTokens, refillPerSec)` und vor der Arbeit `consume(player, 1)`.
4. `SecurityAudit.isAlive(player)` und, wo ein Ort gemeint ist, `SecurityAudit.isWithinDistance(player, pos, 16, "<Tag>")`.
5. In `Players.PlayerRemoving` den Limiter mit `clear(player)` aufraeumen.
6. Mit [[Rezept_Studio_Pruefung]] Schritt 'Angriff auf Remotes' wiederholen.

## Pruefung
Server-Fehler 0 und Spielwerte unveraendert nach dem Feuern mit schlechten Argumenten (Stufe B).

## Verlinkte Skills
Skill `studio-pruefung`; Gesetz 7.

## Wenn es schiefgeht
Remote ist im Spiel nicht da: nicht in `REMOTE_NAMES`. Beispiel: `OpenContractBoard` fehlte im Studio, weil es nicht in der Liste stand (Stufe B); am 24.12.2026 nachgetragen und erneut gemessen (95 Remotes).

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Remotes_Uebersicht]], [[SecurityAudit]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Vorfall_OpenContractBoard_fehlt]]
