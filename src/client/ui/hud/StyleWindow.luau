--!strict

-- O76 P6: Dock-Farben und Titel als Karten.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local DockSkinConfig = require(Shared:WaitForChild("config"):WaitForChild("DockSkinConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

local StyleWindow = {}

local SKIN_NAMES: { [string]: string } = {
	IndustrialDefault = "Standard",
	CyberCyan = "Eisblau",
	MoltenGold = "Gold",
	RadioactiveToxic = "Giftgrün",
	AbyssalVoid = "Lila",
}

function StyleWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"STIL",
		UiTheme.COLORS.ACCENT_MAGENTA,
		UDim2.fromOffset(700, 350)
	)
	local body = shell.body

	local skinPage = Instance.new("Frame")
	local titlePage = Instance.new("Frame")
	for _, page in { skinPage, titlePage } do
		page.BackgroundTransparency = 1
		page.Position = UDim2.fromOffset(0, 56)
		page.Size = UDim2.new(1, 0, 1, -56)
		page.ZIndex = 33
		page.Parent = body
	end

	local skins = {}
	for index, def in ipairs(DockSkinConfig.LIST) do
		local card = WindowKit.box(skinPage, UiTheme.COLORS.BG_CARD)
		card.Position = UDim2.new((index - 1) * 0.2, 3, 0, 0)
		card.Size = UDim2.new(0.2, -6, 1, -4)
		WindowKit.outline(card)
		local swatch = WindowKit.box(card, def.craneColor)
		swatch.Position = UDim2.fromOffset(8, 8)
		swatch.Size = UDim2.new(1, -16, 0, 96)
		swatch.ClipsDescendants = true
		WindowKit.outline(swatch)
		StudsUiKit.createSunburst(swatch, def.craneColor:Lerp(Color3.new(1, 1, 1), 0.35), 0.35, 34)
		local floor = WindowKit.box(swatch, def.platformColor)
		floor.Position = UDim2.new(0, 0, 1, -34)
		floor.Size = UDim2.new(1, 0, 0, 34)
		floor.ZIndex = 36
		WindowKit.label(card, SKIN_NAMES[def.id] or def.name, 20, 116, 40)
		local button = WindowKit.button(card, "", UiTheme.COLORS.ACCENT_SUCCESS)
		button.Position = UDim2.new(0, 6, 1, -62)
		button.Size = UDim2.new(1, -12, 0, 54)
		StudsUiKit.applyButtonGloss(button, 0.7)
		StudsUiKit.attachMotion(button)
		button.Activated:Connect(function()
			Remotes.get("BuyOrEquipDockSkin"):FireServer(def.id)
		end)
		skins[def.id] = { button = button, cost = def.cost }
	end

	local titles = {}
	local slot = 0
	for _, def in ipairs(AchievementConfig.LIST) do
		-- ein Titel fuer etwas, das abgeschaltet ist, waere nie erreichbar
		if def.id == "SeasonTier10" and not FeatureFlags.SEASON_PASS then
			continue
		end
		-- Stufen-Erfolge ohne Titel stehen im Sammel-Buch
		if def.titleReward == "" then
			continue
		end
		slot += 1
		local card = WindowKit.box(titlePage, UiTheme.COLORS.BG_CARD)
		card.Position = UDim2.new(((slot - 1) % 4) * 0.25, 4, ((slot - 1) // 4) * 0.5, 0)
		card.Size = UDim2.new(0.25, -8, 0.5, -6)
		WindowKit.outline(card)
		WindowKit.label(card, def.name, 17, 4, 20).TextColor3 = def.color
		WindowKit.label(card, def.desc, 17, 24, 32) -- 14 war am Handy unter 13 Pixel
		local button = WindowKit.button(card, "", UiTheme.COLORS.BG_ELEVATED)
		button.Position = UDim2.new(0, 6, 1, -52)
		button.Size = UDim2.new(1, -12, 0, 48)
		button.TextSize = 17
		StudsUiKit.applyButtonGloss(button, 0.72)
		StudsUiKit.attachMotion(button)
		button.Activated:Connect(function()
			Remotes.get("EquipTitle"):FireServer(def.id)
		end)
		titles[def.id] = button
	end

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
		local state = latest
		local owned = if state and state.ownedDockSkins then state.ownedDockSkins else {}
		local equipped = if state and state.equippedDockSkin
			then state.equippedDockSkin
			else "IndustrialDefault"
		local cash = if state then state.cash else 0
		for id, skin in skins do
			local has = owned[id] == true or skin.cost == 0
			-- zu teuer sieht anders aus als kaufbar: "noch $X" wie im Shop
			skin.button.Text = if equipped == id
				then "✓ Aktiv"
				elseif has then "Nehmen"
				elseif cash >= skin.cost then "$" .. WindowKit.money(skin.cost)
				else "noch $" .. WindowKit.money(skin.cost - cash)
			skin.button.BackgroundColor3 = if equipped ~= id and (has or cash >= skin.cost)
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
		end
		local unlocked = if state and state.unlockedAchievements
			then state.unlockedAchievements
			else {}
		for id, button in titles do
			local active = state ~= nil and state.equippedTitle == id
			local has = unlocked[id] == true
			button.Text = if active then "✓ Aktiv" elseif has then "Nehmen" else "noch nicht"
			button.BackgroundColor3 = if has and not active
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
		end
	end

	local choose = WindowKit.tabs(
		body,
		{ "DOCK", "TITEL" },
		UiTheme.COLORS.ACCENT_MAGENTA,
		function(index: number)
			skinPage.Visible = index == 1
			titlePage.Visible = index == 2
		end
	)

	return {
		shell = shell,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latest = state
			if shell.isVisible() then
				render()
			end
		end,
		open = function(): ()
			choose(1)
			render()
			shell.setVisible(true)
		end,
	}
end

return StyleWindow
