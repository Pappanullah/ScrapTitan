--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local CraftingService = {}
local _limiter = SecurityAudit.createLimiter("FuseCores", 4, 2)

local NEXT_TIER: { [string]: MutationConfig.MutationId } = {
	Normal = "Ueberladen",
	Verrostet = "Ueberladen",
	Ueberladen = "Radioaktiv",
	Radioaktiv = "Abyssal",
}

local function _fuse3Cores(player: Player): boolean
	local session = PlayerDataService.get(player)
	if not session then
		return false
	end

	local okLock, success = SecurityAudit.withTransferLock(player, function()
		local groups: { [string]: { number } } = {}
		for idx, item in ipairs(session.carriedItems) do
			if item.isCore then
				local tier = item.mutationId or "Normal"
				if NEXT_TIER[tier] then
					groups[tier] = groups[tier] or {}
					table.insert(groups[tier], idx)
				end
			end
		end

		local chosenTier: string? = nil
		local indices: { number }? = nil
		for tier, list in pairs(groups) do
			if #list >= 3 then
				chosenTier = tier
				indices = list
				break
			end
		end

		if not chosenTier or not indices then
			return false
		end

		-- Entferne 3 Indizes rückwärts, damit keine Indizes verrutschen
		local toRemove = { indices[1], indices[2], indices[3] }
		table.sort(toRemove, function(a, b)
			return a > b
		end)

		local basePassive = 0
		for _, rIdx in ipairs(toRemove) do
			local removed = table.remove(session.carriedItems, rIdx)
			if removed then
				basePassive += removed.passiveCashPerSec
			end
		end

		local nextMut = MutationConfig.get(NEXT_TIER[chosenTier :: string])
		local fusedCore: Remotes.CarriedItem = {
			id = HttpService:GenerateGUID(false),
			name = nextMut.prefix .. "Fusions-Kern",
			value = math.round(basePassive * 35),
			weight = 18,
			isCore = true,
			passiveCashPerSec = math.max(12, math.round(basePassive * 1.45)),
			mutationId = nextMut.id,
			mutationColor = nextMut.color,
		}
		table.insert(session.carriedItems, fusedCore)
		session.profile.discoveredIndex["Fused_" .. nextMut.id] = true
		return true
	end)

	if okLock and success then
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			"3× KERN FUSIONIERT! Stärkerer Kern erzeugt!",
			Color3.fromRGB(205, 85, 255)
		)
		return true
	end

	PlayerDataService.sendToast(
		player,
		"Du brauchst 3 getragene Kerne derselben Stufe zum Fusionieren!",
		Color3.fromRGB(255, 195, 85)
	)
	return false
end

local function _rerollCoreMutation(player: Player): boolean
	local session = PlayerDataService.get(player)
	if not session then
		return false
	end

	local coreItem: Remotes.CarriedItem? = nil
	for _, item in ipairs(session.carriedItems) do
		if item.isCore then
			coreItem = item
			break
		end
	end

	if not coreItem then
		PlayerDataService.sendToast(
			player,
			"Trage zuerst einen Kern für den Reroll!",
			Color3.fromRGB(255, 195, 85)
		)
		return false
	end

	local cost = GadgetConfig.FUSION_REROLL_COST
	if not PlayerDataService.spendCash(player, cost) then
		PlayerDataService.sendToast(
			player,
			string.format("Nicht genug Cash ($%d nötig)!", cost),
			Color3.fromRGB(255, 95, 95)
		)
		return false
	end

	local prevMut = MutationConfig.get(coreItem.mutationId)
	local newMut = MutationConfig.roll(2.0, "Verrostet")
	local ratio = newMut.multiplier / math.max(1, prevMut.multiplier)

	coreItem.passiveCashPerSec = math.max(8, math.round(coreItem.passiveCashPerSec * ratio))
	coreItem.value = math.max(150, math.round(coreItem.value * ratio))
	coreItem.mutationId = newMut.id
	coreItem.mutationColor = newMut.color
	coreItem.name = newMut.prefix .. "Altar-Kern"
	session.profile.discoveredIndex["Reroll_" .. newMut.id] = true

	AnalyticsService.logEconomySink(player, cost, "MutationReroll", newMut.id)
	CarryService.updateCarryVisuals(player)
	DataService.savePlayer(player)
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		string.format(
			"MUTATION-ALTAR: %s (+$%d/s)!",
			newMut.displayName,
			coreItem.passiveCashPerSec
		),
		newMut.color
	)
	return true
end

function CraftingService.init(): ()
	Remotes.get("FuseCores").OnServerEvent:Connect(function(player: Player, mode: unknown)
		if not _limiter.consume(player) then
			return
		end
		if mode ~= "Fuse3" and mode ~= "RerollMutation" then
			SecurityAudit.logViolation(player, "FuseCores", "InvalidMode")
			return
		end
		if mode == "Fuse3" then
			_fuse3Cores(player)
		else
			_rerollCoreMutation(player)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return CraftingService
