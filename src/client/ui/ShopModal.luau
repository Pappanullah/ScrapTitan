--!strict

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local ToolTiers = require(Shared:WaitForChild("config"):WaitForChild("ToolTiers"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local ShopModal = {}

local _localPlayer = Players.LocalPlayer

function ShopModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "SCRAP TITAN — ARMORY & SHOP", UiTheme.COLORS.OCHRE, UDim2.fromOffset(740, 480))
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, 36)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabBar

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -46)
	scroll.Position = UDim2.fromOffset(0, 44)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.Parent = body

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.Parent = scroll

	local activeTab = "Tools"
	local latestState: Remotes.PlayerStatePayload? = nil
	local selectedGiftTarget: number? = nil

	local function _clearScroll(): ()
		for _, child in ipairs(scroll:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end
	end

	local function _makeCard(title: string, subtitle: string, btnText: string, btnColor: Color3, previewColor: Color3, previewKind: string, badge: string?, onClick: () -> ()): ()
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -10, 0, 78)
		card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		card.Parent = scroll
		UiTheme.stylePanel(card, nil, 10)

		local vp = UiTheme.create3DPreview(card, previewColor, previewKind)
		vp.Position = UDim2.fromOffset(8, 7)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -225, 0, 26)
		tLbl.Position = UDim2.fromOffset(82, 10)
		tLbl.BackgroundTransparency = 1
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.Text = if badge then string.format("%s  [%s]", title, badge) else title
		tLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		tLbl.TextScaled = true
		tLbl.Font = Enum.Font.GothamBold
		tLbl.Parent = card

		local sLbl = Instance.new("TextLabel")
		sLbl.Size = UDim2.new(1, -225, 0, 30)
		sLbl.Position = UDim2.fromOffset(82, 38)
		sLbl.BackgroundTransparency = 1
		sLbl.TextXAlignment = Enum.TextXAlignment.Left
		sLbl.Text = subtitle
		sLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		sLbl.TextScaled = true
		sLbl.Font = Enum.Font.Gotham
		sLbl.Parent = card

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(128, 42)
		btn.Position = UDim2.new(1, -138, 0.5, -21)
		btn.BackgroundColor3 = btnColor
		btn.Text = btnText
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextScaled = true
		btn.Font = Enum.Font.GothamBold
		btn.Parent = card
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		UiTheme.addButtonJuice(btn)
		btn.Activated:Connect(onClick)
	end

	local function _render(): ()
		_clearScroll()
		local state = latestState

		if activeTab == "Tools" then
			local cutterLvl = if state then (state.upgrades.CutterPower or 1) else 1
			local tierDef = ToolTiers.getForLevel(cutterLvl)
			_makeCard(
				string.format("Aktives Tool: %s (Tier %d)", tierDef.name, tierDef.tier),
				"Nächstes Cutter-Upgrade schaltet das nächste 3D-Modell frei!",
				"IM EINSATZ",
				UiTheme.COLORS.BG_PANEL,
				tierDef.beamColor,
				"Tool",
				nil,
				function() end
			)

			for _, upgId in ipairs(Upgrades.UPGRADE_ORDER) do
				local def = Upgrades.DEFINITIONS[upgId]
				local lvl = if state then (state.upgrades[upgId] or 1) else 1
				local val = Upgrades.getValue(upgId, lvl)
				local cost = Upgrades.getNextCost(upgId, lvl)
				local canAfford = state ~= nil and cost ~= nil and state.cash >= cost
				_makeCard(
					string.format("%s — Lv.%d (%d %s)", def.displayName, lvl, val, def.unit),
					"Server-Authoritative Permanent-Upgrade",
					if cost then string.format("KAUFEN $%d", cost) else "MAX LEVEL",
					if not cost then UiTheme.COLORS.OCHRE elseif canAfford then UiTheme.COLORS.GREEN else Color3.fromRGB(70, 76, 90),
					UiTheme.COLORS.OCHRE,
					"Tool",
					nil,
					function()
						Remotes.get("BuyUpgrade"):FireServer(upgId)
					end
				)
			end
		elseif activeTab == "Gadgets" then
			for _, gId in ipairs(GadgetConfig.GADGET_ORDER) do
				local def = GadgetConfig.GADGETS[gId]
				local owned = state ~= nil and state.ownedGadgets and state.ownedGadgets[gId] == true
				_makeCard(
					string.format("[%s] %s", def.hotkey, def.displayName),
					string.format("Cooldown: %ds | Reichweite: %d Studs", def.cooldown, def.range),
					if owned then "FREIGESCHALTET" else string.format("KAUFEN $%d", def.cost),
					if owned then UiTheme.COLORS.GREEN else UiTheme.COLORS.CYAN,
					def.color,
					"Core",
					nil,
					function()
						if owned then
							Remotes.get("UseGadget"):FireServer(gId, Vector3.new(0, 5, 0))
						else
							Remotes.get("BuyGadget"):FireServer(gId)
						end
					end
				)
			end
		elseif activeTab == "Defense" then
			for _, dId in ipairs(GadgetConfig.DEFENSE_ORDER) do
				local def = GadgetConfig.DEFENSES[dId]
				local owned = state ~= nil and state.ownedDefenses and state.ownedDefenses[dId] == true
				_makeCard(
					def.displayName,
					def.description,
					if owned then "INSTALLIERT" else string.format("BAUEN $%d", def.cost),
					if owned then UiTheme.COLORS.GREEN else UiTheme.COLORS.OCHRE,
					UiTheme.COLORS.CYAN,
					"Turret",
					"SLOT " .. tostring(def.slot),
					function()
						Remotes.get("BuyDockDefense"):FireServer(dId)
					end
				)
			end
			_makeCard(
				"3× Kern-Fusion",
				"Verschmilzt 3 gleiche Kerne zu 1 höherstufigen Kern!",
				"FUSIONIEREN",
				UiTheme.COLORS.PURPLE,
				UiTheme.COLORS.PURPLE,
				"Core",
				"REAKTOR",
				function()
					Remotes.get("FuseCores"):FireServer("Fuse3")
				end
			)
			_makeCard(
				"Mutation-Altar (Reroll)",
				"Würfelt eine neue Mutation auf deinen getragenen Kern.",
				string.format("REROLL $%d", GadgetConfig.FUSION_REROLL_COST),
				UiTheme.COLORS.PURPLE,
				UiTheme.COLORS.GREEN,
				"Core",
				nil,
				function()
					Remotes.get("FuseCores"):FireServer("RerollMutation")
				end
			)
		elseif activeTab == "Robux" then
			local passes = {
				{ def = Monetization.GAMEPASSES.DoubleCarrySpeed, badge = "BEST VALUE", color = UiTheme.COLORS.CYAN },
				{ def = Monetization.GAMEPASSES.VIP, badge = "BELIEBT", color = UiTheme.COLORS.OCHRE },
				{ def = Monetization.GAMEPASSES.AutoMagnet, badge = nil, color = UiTheme.COLORS.GREEN },
				{ def = Monetization.GAMEPASSES.DoubleLuck, badge = "LUCK", color = UiTheme.COLORS.PURPLE },
			}
			for _, entry in ipairs(passes) do
				_makeCard(
					entry.def.displayName,
					"Permanenter Account-Gamepass",
					string.format("%d R$", entry.def.priceRobux),
					UiTheme.COLORS.GREEN,
					entry.color,
					"Core",
					entry.badge,
					function()
						if entry.def.id > 0 then
							MarketplaceService:PromptGamePassPurchase(_localPlayer, entry.def.id)
						else
							Remotes.get("RedeemCode"):FireServer("")
						end
					end
				)
			end
			for _, prodKey in ipairs({ "StarterPack", "ServerWideEvent" }) do
				local prod = Monetization.DEV_PRODUCTS[prodKey]
				_makeCard(
					prod.displayName,
					"Sofortiger Server-/Boost-Effekt",
					string.format("%d R$", prod.priceRobux),
					UiTheme.COLORS.OCHRE,
					UiTheme.COLORS.OCHRE,
					"Core",
					"EVENT",
					function()
						if prod.id > 0 then
							MarketplaceService:PromptProductPurchase(_localPlayer, prod.id)
						end
					end
				)
			end
		elseif activeTab == "Gifts" then
			for _, p in ipairs(Players:GetPlayers()) do
				local isSel = selectedGiftTarget == p.UserId
				_makeCard(
					p.DisplayName,
					"Als Empfänger für Gamepass-Geschenk auswählen",
					if isSel then "AUSGEWÄHLT" else "AUSWÄHLEN",
					if isSel then UiTheme.COLORS.GREEN else UiTheme.COLORS.BG_PANEL,
					UiTheme.COLORS.CYAN,
					"Core",
					nil,
					function()
						selectedGiftTarget = p.UserId
						Remotes.get("SetGiftTarget"):FireServer(p.UserId)
						_render()
					end
				)
			end
			for _, giftKey in ipairs({ "Gift_VIP", "Gift_DoubleCarrySpeed", "Gift_AutoMagnet", "Gift_DoubleLuck" }) do
				local prod = Monetization.DEV_PRODUCTS[giftKey]
				_makeCard(
					prod.displayName,
					"Verschenke diesen Pass an den ausgewählten Spieler!",
					string.format("GIFT %d R$", prod.priceRobux),
					UiTheme.COLORS.PURPLE,
					UiTheme.COLORS.PURPLE,
					"Core",
					"SOCIAL",
					function()
						if prod.id > 0 then
							MarketplaceService:PromptProductPurchase(_localPlayer, prod.id)
						end
					end
				)
			end
		end
	end

	local tabs = {
		{ id = "Tools", label = "Tools & Upgrades" },
		{ id = "Gadgets", label = "Gadgets" },
		{ id = "Defense", label = "Defense & Fusion" },
		{ id = "Robux", label = "Robux Passes" },
		{ id = "Gifts", label = "Gift-Shop" },
	}
	local tabButtons: { [string]: TextButton } = {}
	for _, t in ipairs(tabs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(132, 34)
		b.BackgroundColor3 = if t.id == activeTab then UiTheme.COLORS.OCHRE else UiTheme.COLORS.BG_CARD
		b.Text = t.label
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.TextScaled = true
		b.Font = Enum.Font.GothamBold
		b.Parent = tabBar
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		UiTheme.addButtonJuice(b)
		b.Activated:Connect(function()
			activeTab = t.id
			for id, otherBtn in pairs(tabButtons) do
				otherBtn.BackgroundColor3 = if id == activeTab then UiTheme.COLORS.OCHRE else UiTheme.COLORS.BG_CARD
			end
			_render()
		end)
		tabButtons[t.id] = b
	end

	return {
		shell = shell,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latestState = state
			if shell.isVisible() then
				_render()
			end
		end,
		open = function(): ()
			shell.setVisible(true)
			_render()
		end,
	}
end

return ShopModal
