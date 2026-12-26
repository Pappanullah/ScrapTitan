# ERGEBNIS PAKET G (26.12.2026)

Bilder: 8 Symbolblaetter (je 1024x1024, 4x4), lokal in `eingang/spielzeug_symbole_g1..g8_*.png`, nicht im Commit. Die Bilder kamen vermischt an, Zuordnung nach Inhalt (Kampf, Beute, Roboter, Sozial, Sammlung, Welt, Ausruestung, Menue). Messskript `messen_paket_g.py`, Schneideskript `symbole_schneiden.py` (Beweis C), Kontaktbogen Navy und Weiss, Zoom (Beweis B).

| Messung (Beweis C) | Wert |
|---|---|
| Symbole je Blatt, nichts an Zellgrenzen oder Bildrand | 16 von 16 in allen 8 Blaettern (128), 0 Treffer auf Zellgrenzen, Rand mindestens 16 px |
| Fuellgrad (laengste Seite zu Zelle) | Beute 0,68 bis 0,76, Menue 0,63 bis 0,70, Kampf 0,70 bis 0,72, Roboter 0,69 bis 0,73, Sozial 0,66 bis 0,71, Sammlung 0,73 bis 0,86, Welt 0,65 bis 0,82, Ausruestung 0,71 bis 0,82 |
| Kontur navy (Abstand zu #141330, Mittel je Blatt) | Menue 15, Sozial 14, Welt 20, Roboter 21, Kampf 26, Sammlung 34, Ausruestung 44, Beute 59 |
| Saettigung im Mittel | Beute 0,66, Kampf 0,61, Menue 0,59, Ausruestung 0,52, Sozial 0,51, Sammlung 0,47, Welt 0,46, Roboter 0,37 |

**Verarbeitung:** `symbole_schneiden.py` schneidet alle 128 Symbole mit Alpha (256x256, Magenta zu Alpha) und setzt die Kontur auf Navy. Zoom auf Navy und Weiss: sauberer Rand, kein Magenta-Saum. Ergebnis lokal in `symbole/` (nicht im Commit).

**Urteil:** Satz bestanden (alle erkennbar, einheitlicher Stil, Zahnrad-Merkmal bei ca. 116 von 128). Mangel: Welt-Blatt mit Blitz statt Zahnrad, Roboter-Satz zu grau, Pfeile mit Verlauf, Lampe mit Lichtkegel.

## Pruefer-Rollen (je 5 Beschwerden)

**KIND**: Ich erkenne fast alles sofort; Faust ist dunkelrot, schaut boese; Taschenlampe leuchtet komisch; Pfeile sind bunt, gefaellt mir; Truhe ist toll. Wuerde ich morgen wiederkommen? Ja.

**NEULING**: Zwei Koepfe, heisst Freunde?; Info-Kreis mit i ist klar; Prize-Wheel unklar; Kralle und Bagger sehen aehnlich aus; Hourglass klar. Wuerde ich morgen wiederkommen? Ja.

**PROFI**: Konturfarbe uneinheitlich vor dem Schneiden; Detailgrad schwankt stark; Zahnrad-Merkmal fehlt bei 12; Roboter-Satz zu grau; Medaillen-Rest violett. Wuerde ich morgen wiederkommen? Nein, bis Kontur und Merkmal.

**NOERGLER**: Fuellgrad 0,71 statt 0,85; Saettigung 0,37 bei Robotern; Blitz statt Zahnrad bei 8 Symbolen; Pfeile mit Verlauf; Lichtkegel an der Lampe. Wuerde ich morgen wiederkommen? Ja, nach Skript.

**KUENSTLER**: Schneeflocke zu duenn; Gem-Kontur rot statt navy; Pfeile bunt unruhig; Truhe sehr gut; Palette gut. Wuerde ich morgen wiederkommen? Ja.

**UI-GESTALTER**: Pfeile muessen einfarbig sein; Mindestgroesse 56 px fuer Details; Merkmal Zahnrad ist klein, bei 32 px weg; Atlas pro Satz; Fragezeichen und Ausrufezeichen gut. Wuerde ich morgen wiederkommen? Ja, mit Atlas.

**SPIELDESIGNER**: Zu viele Symbole nur Deko; Kein Symbol fuer Titan oder Schrott-Ressource; Kein Symbol fuer Drohne in Menue; Info-Symbol doppelt belegt mit Fragezeichen; Seltenheit-Symbole fehlen (Paket D deckt ab). Wuerde ich morgen wiederkommen? Ja.

**LEISTUNGSMESSER**: 128 Einzelbilder zu viel; Atlas 8 mal 1024 px; Alpha-Kanal noetig; fps unberuehrt; Speicher je Atlas 4 MB. Wuerde ich morgen wiederkommen? Ja, mit Atlas.

**HACKER**: Kein Remote; Upload nur nach Freigabe; Lizenz offen; Bildreihenfolge vermischt; Kein Client-Vertrauen. Wuerde ich morgen wiederkommen? Ja.

**ELTERNTEIL**: Bombe fuer Kinder? Cartoon, ok; Fist wirkt aggressiv; Medaille und Pokal gut; Kein Alkohol oder Rauch; Info-Symbole klar. Wuerde ich morgen wiederkommen? Ja.

**TIKTOK-ZUSCHAUER**: Satz wirkt hochwertig und bunt; Zahnrad-Merkmal ist ein Wiedererkennungswert; Konfetti und Rad sind teilbar; Roboter-Satz am wenigsten bunt; Satz ist eigenstaendig, nicht kopiert. Wuerde ich morgen wiederkommen? Ja.

Neue Maengel: M-1147 bis M-1158 in `docs/qualitaet/maengelliste.md` (12 Stueck).
