--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

export type BountyDef = {
	id: string,
	title: string,
	target: number,
	rewardCash: number,
}

export type BountyState = {
	id: string,
	title: string,
	progress: number,
	target: number,
	rewardCash: number,
	remainingSeconds: number,
	completed: boolean,
	cooldownRemaining: number,
}

local ServerBountyService = {}

local BOUNTY_DURATION = 180
local COOLDOWN_DURATION = 6
local PROMPT_DISTANCE = 16
local BOARD_POS = Vector3.new(20, TitanConfig.HUB_HEIGHT + 1.0, TitanConfig.HUB_Z - 6)

local BOUNTIES: { BountyDef } = {
	{
		id = "WeakpointHunter",
		title = "Zerstöre 6 Titan-Weakpoints",
		target = 6,
		rewardCash = 650,
	},
	{
		id = "VolatileExtractor",
		title = "Extrahiere $1.200 Volatile Cargo",
		target = 1200,
		rewardCash = 800,
	},
	{
		id = "ZoneWreckSweeper",
		title = "Zerlege 5 Zone-Wracks",
		target = 5,
		rewardCash = 550,
	},
	{
		id = "OverdriveRaider",
		title = "Verursache 25.000 Raid-Schaden",
		target = 25000,
		rewardCash = 950,
	},
}

local _trove = Trove.new()
local _limiter = SecurityAudit.createLimiter("ServerBountyBoard", 2, 0.5)

local _currentIndex = 1
local _progress = 0
local _completed = false
local _bountyEndsAt = 0
local _cooldownEndsAt = 0
local _cycleToken = 0
local _loopStarted = false

local _titleLabel: TextLabel? = nil
local _progressTextLabel: TextLabel? = nil
local _countdownLabel: TextLabel? = nil
local _rewardLabel: TextLabel? = nil
local _progressFill: Frame? = nil

local function _getCurrentDef(): BountyDef
	return BOUNTIES[_currentIndex]
end

local function _syncWorkspaceAttributes(def: BountyDef): ()
	Workspace:SetAttribute("ServerBountyTitle", def.title)
	Workspace:SetAttribute("ServerBountyProgress", _progress)
	Workspace:SetAttribute("ServerBountyTarget", def.target)
	Workspace:SetAttribute("ServerBountyReward", def.rewardCash)
end

local function _buildPayload(
	def: BountyDef,
	completedFlag: boolean
): Remotes.ServerBountySyncPayload
	local now = os.clock()
	local remaining = if completedFlag then 0 else math.max(0, math.ceil(_bountyEndsAt - now))
	return {
		id = def.id,
		title = def.title,
		progress = _progress,
		target = def.target,
		rewardCash = def.rewardCash,
		remainingSeconds = remaining,
		completed = completedFlag,
	}
end

local function _broadcastSync(completedFlag: boolean, targetPlayer: Player?): ()
	local def = _getCurrentDef()
	local payload = _buildPayload(def, completedFlag)
	local remote = Remotes.get("ServerBountySync")
	if targetPlayer then
		remote:FireClient(targetPlayer, payload)
	else
		remote:FireAllClients(payload)
	end
end

local function _updateDisplay(): ()
	local def = _getCurrentDef()
	local now = os.clock()
	local ratio = math.clamp(_progress / math.max(1, def.target), 0, 1)

	if _titleLabel then
		if _completed then
			_titleLabel.Text = string.format("★ %s (ERFÜLLT!)", def.title)
			_titleLabel.TextColor3 = Color3.fromRGB(255, 215, 75)
		else
			_titleLabel.Text = string.format("★ %s", def.title)
			_titleLabel.TextColor3 = Color3.fromRGB(0, 235, 255)
		end
	end

	if _progressTextLabel then
		_progressTextLabel.Text = string.format("%d / %d", math.floor(_progress), def.target)
	end

	if _progressFill then
		_progressFill.Size = UDim2.fromScale(ratio, 1)
		_progressFill.BackgroundColor3 = if _completed
			then Color3.fromRGB(255, 205, 65)
			else Color3.fromRGB(0, 225, 255)
	end

	if _countdownLabel then
		if _completed then
			local cdRem = math.max(0, math.ceil(_cooldownEndsAt - now))
			_countdownLabel.Text = string.format("NÄCHSTE IN %ds", cdRem)
		else
			local rem = math.max(0, math.ceil(_bountyEndsAt - now))
			local mins = math.floor(rem / 60)
			local secs = math.floor(rem % 60)
			_countdownLabel.Text = string.format("%d:%02d", mins, secs)
		end
	end

	if _rewardLabel then
		_rewardLabel.Text = string.format("BELOHNUNG: $%d + 2 OVERDRIVE-KILLS", def.rewardCash)
	end
