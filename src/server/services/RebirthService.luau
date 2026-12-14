--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local DockTrophyService = require(script.Parent:WaitForChild("DockTrophyService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local RebirthService = {}
local _rebirthLimiter = SecurityAudit.createLimiter("RequestRebirth", 2, 0.5)
local _onRebirthVisuals: ((Player) -> ())? = nil

function RebirthService.setVisualsCallback(fn: (Player) -> ()): ()
	_onRebirthVisuals = fn
end

function RebirthService.applyRankTag(player: Player, character: Model?): ()
	local char = character or player.Character
	if not char then
		return
	end
	local head = char:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end

	local existing = head:FindFirstChild("RebirthRankTag")
	if existing then
		existing:Destroy()
	end

	local rebirths = PlayerDataService.getRebirths(player)
	if rebirths <= 0 then
		return
	end

	local bbg = Instance.new("BillboardGui")
	bbg.Name = "RebirthRankTag"
	bbg.Size = UDim2.fromOffset(160, 32)
	bbg.StudsOffset = Vector3.new(0, 2.8, 0)
	bbg.AlwaysOnTop = true
	bbg.MaxDistance = 65
	bbg.LightInfluence = 0
	bbg.Parent = head

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextStrokeTransparency = 0.2
	lbl.TextColor3 = if rebirths >= 5
		then Color3.fromRGB(205, 130, 255)
		else Color3.fromRGB(255, 215, 70)
	lbl.Text = SkillTreeConfig.getRankLabel(rebirths)
	lbl.Parent = bbg
end

local function _bindPlayer(player: Player): ()
	player.CharacterAdded:Connect(function(char: Model)
		task.defer(function()
			char:WaitForChild("Head", 5)
			RebirthService.applyRankTag(player, char)
		end)
	end)
	if player.Character then
		RebirthService.applyRankTag(player, player.Character)
	end
end

function RebirthService.init(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		_bindPlayer(player)
	end
	Players.PlayerAdded:Connect(_bindPlayer)

	Remotes.get("RequestRebirth").OnServerEvent:Connect(function(player: Player)
		if not _rebirthLimiter.consume(player) then
			return
		end

		local session = PlayerDataService.ensureSession(player)
		local current = session.profile.rebirths or 0
		if current >= SkillTreeConfig.MAX_REBIRTH then
			PlayerDataService.sendToast(
				player,
				"Maximale Lizenz-Stufe X bereits erreicht!",
				Color3.fromRGB(255, 215, 70)
			)
			return
		end

		local cost = SkillTreeConfig.getRebirthCost(current)
		if not PlayerDataService.spendCash(player, cost) then
			PlayerDataService.sendToast(
				player,
				string.format("Rebirth benoetigt $%d Cash!", cost),
				Color3.fromRGB(255, 110, 110)
			)
			return
		end

		local nextRebirth = current + 1
		session.profile.rebirths = nextRebirth
		PlayerDataService.addSkillPoints(player, 2)

		-- Reset Cash & Basis-Upgrades (behaelt Gadgets, Defenses, Gamepasses, Index, Sockel-Kerne, Skills)
		session.cash = 0
		session.profile.cash = 0
		PlayerDataService.setUpgradeLevel(player, "CutterPower", 1)
		PlayerDataService.setUpgradeLevel(player, "CarryCapacity", 1)
		PlayerDataService.setUpgradeLevel(player, "WalkSpeed", 1)
		PlayerDataService.setUpgradeLevel(player, "DockShieldDuration", 1)
		PlayerDataService.setUpgradeLevel(player, "MagnetRadius", 1)

		RebirthService.applyRankTag(player, player.Character)
		DockTrophyService.refreshTrophy(player)
		if _onRebirthVisuals then
			_onRebirthVisuals(player)
		end

		PlayerDataService.sync(player)
		DataService.savePlayer(player)

		local rankLabel = SkillTreeConfig.getRankLabel(nextRebirth)
		PlayerDataService.sendToast(
			player,
			string.format("REBIRTH %s! +35%% Cash-Multi & +2 Talent-Punkte!", rankLabel),
			Color3.fromRGB(255, 215, 70)
		)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_rebirthLimiter.clear(player)
	end)
end

return RebirthService
