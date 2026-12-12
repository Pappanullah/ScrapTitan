--!strict

export type PassId = "VIP" | "DoubleCarrySpeed" | "AutoMagnet" | "DoubleLuck"

export type GamepassDef = {
	key: PassId,
	id: number, -- Im Roblox Creator Hub eintragen
	displayName: string,
	priceRobux: number,
}

export type DevProductDef = {
	key: string,
	id: number, -- Im Roblox Creator Hub eintragen
	displayName: string,
	priceRobux: number,
	grantsPass: PassId?,
}

export type CrateTier = {
	tier: "Common" | "Rare" | "Epic" | "Mythic",
	displayName: string,
	weight: number, -- Summe = 100
	cashAmount: number,
	corePassivePerSec: number,
}

local Monetization = {}

Monetization.GAMEPASSES = table.freeze({
	VIP = table.freeze({
		key = "VIP",
		id = 0,
		displayName = "VIP / Founder (+20% Cash)",
		priceRobux = 299,
	}),
	DoubleCarrySpeed = table.freeze({
		key = "DoubleCarrySpeed",
		id = 0,
		displayName = "2× Carry & +20% Speed",
		priceRobux = 199,
	}),
	AutoMagnet = table.freeze({
		key = "AutoMagnet",
		id = 0,
		displayName = "Riesen-Magnet (+18 Studs)",
		priceRobux = 149,
	}),
	DoubleLuck = table.freeze({
		key = "DoubleLuck",
		id = 0,
		displayName = "2× Luck",
		priceRobux = 499,
	}),
}) :: { [PassId]: GamepassDef }

local devProducts: { [string]: DevProductDef } = {
	StarterPack = table.freeze({
		key = "StarterPack",
		id = 0,
		displayName = "Starter-Pack (+$500 & 1× Spin)",
		priceRobux = 79,
	}),
	EmergencySaveLoot = table.freeze({
		key = "EmergencySaveLoot",
		id = 0,
		displayName = "Emergency Save-Loot",
		priceRobux = 49,
	}),
	ServerWideEvent = table.freeze({
		key = "ServerWideEvent",
		id = 0,
		displayName = "Server 2× Luck & Overcharge (15 Min)",
		priceRobux = 199,
	}),
	SpinWheel1x = table.freeze({
		key = "SpinWheel1x",
		id = 0,
		displayName = "1× Crate Spin",
		priceRobux = 99,
	}),
	SpinWheel5x = table.freeze({
		key = "SpinWheel5x",
		id = 0,
		displayName = "5× Crate Spin",
		priceRobux = 399,
	}),
	Gift_VIP = table.freeze({
		key = "Gift_VIP",
		id = 0,
		displayName = "Gift VIP",
		priceRobux = 299,
		grantsPass = "VIP" :: PassId,
	}),
	Gift_DoubleCarrySpeed = table.freeze({
		key = "Gift_DoubleCarrySpeed",
		id = 0,
		displayName = "Gift 2× Carry/Speed",
		priceRobux = 199,
		grantsPass = "DoubleCarrySpeed" :: PassId,
	}),
	Gift_AutoMagnet = table.freeze({
		key = "Gift_AutoMagnet",
		id = 0,
		displayName = "Gift Auto-Magnet",
		priceRobux = 149,
		grantsPass = "AutoMagnet" :: PassId,
	}),
	Gift_DoubleLuck = table.freeze({
		key = "Gift_DoubleLuck",
		id = 0,
		displayName = "Gift 2× Luck",
		priceRobux = 499,
		grantsPass = "DoubleLuck" :: PassId,
	}),
}
Monetization.DEV_PRODUCTS = table.freeze(devProducts)

Monetization.VIP_CASH_MULTIPLIER = 1.20
Monetization.PASS_CARRY_MULTIPLIER = 2.0
Monetization.PASS_SPEED_MULTIPLIER = 1.20
Monetization.AUTO_MAGNET_RADIUS = 18
Monetization.STARTER_PACK_DELAY_SEC = 300
Monetization.STARTER_PACK_CASH = 500
Monetization.SERVER_EVENT_DURATION_SEC = 900

local crateRewards: { CrateTier } = {
	table.freeze({
		tier = "Common" :: "Common",
		displayName = "Schrott-Bonus (+$120)",
		weight = 65,
		cashAmount = 120,
		corePassivePerSec = 0,
	}),
	table.freeze({
		tier = "Rare" :: "Rare",
		displayName = "Industrie-Kiste (+$350)",
		weight = 25,
		cashAmount = 350,
		corePassivePerSec = 0,
	}),
	table.freeze({
		tier = "Epic" :: "Epic",
		displayName = "Überladener Titan-Kern (+$14/s)",
		weight = 8,
		cashAmount = 0,
		corePassivePerSec = 14,
	}),
	table.freeze({
		tier = "Mythic" :: "Mythic",
		displayName = "Abyssal-Kern (+$28/s)",
		weight = 2,
		cashAmount = 0,
		corePassivePerSec = 28,
	}),
}

Monetization.CRATE_CONFIG = table.freeze({
	CASH_SPIN_COST = 250,
	EPIC_PITY = 10,
	MYTHIC_PITY = 40,
	REWARDS = table.freeze(crateRewards),
})

Monetization.PROMO_CODES = table.freeze({
	LAUNCH100 = 100,
	TIKTOK250 = 250,
}) :: { [string]: number }

function Monetization.findProductById(productId: number): DevProductDef?
	if productId <= 0 then
		return nil
	end
	for _, def in pairs(Monetization.DEV_PRODUCTS) do
		if def.id == productId then
			return def
		end
	end
	return nil
end

return Monetization
