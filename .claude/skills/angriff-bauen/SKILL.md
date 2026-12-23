---
name: angriff-bauen
description: Vorlage fuer Gegner- und Boss-Angriffe: Auftakt am Koerper, sichtbares Geschoss oder Schlag, Erholung, Ausweichfenster, Ton, Test. Baut auf AttackFx, EnemyService und BossAnimController auf.
---

# Angriff bauen
Pflicht je Angriff:
1. Auftakt (windup, 0.6 bis 1.2 s): Koerper duckt sich/lehnt zurueck/zittert (AttackFx.windupOffset), Warnkreis NUR als Hinweis unter einem echten Angriff.
2. Wirkung sichtbar: Geschoss (AttackFx.projectile, Wurfbogen, landet am Ende des Auftakts) oder Schlag/Sprung mit AttackFx.burst am Einschlagpunkt.
3. Erholung (0.6 bis 1.6 s) = Zeit zum Schneiden; Ausweichfenster = ganzer Auftakt, Schaden nur wenn Spieler beim Einschlag im Radius.
4. Schaden nur auf dem Server (EnemyService._hurt / Boss _hurt), mit Schonzeit; Client darf nichts bestimmen.
5. Ton: Auftakt-Knurren, Einschlag-Schlag, hoechstens 2 Toene/s; ueber die vorhandenen Audio-Assets, nie neue rbxassetid ausser in den Asphalt-Dateien.
6. Barrierefreiheit: LowVfxMode, DisableCameraShake, MuteAudio am Client beachten.
7. Test im Spiel: Positionen ueber Zeit messen (Y fuer Duck/Sprung), Foto aus 30 Studs, Console ohne Fehler, Gate gruen.
Mindestens 3 Angriffe je Gegnertyp (Mangel M-0518).
