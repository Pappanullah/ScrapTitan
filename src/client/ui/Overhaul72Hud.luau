--!strict

-- Overhaul 72: HUD-Teile ausserhalb MainHud.init() (200-Register-Limit):
--   * TitanCannonChip  ("⚡ TITAN CANNON: 15s")
--   * CoopBonusChip    ("◆ CO-OP +15%") + Friend-Join-Banner
--   * KoSaveLootOffer  (kontextuell, nur nach K.O. mit Volatile-Cargo-Verlust)

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local Overhaul72Hud = {}

local _localPlayer = Players.LocalPlayer
local _trove: Trove.Trove? = nil

local function _makeChip(
	screenGui: ScreenGui,
	name: string,
	yOffset: number,
	accent: Color3
): (Frame, TextLabel)
	local chip = Instance.new("Frame")
	chip.Name = name
	-- am Handy links unter den Knoepfen, sonst liegt es auf der Ziel-Leiste
	chip.Position = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then UDim2.fromOffset(10, yOffset - 32)
		else UDim2.fromOffset(220, yOffset)
	chip.Size = UDim2.fromOffset(196, 26)
	chip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	chip.BackgroundTransparency = 0.08
	chip.Visible = false
	chip.ZIndex = 13
	chip.Parent = screenGui
	Instance.new("UICorner", chip).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.Color = accent
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.15
	stroke.Parent = chip

	local label = Instance.new("TextLabel")
	label.Name = "ChipLabel"
	label.Size = UDim2.new(1, -16, 1, 0)
	label.Position = UDim2.fromOffset(8, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 12
	label.TextColor3 = accent
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = 14
	label.Parent = chip
	return chip, label
end

local function _initTitanCannonChip(screenGui: ScreenGui, trove: Trove.Trove): ()
	local chip, label = _makeChip(screenGui, "TitanCannonChip", 326, UiTheme.COLORS.ACCENT_GOLD)
	local endTime = 0
	local stepConn: RBXScriptConnection? = nil

	local function _stop(): ()
		if stepConn then
			stepConn:Disconnect()
			stepConn = nil
		end
		chip.Visible = false
	end

	local function _step(): ()
		local remaining = endTime - Workspace:GetServerTimeNow()
		if remaining <= 0 then
			_stop()
			return
		end
		label.Text = string.format("⚡ TITAN CANNON: %ds", math.ceil(remaining))
		-- O74: letzte 3 Sekunden pulsieren (nicht bei ReducedMotion)
		if remaining <= 3 and _localPlayer:GetAttribute("ReducedMotion") ~= true then
			chip.BackgroundTransparency = 0.08 + 0.3 * (0.5 + 0.5 * math.sin(os.clock() * 10))
		else
			chip.BackgroundTransparency = 0.08
		end
	end

	trove:Add(_stop)
	local remote = Remotes.get("TitanCannonState")
	trove:Connect(remote.OnClientEvent, function(payload: Remotes.TitanCannonStatePayload)
		if type(payload) ~= "table" then
			return
		end
		if payload.active ~= true then
			_stop()
			return
		end
		endTime = payload.untilTime
		chip.Visible = true
		_step()
		if not stepConn then
			stepConn = RunService.Heartbeat:Connect(_step)
		end
	end)
end

local function _initCoopBonusChip(screenGui: ScreenGui, trove: Trove.Trove): ()
	local chip, label = _makeChip(screenGui, "CoopBonusChip", 358, UiTheme.COLORS.ACCENT_SUCCESS)

	local banner = Instance.new("Frame")
	banner.Name = "FriendJoinBanner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 98)
	banner.Size = UDim2.fromOffset(380, 34)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 30
	banner.Parent = screenGui
	Instance.new("UICorner", banner).CornerRadius = UiTheme.RADII.MD
	local bStroke = Instance.new("UIStroke")
	bStroke.Color = UiTheme.COLORS.ACCENT_SUCCESS
	bStroke.Thickness = UiTheme.STROKES.ACCENT
	bStroke.Parent = banner
	local bLabel = Instance.new("TextLabel")
	bLabel.Size = UDim2.new(1, -16, 1, 0)
	bLabel.Position = UDim2.fromOffset(8, 0)
	bLabel.BackgroundTransparency = 1
	bLabel.Font = Enum.Font.GothamBlack
	bLabel.TextSize = 13
	bLabel.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	bLabel.TextTruncate = Enum.TextTruncate.AtEnd
	bLabel.ZIndex = 31
	bLabel.Parent = banner

	local bannerToken = 0
	trove:Add(banner)

	-- Persistenter Stand ueber StateSync (deckt Join vor HUD-Init ab)
	trove:Connect(
		Remotes.get("StateSync").OnClientEvent,
		function(payload: Remotes.PlayerStatePayload)
			if type(payload) ~= "table" or type(payload.friendBonusPercent) ~= "number" then
				return
			end
			if payload.friendBonusPercent > 0 then
				label.Text = string.format("◆ TEAM +%d%% SCHROTT", payload.friendBonusPercent)
				chip.Visible = true
			else
				chip.Visible = false
			end
		end
	)

	local remote = Remotes.get("FriendCoopBonusSync")
	trove:Connect(remote.OnClientEvent, function(payload: Remotes.FriendCoopBonusPayload)
		if type(payload) ~= "table" then
			return
		end
		local pct = payload.bonusPct
		if type(pct) ~= "number" or pct <= 0 then
			chip.Visible = false
			return
		end
		label.Text = string.format("◆ TEAM +%d%% SCHROTT", pct)
		chip.Visible = true
		if payload.isJoinEvent == true then
			local names = payload.friendNames
			local who = if type(names) == "table" and #names > 0 then names[#names] else "Freund"
			bLabel.Text = string.format("◆ %s ist da — TEAM +%d%% aktiv!", who, pct)
			banner.Visible = true
			bannerToken += 1
			local token = bannerToken
			task.delay(4.5, function()
				if token == bannerToken then
					banner.Visible = false
				end
			end)
		end
	end)
end

local function _initKoSaveLootOffer(screenGui: ScreenGui, trove: Trove.Trove): ()
	local card = Instance.new("Frame")
	card.Name = "KoSaveLootOffer"
	card.AnchorPoint = Vector2.new(0.5, 1)
	card.Position = UDim2.new(0.5, 0, 1, -150)
	card.Size = UDim2.fromOffset(340, 62)
	card.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	card.BackgroundTransparency = 0.05
	card.Visible = false
	card.ZIndex = 40
	card.Parent = screenGui
	trove:Add(card)
	Instance.new("UICorner", card).CornerRadius = UiTheme.RADII.MD
	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_DANGER
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Parent = card

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -120, 0, 24)
	title.Position = UDim2.fromOffset(10, 6)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = UiTheme.COLORS.ACCENT_DANGER
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.ZIndex = 41
	title.Parent = card

	local sub = Instance.new("TextLabel")
	sub.Name = "Sub"
	sub.Size = UDim2.new(1, -120, 0, 20)
	sub.Position = UDim2.fromOffset(10, 32)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamBold
	sub.TextSize = 11
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = UiTheme.COLORS.TEXT_DIM
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	sub.Text = "Notrettung: +$150 sofort"
	sub.ZIndex = 41
	sub.Parent = card

	local buyBtn = UiTheme.createTacticalButton(
		card,
		"SaveLootBuy",
		"SAVE LOOT",
		UiTheme.COLORS.ACCENT_AMBER,
		UiTheme.COLORS.BG_VOID,
		UDim2.fromOffset(88, 34),
		UiTheme.COLORS.ACCENT_AMBER
	)
	buyBtn.AnchorPoint = Vector2.new(1, 0.5)
	buyBtn.Position = UDim2.new(1, -30, 0.5, 0)
	buyBtn.TextSize = 11

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "Close"
	closeBtn.Size = UDim2.fromOffset(20, 20)
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.Position = UDim2.new(1, -6, 0, 6)
	closeBtn.BackgroundTransparency = 1
	closeBtn.Font = Enum.Font.GothamBlack
	closeBtn.TextSize = 14
	closeBtn.Text = "X"
	closeBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
	closeBtn.ZIndex = 42
	closeBtn.Parent = card

	local offerToken = 0
	local function _hide(): ()
		offerToken += 1
		card.Visible = false
	end

	trove:Connect(closeBtn.Activated, _hide)
	trove:Connect(buyBtn.Activated, function()
		local product = Monetization.DEV_PRODUCTS.EmergencySaveLoot
		_hide()
		if product.id > 0 then
			MarketplaceService:PromptProductPurchase(_localPlayer, product.id)
		end
	end)

	local remote = Remotes.get("KoLossOffer")
	trove:Connect(remote.OnClientEvent, function(payload: Remotes.KoLossOfferPayload)
		if type(payload) ~= "table" or type(payload.lostCash) ~= "number" then
			return
		end
		if payload.lostCash <= 0 then
			return
		end
		title.Text = string.format("◆ K.O.! -$%d VOLATILE CARGO", payload.lostCash)
		card.Visible = true
		offerToken += 1
		local token = offerToken
		local life = if type(payload.expiresIn) == "number" then payload.expiresIn else 8
		task.delay(life, function()
			if token == offerToken then
				card.Visible = false
			end
		end)
		TweenService:Create(
			stroke,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Transparency = 0.1 }
		):Play()
	end)
end

function Overhaul72Hud.init(screenGui: ScreenGui): ()
	if _trove then
		_trove:Clean()
	end
	local trove = Trove.new()
	_trove = trove

	_initTitanCannonChip(screenGui, trove)
	_initCoopBonusChip(screenGui, trove)
	_initKoSaveLootOffer(screenGui, trove)
	-- O73: Kontext-Offers, Duo-Chip, Auto-Haul-Pop
	require(script.Parent:WaitForChild("ContextOfferHud")).init(screenGui, trove)
	require(script.Parent:WaitForChild("ChipStack")).init(screenGui, trove)

	trove:Connect(Players.PlayerRemoving, function(player: Player)
		if player == _localPlayer and _trove then
			_trove:Clean()
			_trove = nil
		end
	end)
end

return Overhaul72Hud
