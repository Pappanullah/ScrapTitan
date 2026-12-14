--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type CarriedItem = {
	id: string,
	name: string,
	value: number,
	weight: number,
	isCore: boolean,
	passiveCashPerSec: number,
	mutationId: string?,
	mutationColor: Color3?,
	fused: boolean?,
}

export type QuestStatus = {
	progress: number,
	target: number,
	claimed: boolean,
}

export type PlayerStatePayload = {
	cash: number,
	carriedItems: { CarriedItem },
	currentWeight: number,
	maxWeight: number,
	upgrades: { [string]: number },
	dockIndex: number,
	socketCores: { [number]: CarriedItem? },
	passiveIncomePerSec: number,
	shieldActive: boolean,
	overchargeActive: boolean,
	shieldOutageRemaining: number,
	snatchCooldownRemaining: number,
	friendBonusPercent: number,
	arePaidRandomItemsRestricted: boolean,
	pityEpic: number,
	pityMythic: number,
	serverEventRemaining: number,
	ownedGadgets: { [string]: boolean },
	ownedDefenses: { [string]: boolean },
	comboCount: number,
	comboMultiplier: number,
	quests: { [string]: QuestStatus },
	discoveredIndex: { [string]: boolean },
	indexBonusPercent: number,
	rebirths: number,
	skillPoints: number,
	unlockedSkills: { [string]: boolean },
	onboardingStep: number,
	unlocks: { [string]: boolean },
	salesCount: number?,
	tutorialRewardClaimed: boolean,
	dailyStreak: number,
	dailyCanClaim: boolean,
	dailyNextDay: number,
	freeSpins: number,
	seasonXp: number,
	seasonTier: number,
	claimedPassTiers: { [string]: boolean },
	ownedRelics: { OwnedRelic },
	equippedRelics: { string },
	unlockedAchievements: { [string]: boolean },
	equippedTitle: string,
	ownedDockSkins: { [string]: boolean },
	equippedDockSkin: string,
}

export type OwnedRelic = {
	uid: string,
	relicId: string,
	rarity: string,
	name: string,
	perkType: string,
	perkValue: number,
	color: Color3,
}

export type EmotePlayPayload = {
	player: Player,
	emoteId: string,
	bestCoreName: string?,
	bestCoreColor: Color3?,
}

export type BossAttackTelegraphPayload = {
	kind: "LaserSweep" | "SeismicSlam" | "SlagMortar" | "MagnetPulse",
	origin: Vector3,
	targetPos: Vector3?,
	radius: number,
	duration: number,
	accentColor: Color3,
}

export type DamageNumberPayload = {
	position: Vector3,
	amount: number,
	isCrit: boolean,
	isOverdrive: boolean,
	isAerial: boolean?,
	aerialChain: number?,
	isBreach: boolean?,
	isOverheatZone: boolean?,
}

export type ActionFeedPayload = {
	text: string,
	color: Color3,
}

export type WeatherStatePayload = {
	weatherId: "IndustrialSunset" | "NeonSmogNight" | "IonStorm",
	displayName: string,
}

export type RailgunFirePayload = {
	origin: Vector3,
	target: Vector3,
	color: Color3,
	shooterName: string,
	isOvercharged: boolean?,
}

export type CoopSynergyPayload = {
	active: boolean,
	playerCount: number,
	multiplier: number,
	members: { Player },
}

export type BossIntroPayload = {
	titanName: string,
	rarityLabel: string,
	accentColor: Color3,
	position: Vector3,
}

export type TitanStatePayload = {
	active: boolean,
	classId: string,
	titanName: string,
	rarityLabel: string,
	cashMultiplier: number,
	integrityPercent: number,
	remainingBreakGroups: number,
	totalBreakGroups: number,
	coreExposed: boolean,
	coreHarvested: boolean,
	nextSpawnIn: number,
	collapseCountdown: number,
	timeLeft: number, -- Sekunden, bis der Titan von selbst geht
	acidLevel: number,
	acidRising: boolean,
}

export type TitanImpactPayload = {
	position: Vector3,
	titanName: string,
	rarityLabel: string,
	accentColor: Color3,
}

export type ToastPayload = {
	text: string,
	color: Color3?,
}

