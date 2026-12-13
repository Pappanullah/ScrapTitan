# Katalog 04: Knöpfe (Kürzel KN)
Ja = erfüllt, Nein = Mangel. Gilt für jeden einzelnen Knopf in HUD, Fenstern und Welt. Maße per Skript messen und als Tabelle ins Protokoll.


## Größe und Lage
- KN-01 Ist jeder Knopf in 844×390 mindestens 48×48 Pixel groß?
- KN-02 Ist jeder auch in 667×375 mindestens 48×48 Pixel groß?
- KN-03 Haben benachbarte Knöpfe mindestens 8 Pixel Abstand?
- KN-04 Ist die Trefferfläche mindestens so groß wie die sichtbare Fläche?
- KN-05 Ist keine unsichtbare Trefferfläche über etwas anderem?
- KN-06 Ist kein Knopf von einem anderen Element verdeckt?
- KN-07 Liegt kein Knopf halb außerhalb des Schirms oder Fensters?
- KN-08 Ist der Hauptknopf je Fenster der größte?
- KN-09 Liegt ein gefährlicher Knopf nicht direkt neben dem häufigsten?
- KN-10 Ist der Schließen-Knopf in jedem Fenster an derselben Stelle?

## Zustände
- KN-11 Gibt es einen sichtbaren Zustand „normal“?
- KN-12 Gibt es „gedrückt“?
- KN-13 Gibt es „gesperrt“?
- KN-14 Gibt es „nicht leistbar“, unterscheidbar von „gesperrt“?
- KN-15 Gibt es „gekauft/besessen“?
- KN-16 Gibt es „ausgerüstet/aktiv“, unterscheidbar von „besessen“?
- KN-17 Gibt es „neu“?
- KN-18 Gibt es „wartet“ (nach dem Druck, bevor der Server antwortet)?
- KN-19 Gibt es „Abklingzeit“ mit sichtbarem Ablauf?
- KN-20 Ist „abholbar“ auffälliger als alles andere im Fenster?
- KN-21 Sieht man am PC beim Darüberfahren eine Veränderung?
- KN-22 Sind Zustände nicht nur durch Farbe unterscheidbar?

## Reaktion
- KN-23 Bewegt sich jeder Knopf in unter 0,1 Sekunden nach dem Druck?
- KN-24 Gibt jeder Druck einen Ton?
- KN-25 Gibt auch ein abgelehnter Druck Bild und Ton?
- KN-26 Folgt auf jeden Druck ein sichtbares Ergebnis oder eine Erklärung?
- KN-27 Federt der Knopf nach dem Loslassen zurück, ohne zu hängen?
- KN-28 Löst Wischen über den Knopf nichts aus?
- KN-29 Kann man den Druck abbrechen, indem man wegzieht?

## Text
- KN-30 Hat jeder Knopf höchstens drei Wörter?
- KN-31 Ist kein Wort abgeschnitten?
- KN-32 Ist kein Wort unter 14 Pixel Höhe skaliert?
- KN-33 Sagt der Knopf, was passiert (Verb oder Preis), nicht „OK“?
- KN-34 Passt der längste deutsche Text?
- KN-35 Passt der längste englische Text?
- KN-36 Steht der Preis immer am selben Platz?
- KN-37 Stimmt der angezeigte Preis mit dem abgezogenen überein?

## Gesperrt und nicht leistbar
- KN-38 Sagt ein gesperrter Knopf, was fehlt?
- KN-39 Sagt er, wie viel davon fehlt?
- KN-40 Sagt ein zu teurer Knopf, wie viel Geld fehlt, oder zeigt er den Fortschritt dorthin?
- KN-41 Reagiert ein gesperrter Knopf beim Antippen mit Erklärung?
- KN-42 Wird aus „nicht leistbar“ sofort „kaufbar“, wenn das Geld reicht, auch bei offenem Fenster?

## Missbrauch
- KN-43 Löst schnelles Doppeltippen nie einen doppelten Kauf aus?
- KN-44 Löst 10× Drücken in 2 Sekunden nie doppelte Belohnung aus?
- KN-45 Löst Drücken während des Schließens nichts Unerwartetes aus?
- KN-46 Löst Drücken direkt beim Öffnen keinen versehentlichen Kauf aus?
- KN-47 Bleibt der Knopf nach einer Serverablehnung benutzbar?
- KN-48 Bleibt er nach Tod und Wiedereinstieg benutzbar?
- KN-49 Gibt es keinen Knopf, der nichts tut?
- KN-50 Gibt es keinen Knopf, der ein leeres Fenster öffnet?
- KN-51 Gibt es keine zwei Knöpfe mit derselben Funktion nebeneinander?
- KN-52 Braucht ein unumkehrbarer Vorgang eine Bestätigung?
- KN-53 Braucht ein harmloser Vorgang keine Bestätigung?

## Eingabearten
- KN-54 Funktioniert jeder Knopf mit der Maus?
- KN-55 Funktioniert jeder mit Berührung?
- KN-56 Funktioniert jeder mit Gamepad (auswählbar, Auswahl sichtbar)?
- KN-57 Hat jede Hauptaktion eine Taste am PC, und steht sie dran?
- KN-58 Sind Tastenhinweise am Handy ausgeblendet?
- KN-59 Löst keine Taste beim Schreiben im Chat eine Aktion aus?
- KN-60 Kommt nach dem Drücken im Fenster keine Bewegung der Figur zustande?
- KN-61 Sind Welt-Aktionsknöpfe (Nähe-Aufforderungen) groß und eindeutig?
- KN-62 Überlagern sich nie zwei Nähe-Aufforderungen?
