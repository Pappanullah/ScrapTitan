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

local Monetization = {}

Monetization.GAMEPASSES = table.freeze({
	VIP = table.freeze({
		key = "VIP",
		id = 0,
		displayName = "VIP / Founder (+20% Geld)",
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
		displayName = "Starter-Pack (+$1500)",
		priceRobux = 79,
	}),
	BoostCash30 = table.freeze({
		key = "BoostCash30",
		id = 0,
		displayName = "2x Geld 30 Min",
		priceRobux = 49,
	}),
	BoostCash120 = table.freeze({
		key = "BoostCash120",
		id = 0,
		displayName = "2x Geld 2 Std",
		priceRobux = 129,
	}),
	BoostCut30 = table.freeze({
		key = "BoostCut30",
		id = 0,
		displayName = "2x Schnitt 30 Min",
		priceRobux = 39,
	}),
	BoostCut120 = table.freeze({
		key = "BoostCut120",
		id = 0,
		displayName = "2x Schnitt 2 Std",
		priceRobux = 99,
	}),
	Growth1 = table.freeze({
		key = "Growth1",
		id = 0,
		displayName = "Wachstumspaket 1",
		priceRobux = 99,
	}),
	Growth2 = table.freeze({
		key = "Growth2",
		id = 0,
		displayName = "Wachstumspaket 2",
		priceRobux = 249,
	}),
	Growth3 = table.freeze({
		key = "Growth3",
		id = 0,
		displayName = "Wachstumspaket 3",
		priceRobux = 499,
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
Monetization.STARTER_PACK_CASH = 1500
Monetization.SERVER_EVENT_DURATION_SEC = 900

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