export type CoreAlarmPayload = {
	active: boolean,
	carrierUserIds: { number },
}

export type SabotageFeedbackPayload = {
	cooldownUntil: number?,
	alarmText: string?,
	isDockAlarm: boolean?,
}

export type SpinResultPayload = {
	tier: string,
	displayName: string,
	pityEpic: number,
	pityMythic: number,
}

export type ServerEventBannerPayload = {
	active: boolean,
	triggeredBy: string,
	remainingSeconds: number,
}

export type CutVfxPayload = {
	cutterPlayer: Player,
	targetPart: BasePart,
	hitPos: Vector3,
	hpRatio: number,
	detached: boolean,
	beamColor: Color3,
	isCrit: boolean?,
	isAerial: boolean?,
	aerialChain: number?,
	isBreach: boolean?,
	isOverheatZone: boolean?,
}

-- CUT_V2: nur an den Schneidenden, nur vom Server
export type CutV2Payload = {
	heat: number,
	jamRemaining: number,
	combo: number,
	weakHit: boolean,
	crit: boolean,
	gold: boolean,
	amount: number,
	position: Vector3,
	detached: boolean,
	color: Color3,
}

export type TitanStaggerPayload = {
	active: boolean,
	duration: number,
	triggeredBy: string,
	isCoop: boolean,
	multiplier: number,
	linkCount: number?,
	linkExpiresAt: number?,
}

export type WorldEventStatePayload = {
	active: boolean,
	eventId: string?,
	displayName: string,
	subtitle: string,
	accentColor: Color3,
	remainingSeconds: number,
}

export type WorldEventPulsePayload = {
	kind: string,
	position: Vector3,
	radius: number,
	color: Color3,
}

export type MagnetBeamPayload = {
	attacker: Player,
	victim: Player,
}

export type GadgetVfxPayload = {
	kind: string,
	origin: Vector3,
	target: Vector3,
	color: Color3,
}

export type TradeUpdatePayload = {
	active: boolean,
	partnerName: string,
	myCash: number,
	myCoreIds: { string },
	myLocked: boolean,
	theirCash: number,
	theirCoreNames: { string },
	theirLocked: boolean,
	countdown: number,
	pendingFromUserId: number?,
	pendingFromName: string?,
}

export type AuctionUpdatePayload = {
	active: boolean,
	itemName: string,
	passiveCashPerSec: number,
	highestBid: number,
	highestBidderName: string,
	remainingSeconds: number,
	accentColor: Color3,
}

export type CrewSummary = {
	leaderUserId: number,
	leaderName: string,
	count: number,
}

export type CrewUpdatePayload = {
	inCrew: boolean,
	leaderName: string,
	memberNames: { string },
	availableCrews: { CrewSummary },
}

export type CannonStatePayload = {
	leftHp: number,
	leftMaxHp: number,
	leftAlive: boolean,
	rightHp: number,
	rightMaxHp: number,
	rightAlive: boolean,
	mortarDisabled: boolean,
}

export type TitanAnimEventPayload = {
	animKind: string,
	duration: number,
	intensity: number,
	side: string?,
}

export type OverloadPhasePayload = {
	active: boolean,
	ventOpen: boolean,
	ventHp: number,
	ventMaxHp: number,
	ventRemaining: number,
	geyserActive: boolean,
	geyserTelegraph: boolean,
	geyserIndices: { number },
}

export type OpenHubStationPayload = {
	stationId: string,
	npcName: string,
}

export type ContractEntry = {
	id: string,
	title: string,
	desc: string,
	progress: number,
	target: number,
	rewardCash: number,
	rewardTitle: string,
	claimed: boolean,
}

export type ContractSyncPayload = {
	contracts: { ContractEntry },
	resetLabel: string,
}

export type TitanMutatorPayload = {
	id: string,
	displayName: string,
	badgeText: string,
	accentColor: Color3,
	cashBonusPct: number,
	luckBonusPct: number,
}

export type TitanCollapseFinisherPayload = {
	titanName: string,
	classId: string,
	position: Vector3,
	accentColor: Color3,
	duration: number,
	harvesterName: string,
	isStaggerExecution: boolean?,
	bonusPercent: number?,
}

