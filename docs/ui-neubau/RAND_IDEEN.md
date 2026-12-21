# Was an unserem Vorgehen fehlt (Stand 20.12.2026)

1. **Tausch-Fenster:** `FeatureFlags.TRADE = false` ist Absicht. Meine Frage aus Runde 17 war falsch gestellt und ist hinfaellig.
2. **Fehlende Fenster, Reihenfolge:** zuerst Kaufbestaetigung (jeder Kauf, schuetzt vor Fehlklick, Geld-Risiko), dann Offline-Verdienst (Grund, morgen wiederzukommen, klein), dann Tod/Sieg (Spielgefuehl), dann Ladebildschirm (erster Eindruck, haengt am Vorladen), Glueckrad erst mit Quoten-Anzeige (Roblox-Regel fuer Zufallskaeufe), Update-Log zuletzt.
3. **Animation mit Bildern:** Wippen und Druck-Federn bleiben Code (UIScale, billiger). Bilder lohnen bei Glanz-Streifen auf Seltenheits-Rahmen: ein Streifen-Bild, das ueber den Rahmen laeuft.
4. **Seltenheits-Rahmen:** schon da (Gewoehnlich, Selten, Episch, Legendaer, Mythisch, Geheim = sechs Stufen). Es fehlt nur der Einbau in Buch und Werkstatt.
5. **Ton-Satz:** `UiKit` bekommt nach dem Umbau drei Haken (Klick, Kauf, Fehler) auf `AsphaltAudioAssets`. Ton selbst fuellst Du spaeter.
6. **Speicher am Handy:** 13,1 MB Download, im schlimmsten Fall 60 MB Bildspeicher, realistisch 3 bis 8 MB je Fenster (siehe VOR_DEM_HOCHLADEN.md).
7. **Vorladen:** Ohne `ContentProvider:PreloadAsync` auf die Fensterbilder poppen Knoepfe beim ersten Oeffnen auf. Kommt in den Umbau (Start-Leiste und Shop zuerst).
8. **Hover zaehlt nur am PC:** am Handy gibt es kein Hover. Die 17 fehlenden Hover-Bilder sind deshalb nicht dringend.
9. **Text auf Bildknoepfen:** die Bilder haben keine Schrift (gut fuer Deutsch und Englisch), die Schrift liegt als Text darueber und braucht Kontrast: weiss mit dunkler Kontur wie heute.
10. **Zeichen im Bild:** fuenf Symbole tragen ein ?, i oder !. Das widerspricht Deiner Regel. Entscheidung von Dir noetig (Prompts in NACHBESSERUNG_01.md, Teil C).

## Ideen vom 21.12.2026 (Phase E)
1. Bildtest-Skript: jede UiKit-Kennung einmal im Spiel instanziieren und Fehlendes melden (die Konsolen-Warnung zeigt es heute nur bei Benutzung).
2. Farbenblind-Modus fuer Seltenheit: Form oder Muster statt nur Farbe.
3. UI-Groesse in den Einstellungen fuer kleine Handys.
4. Gamepad-Auswahlreihenfolge in jedem neuen Fenster pruefen.
5. Fenster hüpfen beim Oeffnen leicht und klingen kurz, aber nicht bei LowVfxMode oder MuteAudio.
6. Skeleton-Lader statt leerer Karten, solange Daten kommen.
7. NEU-Plakette auf Karten mit ungesehenem Inhalt (Bild kommt aus NACHBESSERUNG_02 B, ohne Text).
8. Ein-Knopf-Modus fuer ganz kleine Kinder: eine grosse Hauptaktion.
9. Pruefliste "10-Jaehriger am billigen Handy" je Fenster.
10. Speicher-Waechter: Szenenbilder (Ladebildschirme, Hintergruende) entladen, wenn das Fenster lange zu ist.

- Geldsenke fuer Reiche (21.12.): nach der letzten Shop-Stufe unendliche „Prestige-Stufen“ mit steigendem Preis, nur Anzeige im Shop, Wirkung ueber vorhandene Felder (Entwurf, braucht Balance-Rechnung).
