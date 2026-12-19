--!strict
-- Weltausbau W6: Seite BOOSTS im Shop. Ohne Artikel-Nummer gibt es nur in Studio einen Gratis-Test;
-- echte Spieler sehen nie einen Kaufknopf, der nichts tut. Keine Lockzeiten, keine Zufallskisten.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BoostConfig = require(Shared:WaitForChild("config"):WaitForChild("BoostConfig"))
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

local BoostPage = {}

type State = {
	cash: number,
	cut: number,
	owned: { [string]: boolean },
	titans: number,
	perMinute: number?,
}

local function _offerable(key: string): boolean
	local product = Monetization.DEV_PRODUCTS[key]
	return product ~= nil and (product.id > 0 or RunService:IsStudio())
end

function BoostPage.available(): boolean
	for _, def in BoostConfig.BOOSTS do
		if _offerable(def.key) then
			return true
		end
	end
	return false
end

local function _duration(seconds: number): string
	if seconds >= 3600 then
		return string.format("%d:%02d h", seconds // 3600, seconds % 3600 // 60)
	end
	return string.format("%d min", math.max(1, math.ceil(seconds / 60)))
end

function BoostPage.build(page: Frame): ()
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 8
	scroll.ZIndex = 33
	scroll.Parent = page
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.25, -10, 0, 132)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 4)
	padding.PaddingTop = UDim.new(0, 4)
	padding.Parent = scroll

	local state: State? = nil
	local painters: { () -> () } = {}
	local player = Players.LocalPlayer

	local function card(key: string, name: string, order: number)
		local box = WindowKit.box(scroll, UiTheme.COLORS.BG_CARD)
		box.Name = "Offer_" .. key
		box.LayoutOrder = order
		box.ClipsDescendants = true
		WindowKit.outline(box)
		local lower = string.lower(key)
		local iconKey = if string.find(lower, "luck")
			then "icon_boost_luck"
			elseif string.find(lower, "speed") then "icon_boost_speed"
			elseif string.find(lower, "vip") then "icon_vip_crown"
			else "icon_boost_cash"
		StudsUiKit.createSunburst(box, StudsUiKit.PALETTE.ACCENT_GOLD, 0.55, 33)
		StudsUiKit.createIcon(box, iconKey, UDim2.fromOffset(30, 30), UDim2.new(0.5, -15, 0, 4), 36)
		local title = WindowKit.label(box, name, 15, 34, 24)
		title.Name = "Title"
		title.ZIndex = 36
		local info = WindowKit.label(box, "", 13, 58, 24)
		info.TextColor3 = UiTheme.COLORS.TEXT_DIM
		info.ZIndex = 36
		local button = WindowKit.button(box, "", UiTheme.COLORS.ACCENT_SUCCESS)
		button.Name = "Buy"
		button.Position = UDim2.new(0, 8, 1, -48)
		button.Size = UDim2.new(1, -16, 0, 42)
		StudsUiKit.applyButtonGloss(button, 0.68)
		StudsUiKit.attachMotion(button)
		local waiting = false
		button.Activated:Connect(function()
			local product = Monetization.DEV_PRODUCTS[key]
			if waiting or not button.Active or not product then
				return
			end
			waiting = true
			if product.id > 0 then
				MarketplaceService:PromptProductPurchase(player, product.id)
			else
				Remotes.get("BoostAction"):FireServer("test_buy", key)
			end
			task.delay(0.6, function()
				waiting = false
			end)
		end)
		local function price(): string
			local product = Monetization.DEV_PRODUCTS[key]
			return if product.id > 0
				then string.format("%d R$", product.priceRobux)
				else "TEST gratis"
		end
		local function enable(on: boolean, text: string)
			button.Active = on
			button.Text = text
			button.BackgroundColor3 = if on
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
		end
		return info, price, enable
	end

	for index, def in BoostConfig.BOOSTS do
		if _offerable(def.key) then
			local info, price, enable = card(def.key, def.name, index)
			table.insert(painters, function()
				local left = if state
					then (if def.kind == "cash" then state.cash else state.cut)
					else 0
				info.Text = if left > 0
					then "Aktiv: noch " .. _duration(left)
					else (if def.kind == "cash"
						then "Alles bringt doppelt Geld"
						else "Schneidet doppelt so stark")
				enable(left + def.seconds <= BoostConfig.MAX_SECONDS, price())
			end)
		end
	end
	for index, def in BoostConfig.GROWTH do
		if _offerable(def.key) then
			local info, price, enable = card(def.key, def.name, 10 + index)
			table.insert(painters, function()
				local perMinute = if state then state.perMinute else nil
				-- ehrlich nur aus den eigenen Einnahmen dieser Sitzung gerechnet
				info.Text = if perMinute and perMinute > 0
					then string.format(
						"$%d + Material (ca. %s Sammeln)",
						def.cash,
						_duration(math.floor(def.cash / perMinute * 60))
					)
					else string.format("$%d + Material, einmalig", def.cash)
				if state and state.owned[def.key] then
					enable(false, "GEKAUFT")
				elseif not state or state.titans < def.needTitans then
					enable(false, string.format("ab %d Titanen", def.needTitans))
				else
					enable(true, price())
				end
			end)
		end
	end

	local function paint(): ()
		for _, painter in painters do
			painter()
		end
	end

	Remotes.get("BoostState").OnClientEvent:Connect(function(payload: State)
		state = payload
		paint()
	end)
	page:GetPropertyChangedSignal("Visible"):Connect(function()
		if page.Visible then
			Remotes.get("BoostAction"):FireServer("state")
		end
	end)
	paint()
end

return BoostPage
