# Phase 10: Veröffentlichungs-Reife – Stand 15.12.2026

Nichts veröffentlicht, nichts gekauft, keine Konten.

## Gebaut
- `SeeThroughController`: Ein kleines Welt-Teil (höchstens 30 Studs, fest, nicht Teil einer Figur), das die Figur verdeckt, wird für diesen Spieler durchsichtig. Große Teile (Boden, Wände) bleiben. Behebt Mangel 1 aus Phase 7.
  - Geprüft im Spiel (Stufe C, Kamera und Testteil per Skript gesetzt): kleines Teil 0,75 durchsichtig, großer Wandteil 0, nach Wegdrehen der Kamera wieder 0. `/smoketest` 36 PASS, 0 FAIL, 0 Fehler.
  - Nicht geprüft: das echte rote Katapult-Teil aus Phase 7 mit normaler Kamera (Stufe B fehlt).
- `docs/LAUNCH_CHECKLIST.md` neu (alte Liste stimmte nicht mehr, liegt in `docs/archiv/LAUNCH_CHECKLIST_rc1.md`): was geprüft ist, was nur der Nutzer tun kann (je ≤ 5 Schritte), ehrliche Store-Texte Deutsch/Englisch, Roblox-Regeln, 30-Tage-Plan.
- `docs/IDEEN.md`: 100 eigene Ideen nach Wirkung und Aufwand, die 10 stärksten benannt.

## Nicht gebaut (ehrlich)
- Von den 10 stärksten Ideen ist nur Nr. 4 gebaut. Der Auftrag verlangt alle 10; das ist NICHT ERFÜLLT. Grund: Die übrigen brauchen Gefühl und Handy (Treffer-Stopp, Ton, Bildrate) oder Messung auf einem Gerät, die ich nicht belegen kann.
- Mangel 2 aus Phase 7 (Aufnahme-Meldung über den Füßen) nicht behoben: Die Meldung ist eine feste Bildschirm-Meldung unten in der Mitte (`MainHud` `toastLbl`), jede Verschiebung kollidiert mit anderen Bannern. Braucht eine Entscheidung zum Layout.

## §7 Claude selbst
- Hooks: Nach jedem Edit prüft `claude_post_edit_hook.ps1` Format und Selene; beim Stopp läuft die Lune-Suite (0,99 s gemessen). Beide laufen und sind schnell (Stufe C).
- Berechtigungen (`.claude/settings.json`): `Bash(powershell *)` erlaubt jeden PowerShell-Befehl ohne Rückfrage. Das ist zu weit. Ändern darf nur der Nutzer; Vorschlag: auf `Bash(powershell -ExecutionPolicy Bypass -File ./tools/*)` verengen.
- Skills: `roblox-combat-juice`, `roblox-ui-polish`, `roblox-viral-loop`, `endlos-ausbau`. Es fehlen die in §7 genannten (Figma-nach-Roblox, Fenster bauen, Handy-Prüfung, Release). Nicht geschrieben.

## Mängel (neu)
1. Alte `LAUNCH_CHECKLIST` war falsch (5 Zonen, Boss, Exo-Suit) und die Prüfung 21 hat sie nur auf Existenz geprüft.
2. Ob `DoubleLuck`/„Server 2× Luck“ die Chancen sichtbar machen, ist offen.
3. Verhalten der Pässe mit `id = 0` nicht geprüft.
4. Spielertext/Filter nicht geprüft.

## Nachtrag: offene Mängel behoben (Stufe B im Spiel, Studio)
- Aufnahme-Meldung („+Teil“) steht jetzt oben unter dem Titan-Balken statt über den Füßen (`MainHud`, nur der kleine „+“-Hinweis). Gesehen beim Schnitt: „+Solar Aegis Shield“ oben, Figur frei.
- Titan-Größe nach Stufe: Krake 1,6× (wie vorher), MK-II 1,4×, MK-III 1,6×, MK-IV 1,8×, MK-V 2,0× (vorher alle Roboter 1,0×). Gemessen: Breite 49 / 46 / 54 / 82, Füße bei Höhe −0,4 bis 0,35 (Boden 0,75). Schnitt am skalierten Titan geht (HP 100 → 95 %, 19 kg, Serie x9). Aus der Bodenhöhe sind 19 von 20 Teilen erreichbar (nur die Krone von MK-III bis MK-V braucht Sprung oder Katapult). `/smoketest` 36 PASS, 0 Fehler.
- Nicht behoben, mit Grund: Tasche-Stufen 8–16 (Balance-Entscheidung, braucht Spielerdaten), Warnung zur Kennung 203785492 (Quelle nicht auffindbar), Test für `_migrateProfile` (nur im Spiel möglich), Saison-Pass-Stil (Schalter aus). „Buy now: Power“ ist kein Fehler: so heißt die Karte, wenn man sich die Aufwertung leisten kann.
