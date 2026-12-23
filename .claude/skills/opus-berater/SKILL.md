---
name: opus-berater
description: Wann und wie ein Opus-Agent (berater) kurz beraet: 15-Zeilen-Auftrag, max 40 Zeilen Antwort, hoechstens 3 je Paket, Protokoll in docs/qualitaet/modellplan.md. Benutzen vor Architektur-Entscheidungen und zum Gegenlesen fertiger Pakete.
---

# Opus-Berater
Einsatz: Architektur vor dem Bauen, Plan gegenlesen, Review eines fertigen Pakets, Entscheidung zwischen zwei Wegen. NIE Bauarbeit.
Auftragsvorlage (hoechstens 15 Zeilen): Frage | zu lesende Dateien (mit Zeilen) | Idee in 3 Saetzen | geltende Gesetze | "Antwort max 40 Zeilen: Empfehlung, 3 Risiken mit Zeile, was nicht beurteilt werden konnte".
Aufruf: Agent mit subagent_type "berater", model "opus". Hoechstens 3 je Paket. Jeden Rat im laufenden Spiel nachpruefen, er ist keine Tatsache.
Protokoll: Zeile in docs/qualitaet/modellplan.md (Datum, Paket, Modell, wofuer, Aufwand). Limit knapp: Spar-Modus (nur Sonnet und sucher), vorher melden.
