--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local DockTrophyService = require(script.Parent:WaitForChild("DockTrophyService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

type ContractDef = {
	id: string,
	title: string,
	desc: string,
	target: number,
	rewardCash: number,
	rewardTitle: string,
}

type ContractProgress = {
	progress: number,
	claimed: boolean,
}

local GOLD_COLOR = Color3.fromRGB(255, 215, 75)
local RESET_LABEL = "Wöchentliche / Session-Aufträge"

local CONTRACT_DEFS: { ContractDef } = {
	{
		id = "cannon_hunter",
		title = "Kanonen-Jäger",
		desc = "Zerstöre 2 Titan-Schulterkanonen",
		target = 2,
		rewardCash = 1200,
		rewardTitle = "Kanonen-Schlächter",
	},
	{
		id = "overload_breaker",
		title = "Overload-Brecher",
		desc = "Zerstöre 1 Overload-Hitzevent (<40%)",
		target = 1,
		rewardCash = 1600,
		rewardTitle = "Overload-Bändiger",
	},
	{
		id = "crit_specialist",
		title = "Präzisions-Berger",
		desc = "Trenne 5 Titan-Teile ab (Crit/Schrott)",
		target = 5,
		rewardCash = 900,
		rewardTitle = "Bazaar-Kontraktor",
	},
	{
		id = "aerial_ace",
		title = "Luft-Chirurg",
		desc = "Trenne 3 Titan-Teile im Flug ab",
		target = 3,
		rewardCash = 1400,
		rewardTitle = "Luft-Chirurg",
	},
}

local CONTRACTS_BY_ID: { [string]: ContractDef } = {}
for _, def in ipairs(CONTRACT_DEFS) do
	CONTRACTS_BY_ID[def.id] = def
end

local ContractService = {}

local _playerState: { [Player]: { [string]: ContractProgress } } = {}
local _claimLimiter = SecurityAudit.createLimiter("ClaimContract", 4, 2)

local function _ensureState(player: Player): { [string]: ContractProgress }
	local existing = _playerState[player]
	if existing then
		return existing
	end

	local created: { [string]: ContractProgress } = {}
	for _, def in ipairs(CONTRACT_DEFS) do
		created[def.id] = {
			progress = 0,
			claimed = false,
		}
	end
	_playerState[player] = created
	return created
end

local function _pushTerminalDisplay(player: Player): ()
	local state = _ensureState(player)
	local terminalEntries: { WorldBuilderService.ContractTerminalEntry } = {}
	for _, def in ipairs(CONTRACT_DEFS) do
		if #terminalEntries >= 3 then
			break
		end
		local entry = state[def.id]
		local isCompleted = entry.claimed or entry.progress >= def.target
		local progressText = if entry.claimed
			then "ABGEHOLT"
			elseif entry.progress >= def.target then "BEREIT"
			else string.format("%d/%d", entry.progress, def.target)
		table.insert(terminalEntries, {
			title = def.title,
			progressText = progressText,
			rewardText = string.format("+$%d", def.rewardCash),
			completed = isCompleted,
		})
	end
	WorldBuilderService.updateContractTerminalDisplay(terminalEntries)
end

function ContractService.syncPlayer(player: Player): ()
	if not player.Parent then
		return
	end

	local state = _ensureState(player)
	local entries: { Remotes.ContractEntry } = {}
	for _, def in ipairs(CONTRACT_DEFS) do
		local entry = state[def.id]
		table.insert(entries, {
			id = def.id,
			title = def.title,
			desc = def.desc,
			progress = entry.progress,
			target = def.target,
			rewardCash = def.rewardCash,
			rewardTitle = def.rewardTitle,
			claimed = entry.claimed,
		})
	end

	local payload: Remotes.ContractSyncPayload = {
		contracts = entries,
		resetLabel = RESET_LABEL,
	}
	Remotes.get("ContractSync"):FireClient(player, payload)
	_pushTerminalDisplay(player)
end

local function _recordProgress(player: Player, contractId: string, delta: number): ()
	if not player.Parent or delta <= 0 then
		return
	end

	local def = CONTRACTS_BY_ID[contractId]
	if not def then
		return
	end

	local state = _ensureState(player)
	local entry = state[contractId]
	if not entry or entry.claimed or entry.progress >= def.target then
		return
	end

	local prev = entry.progress
	entry.progress = math.min(def.target, prev + delta)

	-- in der neuen Oberflaeche gibt es kein Terminal zum Abholen, also auch keine Meldung
	if prev < def.target and entry.progress >= def.target and not FeatureFlags.NEW_HUD then
		PlayerDataService.sendToast(
			player,
			"AUFTRAG ERFÜLLT: " .. def.title .. " — Im Bazaar-Terminal abholen!",
			GOLD_COLOR
		)
	end

	ContractService.syncPlayer(player)
end

function ContractService.recordCannonDestroyed(player: Player): ()
	_recordProgress(player, "cannon_hunter", 1)
end

function ContractService.recordOverloadVentDestroyed(player: Player): ()
	_recordProgress(player, "overload_breaker", 1)
end

function ContractService.recordPartDetached(player: Player): ()
	_recordProgress(player, "crit_specialist", 1)
end

function ContractService.recordAerialDetach(player: Player): ()
	_recordProgress(player, "aerial_ace", 1)
end

function ContractService.init(): ()
	WorldBuilderService.setContractTerminalHandler(function(player: Player)
		local state = _ensureState(player)
		local parts: { string } = {}
		for _, def in ipairs(CONTRACT_DEFS) do
			local entry = state[def.id]
			local status = if entry.claimed
				then "OK"
				elseif entry.progress >= def.target then "BEREIT"
				else string.format("%d/%d", entry.progress, def.target)
			table.insert(parts, string.format("%s (%s)", def.title, status))
		end
		PlayerDataService.sendToast(player, "CONTRACTS: " .. table.concat(parts, " | "), GOLD_COLOR)
	end)

	Remotes.get("ClaimContract").OnServerEvent:Connect(function(player: Player, contractId: unknown)
		-- ohne Fenster in der neuen Oberflaeche gibt es hier nichts abzuholen
		if FeatureFlags.NEW_HUD then
			return
		end
		if not _claimLimiter.consume(player) then
			return
		end

		if typeof(contractId) ~= "string" then
			SecurityAudit.logViolation(player, "ClaimContract", "InvalidContractIdType")
			return
		end

		local def = CONTRACTS_BY_ID[contractId]
		if not def then
			SecurityAudit.logViolation(player, "ClaimContract", "UnknownContractId")
			return
		end

		SecurityAudit.withTransferLock(player, function(): boolean
			local state = _ensureState(player)
			local entry = state[contractId]
			if not entry or entry.claimed then
				return false
			end

			if entry.progress < def.target then
				PlayerDataService.sendToast(
					player,
					"Auftrag noch nicht abgeschlossen!",
					Color3.fromRGB(255, 195, 85)
				)
				return false
			end

			entry.claimed = true

			PlayerDataService.addCash(player, def.rewardCash)
			PlayerDataService.addSkillPoints(player, 1)

			local session = PlayerDataService.ensureSession(player)
			local profileAny = session.profile :: any
			if type(profileAny.unlockedTitles) ~= "table" then
				profileAny.unlockedTitles = {}
			end
			profileAny.unlockedTitles[def.rewardTitle] = true

			DockTrophyService.refreshTrophy(player)

			DataService.savePlayer(player)
			PlayerDataService.sync(player)
			ContractService.syncPlayer(player)

			local feedPayload: Remotes.ActionFeedPayload = {
				text = string.format(
					"■ %s hat Auftrag „%s“ abgeschlossen (+$%d, Titel: %s)!",
					player.DisplayName,
					def.title,
					def.rewardCash,
					def.rewardTitle
				),
				color = GOLD_COLOR,
			}
			Remotes.get("ActionFeed"):FireAllClients(feedPayload)

			PlayerDataService.sendToast(
				player,
				string.format(
					"AUFTRAG ABGEHOLT: +$%d, +1 Talent-Punkt, Titel „%s“ & ★ Dock-Trophäe freigeschaltet!",
					def.rewardCash,
					def.rewardTitle
				),
				GOLD_COLOR
			)

			return true
		end)
	end)

	Players.PlayerAdded:Connect(function(player: Player)
		_ensureState(player)
		task.defer(function()
			ContractService.syncPlayer(player)
			DockTrophyService.refreshTrophy(player)
		end)
		task.delay(1.5, function()
			if player.Parent then
				DockTrophyService.refreshTrophy(player)
			end
		end)
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		_ensureState(player)
		task.defer(function()
			ContractService.syncPlayer(player)
			DockTrophyService.refreshTrophy(player)
		end)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_playerState[player] = nil
		_claimLimiter.clear(player)
	end)
end

return ContractService
