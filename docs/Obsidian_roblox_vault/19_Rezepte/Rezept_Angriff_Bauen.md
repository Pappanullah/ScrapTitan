---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/angriff-bauen/SKILL.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Angriff_Bauen

TL;DR: Jeder Angriff hat Auftakt, sichtbare Wirkung, Erholung und Ausweichfenster; Schaden entscheidet nur der Server.

## Wann
Fuer jeden neuen Angriff eines Gegners oder Bosses (mindestens drei Angriffe je Gegnertyp, Mangel M-0518).

## Voraussetzungen
Aufbauend auf `AttackFx`, `EnemyService` und `BossAnimController`.

## Schritte
1. Auftakt (0,6 bis 1,2 s): Koerper duckt sich, lehnt zurueck oder zittert (`AttackFx.windupOffset`); ein Warnkreis nur als Hinweis unter einem echten Angriff.
2. Wirkung sichtbar machen: Geschoss (`AttackFx.projectile`, Wurfbogen, landet am Ende des Auftakts) oder Schlag/Sprung mit `AttackFx.burst` am Einschlagpunkt.
3. Erholung (0,6 bis 1,6 s) ist die Zeit zum Schneiden; Ausweichfenster ist der ganze Auftakt, Schaden nur, wenn der Spieler beim Einschlag im Radius steht.
4. Schaden nur auf dem Server (`EnemyService._hurt` bzw. Boss `_hurt`) mit Schonzeit; der Client bestimmt nichts.
5. Ton: Auftakt-Knurren und Einschlag, hoechstens 2 Toene pro Sekunde, nur ueber vorhandene Audio-Assets (`rbxassetid` nur in den Asphalt-Dateien).
6. `LowVfxMode`, `DisableCameraShake` und `MuteAudio` am Client beachten.
7. Im Spiel testen: Positionen ueber Zeit messen, Foto aus 30 Studs, Konsole ohne Fehler, [[Rezept_Release_Gate]].

## Pruefung
Positionen (Y fuer Ducken oder Sprung) ueber Zeit gemessen, Foto, Console ohne Fehler (Stufe B).

## Verlinkte Skills
Skill `angriff-bauen`.

## Wenn es schiefgeht
Angriff wirkt wie aus dem Nichts: Auftakt fehlt oder ist unter 0,6 s.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[EnemyService]], [[BossService]], [[BossAnimController]], [[AttackFx]], [[Gegner_Uebersicht]], [[Bosse_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