end

local function _advanceToNextBounty(): ()
	_currentIndex = (_currentIndex % #BOUNTIES) + 1
	_progress = 0
	_completed = false
	_cooldownEndsAt = 0
	_bountyEndsAt = os.clock() + BOUNTY_DURATION
	local def = _getCurrentDef()
	_syncWorkspaceAttributes(def)
	_updateDisplay()
	_broadcastSync(false, nil)
end

local function _completeBounty(contributor: Player?, isTest: boolean): ()
	if _completed then
		return
	end
	local def = _getCurrentDef()
	_progress = def.target
	_completed = true
	_cooldownEndsAt = os.clock() + COOLDOWN_DURATION
	_syncWorkspaceAttributes(def)

	local kills = (Workspace:GetAttribute("ServerTitanKills") :: number?) or 0
	Workspace:SetAttribute("ServerTitanKills", kills + 2)

	if not isTest then
		for _, p in ipairs(Players:GetPlayers()) do
			PlayerDataService.addCash(p, def.rewardCash)
			PlayerDataService.sync(p)
		end

		local byText = if contributor then string.format(" (%s)", contributor.DisplayName) else ""
		Remotes.get("ActionFeed"):FireAllClients({
			text = string.format(
				"★ SERVER BOUNTY ERFÜLLT%s: %s! +$%d & +2 Overdrive-Kills!",
				byText,
				def.title,
				def.rewardCash
			),
			color = Color3.fromRGB(255, 215, 70),
		})
	end

	local orbPayload: Remotes.LootOrbBurstPayload = {
		origin = BOARD_POS + Vector3.new(0, 3.8, 0),
		count = 12,
		color = Color3.fromRGB(255, 215, 70),
		cashAmount = def.rewardCash,
		rarityLabel = "SERVER BOUNTY",
	}
	Remotes.get("LootOrbBurst"):FireAllClients(orbPayload)

	_updateDisplay()
	_broadcastSync(true, nil)
end

local function _buildProceduralFallback(station: Model): ()
	local frame = Instance.new("Part")
	frame.Name = "BountyHoloFrame"
	frame.Size = Vector3.new(8.2, 5.4, 0.7)
	frame.Anchored = true
	frame.CanCollide = true
	frame.Material = Enum.Material.Metal
	frame.Color = Color3.fromRGB(34, 40, 50)
	frame.CFrame = CFrame.new(BOARD_POS + Vector3.new(0, 3.8, 0))
	frame.Parent = station

	local trim = Instance.new("Part")
	trim.Name = "BountyHoloTrim"
	trim.Size = Vector3.new(8.6, 0.35, 0.9)
	trim.Anchored = true
	trim.CanCollide = false
	trim.Material = Enum.Material.Neon
	trim.Color = Color3.fromRGB(0, 225, 255)
	trim.CFrame = CFrame.new(BOARD_POS + Vector3.new(0, 6.6, 0))
	trim.Parent = station
end

local function _buildStation(): ()
	local existing = Workspace:FindFirstChild("ServerBountyBoardStation")
	if existing then
		existing:Destroy()
	end

	local station = Instance.new("Model")
	station.Name = "ServerBountyBoardStation"

	local plinth = Instance.new("Part")
	plinth.Name = "BountyBoardPlinth"
	plinth.Size = Vector3.new(9.2, 1.1, 4.4)
	plinth.Anchored = true
	plinth.CanCollide = true
	plinth.Material = Enum.Material.DiamondPlate
	plinth.Color = Color3.fromRGB(46, 52, 62)
	plinth.CFrame = CFrame.new(BOARD_POS + Vector3.new(0, 0.55, 0))
	plinth.Parent = station
	station.PrimaryPart = plinth

	local cloned = AssetRegistry.cloneVisual(
		"ServerBountyHoloBoard",
		CFrame.new(BOARD_POS + Vector3.new(0, 1.1, 0)),
		station,
		{
			anchored = true,
			canCollide = true,
			alignBottom = true,
		}
	)
	if not cloned then
		_buildProceduralFallback(station)
	end

	local screenPart = Instance.new("Part")
	screenPart.Name = "BountyHoloScreen"
	screenPart.Size = Vector3.new(7.6, 4.6, 0.2)
	screenPart.Anchored = true
	screenPart.CanCollide = false
	screenPart.Material = Enum.Material.SmoothPlastic
	screenPart.Color = Color3.fromRGB(16, 20, 28)
	screenPart.CFrame = CFrame.new(BOARD_POS + Vector3.new(0, 3.8, 0.48))
	screenPart.Parent = station

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "ServerBountySurfaceGui"
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.LightInfluence = 0
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 42
	surfaceGui.Parent = screenPart

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	bg.BorderSizePixel = 0
	bg.Parent = surfaceGui

	local headerLabel = Instance.new("TextLabel")
	headerLabel.Name = "HeaderLabel"
	headerLabel.Size = UDim2.new(0.65, -12, 0.18, 0)
	headerLabel.Position = UDim2.new(0, 12, 0.04, 0)
	headerLabel.BackgroundTransparency = 1
	headerLabel.Font = Enum.Font.GothamBlack
	headerLabel.TextScaled = true
	headerLabel.TextXAlignment = Enum.TextXAlignment.Left
	headerLabel.TextColor3 = Color3.fromRGB(255, 205, 70)
	headerLabel.Text = "◈ SERVER BOUNTY BOARD"
	headerLabel.Parent = bg

	local countdownLabel = Instance.new("TextLabel")
	countdownLabel.Name = "CountdownLabel"
	countdownLabel.Size = UDim2.new(0.32, -12, 0.18, 0)
	countdownLabel.Position = UDim2.fromScale(0.68, 0.04)
	countdownLabel.BackgroundTransparency = 1
	countdownLabel.Font = Enum.Font.GothamBold
	countdownLabel.TextScaled = true
	countdownLabel.TextXAlignment = Enum.TextXAlignment.Right
	countdownLabel.TextColor3 = Color3.fromRGB(215, 225, 240)
	countdownLabel.Text = "3:00"
	countdownLabel.Parent = bg
	_countdownLabel = countdownLabel

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "BountyTitleLabel"
	titleLabel.Size = UDim2.new(1, -24, 0.24, 0)
	titleLabel.Position = UDim2.new(0, 12, 0.24, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextScaled = true
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextColor3 = Color3.fromRGB(0, 235, 255)
	titleLabel.Text = "★ ..."
	titleLabel.Parent = bg
	_titleLabel = titleLabel

	local barBg = Instance.new("Frame")
	barBg.Name = "ProgressBarBg"
	barBg.Size = UDim2.new(1, -24, 0.16, 0)
	barBg.Position = UDim2.new(0, 12, 0.53, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
	barBg.BorderSizePixel = 0
	barBg.Parent = bg
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 6)

	local barFill = Instance.new("Frame")
	barFill.Name = "ProgressBarFill"
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = Color3.fromRGB(0, 225, 255)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 6)
	_progressFill = barFill

	local progressText = Instance.new("TextLabel")
	progressText.Name = "ProgressText"
	progressText.Size = UDim2.fromScale(1, 1)
	progressText.BackgroundTransparency = 1
	progressText.Font = Enum.Font.GothamBlack
	progressText.TextScaled = true
	progressText.TextColor3 = Color3.fromRGB(255, 255, 255)
	progressText.Text = "0 / 6"
	progressText.ZIndex = 2
	progressText.Parent = barBg
	_progressTextLabel = progressText

	local rewardLabel = Instance.new("TextLabel")
	rewardLabel.Name = "RewardLabel"
	rewardLabel.Size = UDim2.new(1, -24, 0.18, 0)
	rewardLabel.Position = UDim2.new(0, 12, 0.75, 0)
	rewardLabel.BackgroundTransparency = 1
	rewardLabel.Font = Enum.Font.GothamBold
	rewardLabel.TextScaled = true
	rewardLabel.TextXAlignment = Enum.TextXAlignment.Left
	rewardLabel.TextColor3 = Color3.fromRGB(115, 245, 165)
	rewardLabel.Text = "BELOHNUNG: $650 + 2 OVERDRIVE-KILLS"
	rewardLabel.Parent = bg
	_rewardLabel = rewardLabel

	local promptHost = Instance.new("Part")
	promptHost.Name = "BountyPromptAnchor"
	promptHost.Size = Vector3.new(2, 2, 2)
	promptHost.Anchored = true
	promptHost.CanCollide = false
	promptHost.Transparency = 1
	promptHost.CFrame = CFrame.new(BOARD_POS + Vector3.new(0, 2.5, 1.5))
	promptHost.Parent = station

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ServerBountyPrompt"
	prompt.ObjectText = "SERVER BOUNTY BOARD"
	prompt.ActionText = "★ BOUNTY STATUS PINGEN"
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Parent = promptHost

	_trove:Connect(prompt.Triggered, function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not _limiter.consume(player) then
			return
		end
		if
			not SecurityAudit.isWithinDistance(
				player,
				BOARD_POS,
				PROMPT_DISTANCE,
				"ServerBountyBoard"
			)
		then
			return
		end

		local def = _getCurrentDef()
		local rem = math.max(0, math.ceil(_bountyEndsAt - os.clock()))
		PlayerDataService.sendToast(
			player,
			string.format(
				"★ %s: %d/%d ($%d | %ds)",
				def.title,
				math.floor(_progress),
				def.target,
				def.rewardCash,
				rem
			),
			Color3.fromRGB(0, 230, 255)
		)
		_broadcastSync(_completed, player)
	end)

	station.Parent = Workspace
	_trove:Add(station)
end

local function _startCycleLoop(): ()
	if _loopStarted then
		return
	end
	_loopStarted = true
	_cycleToken += 1
	local token = _cycleToken

	task.spawn(function()
		while _cycleToken == token do
			local now = os.clock()
			if _completed then
				if now >= _cooldownEndsAt then
					_advanceToNextBounty()
				else
					_updateDisplay()
				end
			else
				if now >= _bountyEndsAt then
					_advanceToNextBounty()
				else
					_updateDisplay()
				end
			end
			task.wait(1)
		end
	end)
end

function ServerBountyService.recordProgress(kind: string, amount: number, contributor: Player?): ()
	if _completed or amount <= 0 or amount ~= amount then
		return
	end
	local def = _getCurrentDef()
	if def.id ~= kind then
		return
	end

	_progress = math.min(def.target, _progress + amount)
	_syncWorkspaceAttributes(def)
	_updateDisplay()

	if _progress >= def.target then
		_completeBounty(contributor, false)
	else
		_broadcastSync(false, nil)
	end
end

function ServerBountyService.getState(): BountyState
	local def = _getCurrentDef()
	local now = os.clock()
	local rem = if _completed then 0 else math.max(0, math.ceil(_bountyEndsAt - now))
	local cdRem = if _completed then math.max(0, math.ceil(_cooldownEndsAt - now)) else 0
	return {
		id = def.id,
		title = def.title,
		progress = _progress,
		target = def.target,
		rewardCash = def.rewardCash,
		remainingSeconds = rem,
		completed = _completed,
		cooldownRemaining = cdRem,
	}
end

function ServerBountyService.simulateForTest(player: Player): ()
	_completeBounty(player, true)
end

function ServerBountyService.init(): ()
	_currentIndex = 1
	_progress = 0
	_completed = false
	_cooldownEndsAt = 0
	_bountyEndsAt = os.clock() + BOUNTY_DURATION

	local def = _getCurrentDef()
	_syncWorkspaceAttributes(def)
	_buildStation()
	_updateDisplay()
	_broadcastSync(false, nil)

	_trove:Connect(Players.PlayerAdded, function(player: Player)
		_broadcastSync(_completed, player)
	end)

	_trove:Connect(Players.PlayerRemoving, function(player: Player)
		_limiter.clear(player)
	end)

	if FeatureFlags.SERVER_BOUNTY then
		_startCycleLoop()
	end
end

return ServerBountyService