export type TrophyShowcasePayload = {
	unlockedTrophies: { string },
	dockIndex: number,
}

export type AerialBoostPayload = {
	active: boolean,
	expiresAt: number,
	source: string,
	chainCount: number?,
	multiplier: number?,
}

export type InspectDockShowcasePayload = {
	ownerName: string,
	dockIndex: number,
	rebirths: number,
	rankLabel: string,
	unlockedTrophies: { string },
	totalSlots: number,
}

export type HazardDeathKind = "LAVA" | "ACID" | "VOLTAGE" | "VOID" | "OOB"

export type HazardDeathFxPayload = {
	kind: HazardDeathKind,
	position: Vector3,
}

export type LootOrbBurstPayload = {
	origin: Vector3,
	count: number,
	color: Color3,
	cashAmount: number?,
	rarityLabel: string?,
}

export type RareDropBannerPayload = {
	title: string,
	subtitle: string,
	accentColor: Color3,
	rarityLabel: string?,
}

export type HangarUpgradeFxPayload = {
	tier: number,
	tierName: string,
	accentColor: Color3?,
}

export type BossTelegraphFxKind = "MoltenSlagSlam" | "OrbitalArcBarrage" | "AbyssalCorePulse"

export type BossTelegraphFxPayload = {
	kind: BossTelegraphFxKind,
	origin: Vector3,
	zones: { Vector3 }?,
	radius: number,
	windupSec: number,
	accentColor: Color3,
	isCounterWindow: boolean?,
}

export type CoreExtractionCelebrationPayload = {
	playerName: string,
	coreName: string,
	coreValue: number,
	rarityLabel: string?,
	accentColor: Color3,
	position: Vector3,
}

export type HangarHypeFxPayload = {
	ownerName: string,
	hyperName: string,
	dockIndex: number,
	hypeCount: number,
	position: Vector3,
	accentColor: Color3?,
}

export type RaidMvpEntry = {
	rank: number,
	userId: number,
	displayName: string,
	damage: number,
	bonusPercent: number,
	bonusCash: number,
	freeSpinGranted: boolean,
}

export type RaidMvpBannerPayload = {
	mvpName: string,
	mvpDamage: number,
	totalDamage: number,
	winners: { RaidMvpEntry },
	isTest: boolean?,
	title: string?,
	subtitle: string?,
}

export type RequestFastTravelPayload = {
	destId: string,
}

export type FastTravelFxPayload = {
	playerName: string,
	destId: string,
	destTitle: string,
	origin: Vector3,
	destination: Vector3,
	accentColor: Color3,
}

export type CutterBeamFxPayload = {
	cutterPlayer: Player,
	targetPos: Vector3,
	beamColor: Color3,
	tier: number,
	isCrit: boolean?,
	golden: boolean?,
	drone: BasePart?, -- gesetzt: Strahl der Helfer-Drohne statt des Werkzeugs
}

export type DroneFusionFxPayload = {
	player: Player,
	tier: number,
	tierName: string,
	accentColor: Color3,
	position: Vector3,
}

export type ServerOverdriveFxPayload = {
	active: boolean,
	activatorName: string,
	remainingSeconds: number,
	beaconPos: Vector3,
}

export type ArmorShearFxPayload = {
	position: Vector3,
	normal: Vector3,
	accentColor: Color3,
	isWeakpoint: boolean,
	plateCount: number,
}

export type TitanCollapseFxPayload = {
	position: Vector3,
	titanName: string,
	tier: number,
	accentColor: Color3,
}

export type ExtractionJackpotFxPayload = {
	player: Player,
	amount: number,
	multiplier: number,
	position: Vector3,
}

export type ServerBountySyncPayload = {
	id: string,
	title: string,
	progress: number,
	target: number,
	rewardCash: number,
	remainingSeconds: number,
	completed: boolean,
}

export type SquadLinkFxPayload = {
	playerA: Player,
	playerB: Player,
	accentColor: Color3,
	duration: number,
}

export type CatapultLaunchFxPayload = {
	origin: Vector3,
	target: Vector3,
	flightTime: number,
	telegraphSec: number?,
}

export type TitanCannonStatePayload = {
	active: boolean,
	untilTime: number,
	durationSec: number,
}

