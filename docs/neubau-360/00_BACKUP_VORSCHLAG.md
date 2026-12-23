# Vorschlag: Sicherung der 270 Referenzbilder (nichts davon ist ausgefuehrt)

Stand 23.12.2026. Die Bilder liegen NUR in `docs\ui-neubau\04_ergebnisse\roh\musterspiel` (69 MB, per .gitignore nicht in Git) und nur auf Laufwerk C:. Geht der Rechner kaputt oder wird der Ordner versehentlich geleert, sind sie weg. In Git sind nur die Katalogtexte und die Kontaktboegen (Mini-Ansichten).

## So sicherst Du sie (4 Schritte, ca. 1 Minute)
1. Oeffne den Windows-Explorer und gehe nach `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\04_ergebnisse\roh`.
2. Rechtsklick auf den Ordner `musterspiel`, dann `Senden an`, dann `ZIP-komprimierter Ordner`.
3. Verschiebe die neue Datei `musterspiel.zip` auf ein anderes Laufwerk (USB-Stick, zweite Platte) oder in Deinen Cloud-Ordner (OneDrive, Google Drive).
4. Erkennbar, dass es klappt: die ZIP-Datei ist etwa 60 bis 70 MB gross und laesst sich oeffnen.

Ich fuehre das nicht aus. Sag `Backup gemacht` oder `Backup Ja`, wenn ich es per Skript auf ein Laufwerk Deiner Wahl legen soll.

## Erledigt am 23.12.2026
Sicherung gemacht (mit Ja des Nutzers): `G:\Meine Ablage\ScrapTitan_Backup\musterspiel_2026-12-23.zip` (Google-Drive-Laufwerk G:, 70.937 KB, 270 Dateien, Pruefsumme gleich, ZIP-Test ohne Fehler).

## Zweite Sicherung am 23.12.2026 (nach Etappe B)
Zusaetzlich neben die erste gelegt (die erste bleibt unveraendert): `G:\Meine Ablage\ScrapTitan_Backup\musterspiel_2026-12-23_285Bilder.zip` (66.489 KB, 285 Dateien, SHA1 der Kopie gleich der Quelle, ZIP-Test ohne Fehler).
