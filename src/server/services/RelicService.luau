--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RelicConfig = require(Shared:WaitForChild("config"):WaitForChild("RelicConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local MAX_OWNED_RELICS = 40

local RelicService = {}
local _craftLimiter = SecurityAudit.createLimiter("CraftRelic", 4, 1)
local _equipLimiter = SecurityAudit.createLimiter("EquipRelic", 5, 2)

function RelicService.init(): ()
	Remotes.get("CraftRelic").OnServerEvent:Connect(function(player: Player)
		if not _craftLimiter.consume(player) then
			return
		end

		local session = PlayerDataService.get(player)
		if not session then
			return
		end

		if #session.profile.ownedRelics >= MAX_OWNED_RELICS then
			PlayerDataService.sendToast(
				player,
				string.format("Relikt-Inventar voll (max. %d)!", MAX_OWNED_RELICS),
				Color3.fromRGB(255, 195, 85)
			)
			return
		end

		if not PlayerDataService.spendCash(player, RelicConfig.CRAFT_COST) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", RelicConfig.CRAFT_COST),
				Color3.fromRGB(255, 100, 100)
			)
			return
		end

		AnalyticsService.logEconomySink(player, RelicConfig.CRAFT_COST, "RelicCraft", "RandomRelic")

		local def, rarity, val, col = RelicConfig.rollRelic()
		local relicName = string.format("[%s] %s", rarity, def.name)
		table.insert(session.profile.ownedRelics, {
			uid = HttpService:GenerateGUID(false),
			relicId = def.id,
			rarity = rarity,
			name = relicName,
			perkType = def.perkType,
			perkValue = val,
			color = col,
		})

		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format(
				"Relikt geschmiedet: %s (%s)!",
				relicName,
				RelicConfig.getPerkSummary(def.id, val)
			),
			col
		)
	end)

	Remotes.get("EquipRelic").OnServerEvent:Connect(function(player: Player, uid: unknown)
		if not _equipLimiter.consume(player) then
			return
		end

		if type(uid) ~= "string" or #uid == 0 or #uid > 64 then
			SecurityAudit.logViolation(player, "EquipRelic", "InvalidUid")
			return
		end

		local session = PlayerDataService.get(player)
		if not session then
			return
		end

		local ownsRelic = false
		for _, relic in ipairs(session.profile.ownedRelics) do
			if relic.uid == uid then
				ownsRelic = true
				break
			end
		end

		if not ownsRelic then
			SecurityAudit.logViolation(player, "EquipRelic", "UnownedRelic")
			return
		end

		local equippedIndex: number? = nil
		for i, equippedUid in ipairs(session.profile.equippedRelics) do
			if equippedUid == uid then
				equippedIndex = i
				break
			end
		end

		if equippedIndex then
			table.remove(session.profile.equippedRelics, equippedIndex)
		else
			if #session.profile.equippedRelics >= RelicConfig.MAX_EQUIPPED then
				PlayerDataService.sendToast(
					player,
					string.format(
						"Maximal %d Relikte gleichzeitig ausrüstbar!",
						RelicConfig.MAX_EQUIPPED
					),
					Color3.fromRGB(255, 195, 85)
				)
				return
			end
			table.insert(session.profile.equippedRelics, uid)
		end

		CarryService.recalculateWalkSpeed(player)
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_craftLimiter.clear(player)
		_equipLimiter.clear(player)
	end)
end

return RelicService
