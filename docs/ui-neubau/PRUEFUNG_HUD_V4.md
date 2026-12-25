# PRUEFUNG HUD V4 (Handy, Runde 1 und 2, Stand 2026-12-25)

Gepruefte Bilder: `hud_v4_runde1_varianten_uebersicht.jpg` (9 Entwuerfe), `hud_v4_runde2_uebersicht.jpg`,
Figma Seite "Bildschirme v4" (59:2), Rahmen "HUD v4 <Bildschirm> <Variante>" und "HUD v4b <Bildschirm>".
Hintergrund: eigene saubere Studio-Fotos ohne altes HUD (`docs/neubau-360/fotos/hud_szene_*_sauber.jpg`, Studio Play,
HUD aus, nur Test-Speicher, nichts gespeichert, Spiel danach gestoppt). Kein Geraete-Simulator: Aussehen = B.

## Wahl der Variante nach Checkliste

| Variante | Jury (Paare gleich oder besser) | Material | Lesbarkeit auf Foto | Wahl |
|---|---|---|---|---|
| V1 Gummi | gut | satte Farben, wenig Form | gut | Knoepfe |
| V2 Glas | schwaecher auf hellem Grund | Glow schoen, Tafeln duenn | mittel | nur Leistenfuellung, Hervorhebung |
| V3 Metall | beste | Messing, Nieten, Riffelblech, Kupfer | sehr gut | Tafeln, Plaketten, Rundknopf-Ringe |

Gewaehlt: Mix aus V1 (Knoepfe) und V3 (Tafeln) = "HUD v4b". Begruendung und Messwerte: MATERIAL_V4.md.

## Jury (Rolle 12, 6 Paare, Referenz gegen eigenen Entwurf)

Paare: 1 Hafen gesamt (Ref 004), 2 Kampf gesamt (Ref 003), 3 Erkunden gesamt (Ref 015), 4 Ausschnitt oben links (004),
5 Ausschnitt unten rechts (003 gegen Hafen), 6 obere Haelfte (015 gegen Kampf Gummi). Zufallsreihenfolge (Seed 20261225),
Schluessel erst nach dem Urteil gelesen.

| Paar | Urteil vor Schluessel | Begruendung |
|---|---|---|
| 1 | eigener Entwurf teurer | Messing und dicke Konturen, Referenz flacher, aber dichter |
| 2 | Referenz teurer | Referenz dichter, viele kleine Elemente, einheitliches Gefuehl, unser Kampf-HUD hatte 14 Elemente |
| 3 | eigener Entwurf teurer | Referenzausschnitt fast leer |
| 4 | eigener Entwurf teurer | Material und Schrift groesser, Referenz klein und flach |
| 5 | eigener Entwurf teurer | Referenz flaches Feld mit dunkler Leiste |
| 6 | eigener Entwurf teurer | Referenz einfarbiger Hintergrund mit wenigen Knoepfen |

Ergebnis: 5 von 6 mindestens gleich hochwertig (Ziel 4 von 6 erreicht). Einschraenkung (ehrlich): Die Ausschnitte sind am Inhalt
(Spielwelt, Schriftzuege) erkennbar, der Test ist daher nur halb blind. Beweisstufe B. Schluesseldatei sagte: alle Urteile
stimmten mit der Zuordnung ueberein. Paar 2 fuehrte zu Mangel M-0873 (Dichte im Kampf), behoben.

## Rollen (je 5 Beschwerden, Bezug Bild oder Messwert)

KIND (10 J., 30 s): 1 Hauptknopf SCHNITT sofort sichtbar (84 px, Ring, Glow), gut. 2 Geschenk-Punkt "2" lockt, aber keine Erklaerung (M-0875).
3 Zwei gleiche Fahnen-Symbole verwirren (M-0874, behoben). 4 Kombo-Schrift gross und gelb, macht Spass. 5 Boss-Leiste lang und rot, klar.
Wuerde ich morgen wiederkommen? Ja, wegen Farben und Knopf, solange SCHNITT etwas Grosses bewirkt.

NEULING: 1 Rundknoepfe rechts ohne Text, Bedeutung nur am Bild (Shop-Korb, Karte, Geschenk) lesbar. 2 Beutelleiste 62/230 verstehe ich mit Sack-Symbol (M-0865).
3 Zonen-Plakette SCHROTTWIESE sagt wo ich bin. 4 SUCHE SCHROTT sagt was ich tun soll. 5 Kacheln unten mit Namen.
Wiederkommen: Ja.

