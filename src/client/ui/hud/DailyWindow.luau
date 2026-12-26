--!strict

-- O76 P6: sieben Tage als Karten, ein grosser Knopf.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local UiKit = require(script.Parent.Parent:WaitForChild("UiKit"))
local StudsUi = require(ui:WaitForChild("StudsUi"))
local ToyWindow = require(ui:WaitForChild("ToyWindow"))
local DailyToyView = require(script.Parent:WaitForChild("DailyToyView"))

local DailyWindow = {}

-- Tag -> Truhenstufe (Icon_17_TruheStufeNgeschlossen/offen); Tag 7 bringt den Kern
local CHEST_TIER = { 1, 1, 2, 2, 3, 4, 5 }

local function _reward(def: DailyRewardConfig.DailyRewardDef): string
	if def.kind == "Cash" then
		return "$" .. WindowKit.money(def.amount)
	end
	return "Titan-Kern"
end

-- der neue Tag beginnt fuer alle um Mitternacht UTC (so rechnet auch der Server)
local function _untilNext(): string
	local left = 86400 - os.time() % 86400
	if left >= 3600 then
		return string.format("Neues Geschenk in %d Std", math.ceil(left / 3600))
	end
	return string.format("Neues Geschenk in %d Min", math.max(1, math.ceil(left / 60)))
end

-- alter Aufbau (Studs-Stil), falls der Spielzeug-Stil aus ist
local function _classic(shell: any)
	-- Studs-Stil (Welle 7): Rahmen, X-Knopf und gruene Platte im Abholen-Knopf; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK
	)
	local body = shell.body

	local cards = {}
	for day, def in ipairs(DailyRewardConfig.DAYS) do
		-- oben vier Tage, unten drei
		local column = (day - 1) % 4
		local row = (day - 1) // 4
		local card = WindowKit.card(body, "Karte_ShopAngebotNormal")
		card.Position = UDim2.new(column * 0.25, if row == 0 then 4 else 84, 0, 4 + row * 106)
		card.Size = UDim2.new(0.25, -8, 0, 100)
		WindowKit.label(card, "Tag " .. tostring(day), 17, 8, 18)
		-- Bild zur Belohnung: eine Muenze, ein Stapel oder ein Stern fuer den Kern
		local icon = if def.kind ~= "Cash"
			then "GiftCore"
			elseif def.amount >= 600 then "GiftCoins"
			else "GiftCoin"
		local tier = CHEST_TIER[day] or 1
		local chest: GuiObject? = nil
		if UiKit.image("Icon_17_TruheStufe" .. tier .. "geschlossen") then
			chest = UiKit.icon(card, "17_TruheStufe" .. tier .. "geschlossen", icon, 42)
		end
		if chest then
			chest.Name = "Chest"
			chest.Position = UDim2.new(0.5, -21, 0, 20)
		else
			ShopIcons.draw(card, icon, 22)
		end
		local picture = card:FindFirstChild("Icon")
		if picture then
			local shrink = Instance.new("UIScale")
			shrink.Scale = 0.8
			shrink.Parent = picture
		end
		local reward = WindowKit.label(card, "", 20, 59, 21)
		reward.TextStrokeTransparency = 0.2
		local stateLabel = WindowKit.label(card, "", 14, 82, 16)
		stateLabel.TextStrokeTransparency = 0
		stateLabel.TextStrokeColor3 = UiTheme.COLORS.OUTLINE
		cards[day] = {
			card = card,
			tier = tier,
			chestTaken = false,
			reward = reward,
			state = stateLabel,
		}
	end

	local claim = WindowKit.button(body, "", UiTheme.COLORS.ACCENT_SUCCESS)
	claim.Position = UDim2.new(0, 4, 1, -62)
	claim.Size = UDim2.new(1, -8, 0, 58)
	claim.Activated:Connect(function()
		Remotes.get("ClaimDailyReward"):FireServer()
	end)
	if studsWindow then
		StudsUi.skinTextButton(claim, UiTheme.COLORS.INK, 58)
	end

	-- Wartezeit ist Text, kein Knopf: ein Satz im Knopf sieht drueckbar aus
	local waiting = WindowKit.label(body, "", 20, 0, 58)
	waiting.Position = claim.Position

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
		local state = latest
		local canClaim = state ~= nil and state.dailyCanClaim == true
		local nextDay = if state then state.dailyNextDay or 1 else 1
		local streak = if state then state.dailyStreak or 0 else 0
		for day, entry in cards do
			local today = canClaim and day == nextDay
			local taken = if canClaim then day < nextDay else day <= streak
			local core = DailyRewardConfig.DAYS[day].kind == "Core"
			-- erst hier: beim Bauen steht die gewaehlte Sprache noch nicht fest
			entry.reward.Text = _reward(DailyRewardConfig.DAYS[day])
			entry.state.Text = if today
				then "HEUTE"
				elseif taken then "OK"
				elseif core then "bringt Geld!"
				else ""
			-- "OK" gross an die Stelle der Muenze, damit man Geholtes sofort sieht
			local hasChest = entry.card:FindFirstChild("Chest") ~= nil
			if hasChest and entry.chestTaken ~= taken then
				entry.chestTaken = taken
				local old = entry.card:FindFirstChild("Chest")
				if old then
					old:Destroy()
				end
				local variant = if taken then "offen" else "geschlossen"
				local chest =
					UiKit.icon(entry.card, "17_TruheStufe" .. entry.tier .. variant, "GiftCoin", 42)
				chest.Name = "Chest"
				chest.Position = UDim2.new(0.5, -21, 0, 20)
			end
			local big = taken and not hasChest
			entry.state.TextSize = if big then 30 else 14
			entry.state.Position =
				UDim2.new(entry.state.Position.X, UDim.new(0, if big then 26 else 84))
			entry.state.Size = UDim2.new(entry.state.Size.X, UDim.new(0, if big then 34 else 16))
			local picture = entry.card:FindFirstChild("Icon") :: Frame?
			if picture then
				picture.Visible = not taken
			end
			entry.card.BackgroundColor3 = if today
				then UiTheme.COLORS.ACCENT_AMBER
				elseif taken then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_CARD
		end
		claim.Text = "Abholen!"
		claim.Visible = canClaim
		waiting.Text = _untilNext()
		waiting.Size = claim.Size
		waiting.Visible = not canClaim
	end

	return {
		shell = shell,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latest = state
			if shell.isVisible() then
				render()
			end
		end,
		open = function(): ()
			render()
			shell.setVisible(true)
		end,
	}
end

function DailyWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"GESCHENK",
		UiTheme.COLORS.ACCENT_GOLD,
		UDim2.fromOffset(640, 350)
	)
	if ToyWindow.skin(shell, "red", "geschenk", UiTheme.phoneSize(60, 0)) then
		return DailyToyView.build(shell)
	end
	return _classic(shell)
end

return DailyWindow
