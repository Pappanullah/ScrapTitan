# SCRAP TITAN – Veröffentlichungs-Checkliste (Stand 18.12.2026, Version 1.0.0-rc1)

Die alte Liste (mit 5 Zonen, Bosskampf, Exo-Suit) stimmte nicht mehr mit dem Spiel überein und liegt in `docs/archiv/LAUNCH_CHECKLIST_rc1.md`. Alle Zahlen stehen in `docs/ZAHLEN.md`. Nichts hier wurde veröffentlicht oder gekauft.

## A. Was Claude geprüft hat (Beweisstufe in Klammern)
- [x] Alle Lune-Prüfungen und Release-Gate grün (C, lokal)
- [x] `/smoketest` in Studio: 36 PASS, 0 FAIL (B)
- [x] Spiel startet, keine Fehler in der Konsole, Kernschleife Schneiden → Teile → Verkaufen läuft (B, Phase 7)
- [x] Server-Schnittstellen mit Fehlpaketen angegriffen: 0 Fehler, kein Geld-Trick gefunden (B/C, Phase 9)
- [x] Schrift mindestens 14 Pixel in allen Fenstern, Knöpfe mindestens 48 Pixel (C, Phase 6)
- [x] Spielstand-Schema `SCHEMA_VERSION = 6`, Lade-Code füllt fehlende Felder auf (D)
- [ ] Handy-Bildrate, Wärme, Akku (nur du: Stufe A)
- [ ] Ton und Musik anhören (nur du)
- [ ] Zwei echte Spieler gleichzeitig (nur du)
- [ ] Echter Neustart mit echtem Datenspeicher nach dem Veröffentlichen (nur du)

## B. Was nur du tun kannst (jeweils höchstens 5 Schritte)
1. **Altersangabe ausfüllen:** Creator Hub → dein Spiel → Einstellungen → „Altersfreigabe“ → Fragebogen ehrlich beantworten (Gewalt: Roboter-Zerlegen, Cartoon; keine Chats außerhalb Roblox; keine Echtgeld-Zufallsartikel). Fertig melden.
2. **Datenspeicher-Zugriff:** Creator Hub → Einstellungen → Sicherheit → „API-Dienste in Studio aktivieren“ (nur für Studio-Tests; im veröffentlichten Spiel ist er immer an).
3. **Starterpaket (optional, einziger fertig gebauter Kauf):** Creator Hub → Monetarisierung → Entwicklerprodukte → neu „Starterpaket“, Preis 79 Robux → die Zahl (ID) an Claude schicken. Ohne ID zeigt das Spiel das Angebot nur als „DEV PREVIEW“.
4. **Game Pässe (Entscheidung von Claude: beim Start aus lassen, siehe `docs/andere-liga/entscheidungen.md`):** `VIP`, `DoubleCarrySpeed`, `AutoMagnet`, `DoubleLuck` stehen mit `id = 0` in `src/shared/config/Monetization.luau`. Ohne ID sind sie im Shop unsichtbar und lösen nie einen Kauf-Dialog aus (Code gelesen, Stufe D: `ShopWindow`, `MonetizationService`). Das Starterpaket wird ohne ID außerhalb von Studio nicht angeboten.
5. **Veröffentlichen:** Studio → Datei → „Auf Roblox veröffentlichen“ → zuerst **privat/nur Freunde**, 1 Tag testen, dann öffentlich.

## C. Store-Texte (ehrlich, nur was im Spiel ist)
**Deutsch**
- Titel: SCRAP TITAN
- Kurz: Zerlege riesige Schrott-Titanen, sammle die Teile, verkaufe sie und rüste dein Werkzeug auf. Je seltener der Titan, desto mehr Geld!
- Du kannst: Titanen und Zonen-Gegner zerschneiden (E), Bosse besiegen, Beute tragen, verkaufen, Werkzeug/Tasche/Ausrüstung aufwerten, 10 Zonen erkunden, Begleiter & Stile freischalten, jeden Tag ein Geschenk holen.
- Steuerung: E schneiden · B Shop · N Menü

**English**
- Title: SCRAP TITAN
- Short: Cut up giant scrap Titans, collect the parts, sell them and upgrade your cutter. The rarer the Titan, the more cash!
- You can: cut up Titans and zone enemies (E), defeat bosses, carry loot, sell, upgrade cutter/bag/gear, explore 10 zones, unlock companions & styles, claim a gift every day.
- Controls: E cut · B shop · N menu

Nicht in die Texte schreiben (im Spiel abgeschaltet): Handel, Saison-Pass, Gadgets, Welt-Ereignisse, Dock-Verteidigung, Server-Kopfgeld.

## D. Regeln von Roblox, die du kennen musst
- **Zufalls-Kaufartikel:** Wer Zufall mit Robux verkauft, muss die Chancen zeigen. Die Kisten-Wette wurde gelöscht. `DoubleLuck` und „Server 2× Luck“ erhöhen Zufalls-Fallchancen (Titan-Kerne, Mutationen): **vor dem Freischalten prüfen, dass die Chancen im Spiel sichtbar stehen** (offen, nicht geprüft).
- **Kinder:** keine Druck-Zähler, kein „nur heute“, keine Angebote, die Geld ausgeben, bevor etwas bestätigt ist.
- **Nur eigene Inhalte:** alle Modelle und Klänge sind eigen oder aus freien Paketen (Kenney, CC0).
- **Texte von Spielern:** Es gibt keinen freien Chat im Spiel. Geprüft (Code, Stufe D): Spieler tippen nirgends eigenen Text, der anderen angezeigt wird; Team-Meldungen zeigen nur den Roblox-DisplayName, der schon gefiltert ist. Einlösecodes werden nur geprüft, nicht angezeigt.

## E. Die ersten 30 Tage (Plan, nicht gemessen)
| Tage | Ziel | Messen |
|---|---|---|
| 1–3 | Nur Freunde, 5–10 Spieler | Wer springt in den ersten 60 s ab? Ruckelt es? |
| 4–7 | Größten Absprung-Punkt beheben, Update 1 | Join → erster Schnitt → erster Verkauf → erste Aufwertung → Tag 2 |
| 8–14 | Öffentlich, Vorschaubild A/B testen (je 7 Tage, mind. 1000 Zeigen) | Klickrate, Tag-1-Rückkehr |
| 15–21 | Titan-Vielfalt (eigene Körper für MK-II bis MK-V) | Spielzeit je Besuch |
| 22–30 | Erstes Event (z. B. Wochenend-Gold-Titan) | Tag-7-Rückkehr, Freunde eingeladen |
Ziel-Zahlen sind Orientierung, keine Zusage: Tag-1-Rückkehr ≥ 20 %, Spielzeit ≥ 10 Minuten.

## F. Bekannte Mängel zum Veröffentlichen (ungeschönt)
Siehe `docs/andere-liga/phase-7.md`, `phase-8.md`, `phase-9.md`. Wichtigste: vier Titan-Klassen sehen gleich gebaut aus, Meldungen decken die Figur teilweise ab, Handy-Leistung unbekannt, unklare Warnung zur Kennung 203785492.