export type FriendCoopBonusPayload = {
	bonusPct: number,
	friendNames: { string },
	isJoinEvent: boolean,
}

export type KoLossOfferPayload = {
	lostCash: number,
	expiresIn: number,
}

export type DroneHaulFxPayload = {
	amount: number,
	itemCount: number,
}

export type ContextOfferPayload = {
	kind: string,
	title: string,
	sub: string,
	productKind: string?, -- "pass" | "product" | nil (reiner Hinweis)
	productKey: string?,
	expiresIn: number,
}

export type DuoChallengeSyncPayload = {
	active: boolean,
	progress: number,
	target: number,
	partnerName: string,
	remaining: number,
}

local REMOTE_NAMES: { string } = {
	"CutBreakGroup",
	"PickupScrap",
	"DropScrap",
	"BuyUpgrade",
	"PlaceCoreOnSocket",
	"MagnetSnatch",
	"ToggleDockShield",
	"RedeemCode",
	"RequestSpin",
	"SetGiftTarget",
	"BuyGadget",
	"UseGadget",
	"BuyDockDefense",
	"FuseCores",
	"ClaimQuest",
	"TradeAction",
	"AuctionBid",
	"CrewAction",
	"StateSync",
	"TitanStateSync",
	"TitanImpact",
	"WorldEventState",
	"WorldEventPulse",
	"PartBurst",
	"CoreAlarmState",
	"SabotageFeedback",
	"CutFeedback",
	"CutVfx",
	"MagnetBeamVfx",
	"GadgetVfx",
	"TradeUpdate",
	"AuctionUpdate",
	"CrewUpdate",
	"SpinResult",
	"ServerEventBanner",
	"StarterPackOffer",
	"Toast",
	"UnlockSkill",
	"RespecSkills",
	"RequestRebirth",
	"SkipTutorial",
	"TutorialComplete",
	"ClaimDailyReward",
	"UpdateSetting",
	"PlayEmote",
	"BossAttackTelegraph",
	"CutterOverdrive",
	"DamageNumber",
	"ActionFeed",
	"CraftRelic",
	"EquipRelic",
	"ClaimPassTier",
	"ToggleHoverboard",
	"HoverboardState",
	"WeatherState",
	"EquipTitle",
	"BuyOrEquipDockSkin",
	"RailgunFireVfx",
	"CoopSynergyState",
	"BossIntroEvent",
	"CannonStateSync",
	"TitanAnimEvent",
	"OverloadPhaseState",
	"OpenHubStation",
	"ContractSync",
	"ClaimContract",
	"OpenContractBoard",
	"TitanMutatorSync",
	"TitanCollapseFinisher",
	"TrophyShowcaseSync",
	"AerialBoostState",
	"InspectDockShowcase",
	"TitanStaggerState",
	"HazardDeathFx",
	"LootOrbBurst",
	"RareDropBanner",
	"HangarUpgradeFx",
	"BossTelegraphFx",
	"CoreExtractionCelebration",
	"HangarHypeFx",
	"RaidMvpBanner",
	"RequestFastTravel",
	"FastTravelFx",
	"CutterBeamFx",
	"RequestDroneFusion",
	"DroneFusionFx",
	"ServerOverdriveFx",
	"ArmorShearFx",
	"TitanCollapseFx",
	"ExtractionJackpotFx",
	"ServerBountySync",
	"SquadLinkFx",
	"CatapultLaunchFx",
	"CatapultLandFx",
	"TitanCannonState",
	"FriendCoopBonusSync",
	"KoLossOffer",
	"DroneHaulFx",
	"ContextOffer",
	"DuoChallengeSync",
	"CutV2State",
}

local Remotes = {}
local _cachedFolder: Folder? = nil

function Remotes.initServer(): ()
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	local folder: Folder
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
	end

	for _, name in ipairs(REMOTE_NAMES) do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end

	_cachedFolder = folder
end

function Remotes.get(name: string): RemoteEvent
	if not _cachedFolder then
		local found = ReplicatedStorage:WaitForChild("Remotes")
		_cachedFolder = found :: Folder
	end

	local folder = _cachedFolder :: Folder
	local remote = folder:WaitForChild(name)
	return remote :: RemoteEvent
end

return Remotes
