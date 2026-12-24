---
type: roblox
status: aktuell
beweisstufe: D
bereich: roblox
tags: [roblox, roblox/hoch]
aliases: []
quelle: Roblox-Werkzeug get_best_practices (Stand 2026-12-15) und Roblox-Dokumentation; https://create.roblox.com/docs/production/monetization/paid-random-items.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-01-15
---

# Roblox_Paid_Random_Items

TL;DR: Bezahlte Zufalls-Gegenstaende (Eier, Kisten, Drehungen, Gluecks-Booster) sind reguliert: `ArePaidRandomItemsRestricted` pruefen, Alternative anbieten, Wahrscheinlichkeiten vor dem Kauf zeigen.

## Was es ist
Bezahlte Zufalls-Gegenstaende (Eier, Kisten, Drehungen, Gluecks-Booster) sind reguliert: `ArePaidRandomItemsRestricted` pruefen, Alternative anbieten, Wahrscheinlichkeiten vor dem Kauf zeigen.

## APIs
PolicyService:GetPolicyInfoForPlayerAsync(), MarketplaceService:PromptProductPurchase(), MarketplaceService:PromptGamePassPurchase()

## Ersetzt (aelterer Weg)
Bezahlte Eier ohne PolicyService-Pruefung, Seltenheitsstufen ohne Prozentangabe, feste Laenderlisten, Handel ohne `IsPaidItemTradingAllowed`.

## Leitlinie von Roblox (zusammengefasst)
Vor Anzeige oder Verkauf `GetPolicyInfoForPlayerAsync` in `pcall`; bei eingeschraenkt ausblenden oder direkten Kauf anbieten und serverseitig durchsetzen; Handel nur wenn erlaubt; vor dem Kauf alle Ausgaenge mit Prozent zeigen (Summe 100). Im Player Emulator testen und im Reifegrad-Fragebogen angeben.

Doku: https://create.roblox.com/docs/production/monetization/paid-random-items.md

## Stand in SCRAP TITAN
- `MonetizationService` ruft `PolicyService:GetPolicyInfoForPlayerAsync` auf und merkt sich `arePaidRandomItemsRestricted`; `PlayerDataService` setzt den sicheren Standard `true`, bis die Antwort kommt (Stufe D).
- Ob alle bezahlten Zufallsprodukte die Einschraenkung auch durchsetzen und Prozente zeigen, wurde nicht geprueft (unbekannt). Die Standardantwort steht in [[Entscheidungen_Standard]] (Zufallsprodukte nur mit Wahrscheinlichkeiten und PolicyService).

## Bewertung fuer das Projekt
Hoch (Recht und Reichweite): vor der Veroeffentlichung jedes bezahlte Zufallsprodukt gegen diese Liste abhaken.

## Siehe auch
[[Roblox_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Systeme_Uebersicht]], [[MonetizationService]], [[Entscheidungen_Standard]], [[Monetization]]
