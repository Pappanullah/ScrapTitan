--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

local MUTATION_ORDER: { string } = {
	"Verrostet",
	"Ueberladen",
	"Radioaktiv",
	"Abyssal",
}

local TRACKED_MUTATIONS: { [string]: boolean } = {
	Verrostet = true,
	Ueberladen = true,
	Radioaktiv = true,
	Abyssal = true,
}

local MAGENTA_COLOR = Color3.fromRGB(220, 75, 255)
local GOLD_COLOR = Color3.fromRGB(255, 205, 65)

local MutationMasteryService = {}

local _initialized = false
local _total = 0
local _counts: { [string]: number } = {
	Verrostet = 0,
	Ueberladen = 0,
	Radioaktiv = 0,
	Abyssal = 0,
}

local function _computeSummary(): (string, number, number)
	local leader = "KEINE"
	local bestCount = 0
	for _, mutId in ipairs(MUTATION_ORDER) do
		local count = _counts[mutId] or 0
		if count > bestCount then
			bestCount = count
			leader = mutId
		end
	end
	local bonusPct = math.min(20, _total * 5)
	return leader, _total, bonusPct
end

local function _syncAndPush(): ()
	local leader, total, bonusPct = _computeSummary()
	Workspace:SetAttribute("MutationMasteryLeader", leader)
	Workspace:SetAttribute("MutationMasteryTotal", total)
	Workspace:SetAttribute("MutationMasteryBonusPct", bonusPct)
	WorldBuilderService.updateMutationCodexDisplay(leader, total, bonusPct)
end

local function _handleCodexInteract(player: Player): ()
	local leader, total, bonusPct = _computeSummary()
	PlayerDataService.sendToast(
		player,
		string.format(
			"◆ MUTATION-CODEX: %s | %d Zerstört (+%d%% Bonus)",
			leader,
			total,
			bonusPct
		),
		MAGENTA_COLOR
	)

	local ok, actionFeed = pcall(Remotes.get, "ActionFeed")
	if ok and actionFeed then
		actionFeed:FireAllClients({
			text = string.format(
				"◆ %s inspiziert Mutation-Codex: %s (%d | +%d%%)",
				player.DisplayName,
				leader,
				total,
				bonusPct
			),
			color = GOLD_COLOR,
		})
	end
end

function MutationMasteryService.recordMutationDestroyed(mutationId: string, _player: Player?): ()
	if not TRACKED_MUTATIONS[mutationId] then
		return
	end
	_counts[mutationId] = (_counts[mutationId] or 0) + 1
	_total += 1
	_syncAndPush()
end

function MutationMasteryService.recordMutationMasteryForTest(mutationId: string): ()
	MutationMasteryService.recordMutationDestroyed(mutationId, nil)
end

function MutationMasteryService.resetMutationMasteryState(): ()
	for _, mutId in ipairs(MUTATION_ORDER) do
		_counts[mutId] = 0
	end
	_total = 0
	_syncAndPush()
end

function MutationMasteryService.getBonusMultiplier(): number
	local _, _, bonusPct = _computeSummary()
	return 1 + (bonusPct / 100)
end

function MutationMasteryService.getSummary(): (string, number, number)
	return _computeSummary()
end

function MutationMasteryService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	WorldBuilderService.setMutationCodexCallback(_handleCodexInteract)
	_syncAndPush()
end

return MutationMasteryService
