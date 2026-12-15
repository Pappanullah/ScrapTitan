# Entscheidungen, die der Nutzer an Claude übergeben hat (15.12.2026)

Der Nutzer hat gesagt: „entscheide die offenen Fragen selbst“. Maßstab: alle Grenzen aus §10 bleiben (nichts kaufen, nichts veröffentlichen, keine Uploads ohne ausdrückliches Ja zu Anzahl und Kosten, keine Verkaufsartikel anlegen).

| Frage | Entscheidung | Grund |
|---|---|---|
| Etwa 40 eigene Symbole/Banner zu Roblox hochladen (kostenlos)? | **Nein, vorerst nicht.** Die Symbole bleiben im Code gezeichnet (`ShopIcons`). Upload erst, wenn der Nutzer ein Ja mit Anzahl nennt. | Ein Upload ist nach §10 und der Sicherheitsliste eine Veröffentlichung; „entscheide selbst“ ersetzt kein ausdrückliches Ja dazu. Das Spiel braucht sie für die Veröffentlichung nicht. |
| Figma oder Canva für Werbung? | **Figma** (dort liegt das Design-System). Vorschaubilder entstehen später aus echten Spielbildern vom Handy des Nutzers. | Ein Werkzeug, eine Farbwelt; Canva-Vorlagen liegen schon in `docs/marketing`. |
| Game Pässe und Zufalls-Pässe (`DoubleLuck`, „Server 2× Luck“)? | **Beim Start aus** (`id = 0` bleibt). Erst anschalten, wenn die Chancen im Spiel sichtbar stehen. | Roblox verlangt Chancen-Angaben bei Zufalls-Käufen; Kinder-Fairness vor Umsatz. |
| Starterpaket (79 Robux)? | **Bleibt als einziger fertig gebauter Kauf**, braucht aber die Produkt-ID, die nur der Nutzer im Creator Hub anlegen kann. | Claude legt keine echten Verkaufsartikel an. |
| Berechtigung `Bash(powershell *)` verengen? | **Nicht von Claude geändert**, Vorschlag bleibt in `phase-10.md`. | Berechtigungen ändert nur der Nutzer. |
| Titan-Größe MK-IV/MK-V noch größer? | **Nein**, bleibt 1,8× und 2,0×. | MK-V ist schon 82 Studs breit; größer würde Teile außer Reichweite schieben (Krone schon nur per Sprung erreichbar). |
| Tasche-Stufen / Balance | **Entschieden und gebaut** (Tasche endet bei Stufe 7). Spawn-Gewichte und Geld-Faktoren bleiben, bis Messdaten da sind. | Ohne Spielerdaten wäre jede Änderung geraten. |
| Aufnahme-Meldung über den Füßen | **Entschieden und gebaut** (oben unter dem Titan-Balken). | siehe `phase-10.md`. |

Was nur der Nutzer tun kann, steht in `docs/LAUNCH_CHECKLIST.md`, Abschnitt B.