PROFI: 1 WERKSTATT-Label fast beruehrend (M-0870). 2 Aufgaben-Plakette und Ziel-Plakette beide oben, Gewicht unklar. 3 Faehigkeitsspalte im Kampf nah am Hauptknopf (ok, 12 px).
4 Keine Cooldown-Anzeige auf den Faehigkeiten (Beschwerde, Phase 4). 5 Kein Fortschrittswert am Ring (nur Bogen).
Wiederkommen: Ja, wenn Cooldowns und Zahlen folgen.

NOERGLER: 1 Herz leer fast unsichtbar (M-0867, behoben). 2 Messingrahmen mit Nieten wirkt je nach Hintergrund unruhig.
3 Rinne der Leisten war Navy (M-0877, behoben). 4 Fahnenschwanz-Kerbe ist ein dunkler Rhombus, kein echter Ausschnitt.
5 Kleine Texte (14 px) in Leisten haben Doppelkontur, ok.
Wiederkommen: Ja.

KUENSTLER: 1 Beutel wie Glocke (M-0865, behoben). 2 Symbole einheitliches Gewicht, ok. 3 Messing und Gummi gemischt, passt zum Leitmotiv.
4 Texturen kaum sichtbar bei 750 px (Punkte, Schraffur bei 0,45 Deckkraft), wirken erst beim Zoomen. 5 Zahnrad hinter dem Hauptknopf gibt Silhouette.
Wiederkommen: Ja.

UI-GESTALTER: 1 Boss-Plakette ueberdeckte Geld (M-0866, behoben). 2 Formen noch zu rund (M-0868, M-0881). 3 Abstaende mindestens 12 px im Stapel (nachgemessen, behoben).
4 Lesbarkeitsverlauf oben ok. 5 Leitfarbe pro Bildschirm: Hafen Orange, Kampf Rot, Erkunden Gruen/Orange, aber zusaetzlich Cyan, Lila, Rosa als Akzente (mehr als ein Akzent).
Wiederkommen: Ja, Farbdisziplin Runde 3.

SPIELDESIGNER: 1 Hauptaktion im Daumenbereich unten rechts, ok. 2 Kampf hatte 14 Elemente (M-0873, behoben). 3 Kein Hinweis auf naechstes Ziel nach Boss.
4 Aufgaben-Fahne nicht ausklappbar im Entwurf (Phase 4). 5 Ring-Fortschritt ohne Bezug (wofuer 72 Prozent?).
Wiederkommen: Ja.

LEISTUNGSMESSER: 1 Hafen 170 Knoten, 75 Verlaeufe (M-0879). 2 Kampf 125/51, Erkunden 122/59. 3 Texturen als Kacheln: je Plakette 2 Bildebenen.
4 BACKGROUND_BLUR in Glas nicht in Roblox nachbaubar, Glas auf Leisten beschraenken. 5 Effekt-Glow DROP_SHADOW als Bild vorrendern.
Wiederkommen: nicht anwendbar, Messung C.

HACKER: 1 Faehigkeitsknoepfe Edelstein, Blitz, Funke brauchen Server-Pruefung (M-0880). 2 Geschenk braucht Rate-Limit, Lebend-Pruefung.
3 SCHNITT ist bereits Remote, aber Cooldown nur Client sichtbar (Server muss gelten). 4 Kein neuer ProximityPrompt. 5 Keine Preise im Client.
Wiederkommen: nicht anwendbar.

ELTERNTEIL: 1 Kein Kaufdruck im HUD, gut. 2 Geschenk-Merkpunkt ohne Zahlungshinweis (M-0875). 3 Geld-Pille $24B ohne Echtgeld-Bezug.
4 Keine Glyphen, Symbole gezeichnet. 5 Aufgabe zeigt Fortschritt ohne Zeitdruck.
Wiederkommen: Ja.

TIKTOK-ZUSCHAUER: 1 Muenzstapel faellt nicht auf (M-0876). 2 Boss-Leiste mit Totenkopf und Kombo-Zahl teilbar. 3 Hauptknopf mit Zahnrad und goldenem Ring ist ein Blickfang.
4 Hafen-HUD oben viel Messing, wirkt wertig. 5 Kein Wow-Moment im Statischen (Bewegung folgt in BEWEGUNG).
Wiederkommen: Ja.

JURY: siehe oben.

## Neue Maengel dieser Runde

M-0865 bis M-0881 (17 Stueck), 10 behoben, 7 offen (M-0870, M-0875, M-0876, M-0878, M-0879, M-0880, M-0881 sind
Einbau- oder Runde-3-Punkte). Siehe `docs/qualitaet/maengelliste.md`.
