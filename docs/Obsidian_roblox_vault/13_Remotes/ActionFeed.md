---
type: remote
status: aktuell
beweisstufe: D
bereich: netzwerk
richtung: "Server -> Client"
tags: [remote]
aliases: []
quelle: src/shared/network/Remotes.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ActionFeed

TL;DR: RemoteEvent `ActionFeed`, Richtung Server -> Client. Sender (Server): [[AchievementService]], [[AirshipDropService]], [[AnalyticsService]], [[BossRushService]], [[BossService]], [[BountyService]], [[CoopExtractionService]], [[DuoChallengeService]], [[EnemyService]], [[FinisherChainService]], [[FoundryService]], [[GearService]], [[GoldScrewService]], [[HarbourCrabService]], [[HarbourService]], [[PetService]], [[RaidRewardService]], [[SalvageService]], [[ScrapRainService]], [[ScrapSprinterService]], [[ServerBountyService]], [[SupplyDropService]], [[TeamGoalService]], [[TitanBossAttackService]], [[TitanCannonService]], [[TitanShieldService]], [[TitanSpawnerService]], [[TitanWindowService]], [[WeatherService]], [[ZoneTravelService]]. Empfaenger (Client): [[ActionFeedHud]], [[AnnounceBanner]]. 

## Richtung
Server -> Client. Alle Remotes sind `RemoteEvent`, angelegt in `src/shared/network/Remotes.luau` (Liste `REMOTE_NAMES`). Zugriff ueber `Remotes.get("ActionFeed")`.

## Sender und Empfaenger
- Server sendet: [[AchievementService]], [[AirshipDropService]], [[AnalyticsService]], [[BossRushService]], [[BossService]], [[BountyService]], [[CoopExtractionService]], [[DuoChallengeService]], [[EnemyService]], [[FinisherChainService]], [[FoundryService]], [[GearService]], [[GoldScrewService]], [[HarbourCrabService]], [[HarbourService]], [[PetService]], [[RaidRewardService]], [[SalvageService]], [[ScrapRainService]], [[ScrapSprinterService]], [[ServerBountyService]], [[SupplyDropService]], [[TeamGoalService]], [[TitanBossAttackService]], [[TitanCannonService]], [[TitanShieldService]], [[TitanSpawnerService]], [[TitanWindowService]], [[WeatherService]], [[ZoneTravelService]]
- Client sendet: keiner ermittelt
- Server empfaengt: keiner ermittelt
- Client empfaengt: [[ActionFeedHud]], [[AnnounceBanner]]


## Payload
Typ `ActionFeedPayload` in `src/shared/network/Remotes.luau:106`.

## Validierung und Rate-Limit (nur Server-Empfaenger, Datei-Ebene, nicht je Remote)
Kein Server-Empfaenger ermittelt (Client-Remote oder Server sendet nur).

## Siehe auch
[[Remotes_Uebersicht]], [[Remotes]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[SecurityAudit]], [[00_LIES_MICH_ZUERST]]
