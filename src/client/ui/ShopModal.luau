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
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local ShopWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("ShopWindow"))

local ShopModal = {}

local _localPlayer = Players.LocalPlayer

function ShopModal.create(parent: Instance)
	if FeatureFlags.NEW_HUD then
		return ShopWindow.create(parent) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"SCRAP TITAN — ARMORY & SHOP",
		UiTheme.COLORS.ACCENT_AMBER,
		UDim2.fromOffset(760, 424)
	)
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, 38)
	tabBar.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	tabBar.BackgroundTransparency = 0.25
	tabBar.ZIndex = 33
	tabBar.Parent = body
	Instance.new("UICorner", tabBar).CornerRadius = UiTheme.RADII.MD

	local tabBarStroke = Instance.new("UIStroke")
	tabBarStroke.Color = UiTheme.COLORS.BG_ELEVATED
	tabBarStroke.Thickness = UiTheme.STROKES.HAIRLINE
	tabBarStroke.Parent = tabBar

	local tabPadding = Instance.new("UIPadding")
	tabPadding.PaddingLeft = UDim.new(0, 4)
	tabPadding.PaddingRight = UDim.new(0, 4)
	tabPadding.PaddingTop = UDim.new(0, 4)
	tabPadding.PaddingBottom = UDim.new(0, 4)
	tabPadding.Parent = tabBar

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.Parent = tabBar

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "ItemsScroll"
	scroll.Size = UDim2.new(1, 0, 1, -48)
	scroll.Position = UDim2.fromOffset(0, 46)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_AMBER
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.ZIndex = 33
	scroll.Parent = body

	local scrollPad = Instance.new("UIPadding")
	scrollPad.PaddingRight = UDim.new(0, 8)
	scrollPad.PaddingTop = UDim.new(0, 2)
	scrollPad.PaddingBottom = UDim.new(0, 4)
	scrollPad.Parent = scroll

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = scroll

	local activeTab = "Tools"
	local latestState: Remotes.PlayerStatePayload? = nil
	local selectedGiftTarget: number? = nil

	local function _clearScroll(): ()
		for _, child in ipairs(scroll:GetChildren()) do
			if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
	end

	local function _makeCard(
		title: string,
		subtitle: string,
		btnText: string,
		btnColor: Color3,
		btnTextColor: Color3,
		previewColor: Color3,
		previewKind: string,
		accentColor: Color3,
		badge: string?,
		onClick: () -> ()
	): ()
		local card =
			UiTheme.createRarityCard(scroll, "ShopCard", accentColor, UDim2.new(1, 0, 0, 82))

		local vp = UiTheme.create3DPreview(card, previewColor, previewKind)
		vp.Position = UDim2.fromOffset(12, 9)
		vp.ZIndex = 35

		local titleWidthOffset = if badge then -366 else -246
		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, titleWidthOffset, 0, 24)
		tLbl.Position = UDim2.fromOffset(86, 10)
		tLbl.BackgroundTransparency = 1
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.Text = title
		tLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		tLbl.TextSize = 15
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tLbl.Font = Enum.Font.GothamBlack
		tLbl.ZIndex = 35
		tLbl.Parent = card

		if badge then
			local badgeLbl = Instance.new("TextLabel")
			badgeLbl.Name = "ValueBadge"
			badgeLbl.Size = UDim2.fromOffset(112, 20)
			badgeLbl.Position = UDim2.new(1, -270, 0, 12)
			badgeLbl.BackgroundColor3 = accentColor:Lerp(UiTheme.COLORS.BG_VOID, 0.72)
			badgeLbl.Text = badge
			badgeLbl.TextColor3 = accentColor:Lerp(Color3.fromRGB(255, 255, 255), 0.35)
			badgeLbl.TextSize = 10
			badgeLbl.TextTruncate = Enum.TextTruncate.AtEnd
			badgeLbl.Font = Enum.Font.GothamBlack
			badgeLbl.ZIndex = 35
			badgeLbl.Parent = card
			Instance.new("UICorner", badgeLbl).CornerRadius = UiTheme.RADII.PILL

			local badgeStroke = Instance.new("UIStroke")
			badgeStroke.Color = accentColor
			badgeStroke.Thickness = 1.2
			badgeStroke.Transparency = 0.12
			badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			badgeStroke.Parent = badgeLbl
		end

		local sLbl = Instance.new("TextLabel")
		sLbl.Size = UDim2.new(1, -246, 0, 34)
		sLbl.Position = UDim2.fromOffset(86, 36)
		sLbl.BackgroundTransparency = 1
		sLbl.TextXAlignment = Enum.TextXAlignment.Left
		sLbl.TextYAlignment = Enum.TextYAlignment.Top
		sLbl.Text = subtitle
		sLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		sLbl.TextSize = 12
		sLbl.TextWrapped = true
		sLbl.TextTruncate = Enum.TextTruncate.AtEnd
		sLbl.Font = Enum.Font.GothamBold
		sLbl.ZIndex = 35
		sLbl.Parent = card

		local btn = UiTheme.createTacticalButton(
			card,
			"ActionBtn",
			btnText,
			btnColor,
			btnTextColor,
			UDim2.fromOffset(138, 44),
			btnColor
		)
		btn.Position = UDim2.new(1, -150, 0.5, -22)
		btn.TextSize = 13
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.ZIndex = 36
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
				UiTheme.COLORS.BG_ELEVATED,
				UiTheme.COLORS.TEXT_MAIN,
				tierDef.beamColor,
				"Tool",
				UiTheme.COLORS.ACCENT_CYAN,
				"AKTIV",
				function() end
			)

			for _, upgId in ipairs(Upgrades.UPGRADE_ORDER) do
				local def = Upgrades.DEFINITIONS[upgId]
				local lvl = if state then (state.upgrades[upgId] or 1) else 1
				local val = Upgrades.getValue(upgId, lvl)
				local cost = Upgrades.getNextCost(upgId, lvl)
				local canAfford = state ~= nil and cost ~= nil and state.cash >= cost
				local btnColor = if not cost
					then UiTheme.COLORS.ACCENT_GOLD
					elseif canAfford then UiTheme.COLORS.ACCENT_SUCCESS
					else UiTheme.COLORS.BG_ELEVATED
				local btnTextColor = if not cost or canAfford
					then UiTheme.COLORS.BG_VOID
					else UiTheme.COLORS.TEXT_DIM
				_makeCard(
					string.format("%s — Lv.%d (%d %s)", def.displayName, lvl, val, def.unit),
					"Server-Authoritative Permanent-Upgrade",
					if cost then string.format("KAUFEN $%d", cost) else "MAX LEVEL",
					btnColor,
					btnTextColor,
					UiTheme.COLORS.ACCENT_AMBER,
					"Tool",
					if not cost then UiTheme.COLORS.ACCENT_GOLD else UiTheme.COLORS.ACCENT_AMBER,
					nil,
					function()
						Remotes.get("BuyUpgrade"):FireServer(upgId)
					end
				)
			end
		elseif activeTab == "Gadgets" then
			for _, gId in ipairs(GadgetConfig.GADGET_ORDER) do
				local def = GadgetConfig.GADGETS[gId]
				local owned = state ~= nil
					and state.ownedGadgets
					and state.ownedGadgets[gId] == true
				_makeCard(
					string.format("[%s] %s", def.hotkey, def.displayName),
					string.format("Cooldown: %ds | Reichweite: %d Studs", def.cooldown, def.range),
					if owned then "FREIGESCHALTET" else string.format("KAUFEN $%d", def.cost),
					if owned then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.ACCENT_CYAN,
					UiTheme.COLORS.BG_VOID,
					def.color,
					"Core",
					def.color,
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
			if FeatureFlags.DOCK_DEFENSE then
				for _, dId in ipairs(GadgetConfig.DEFENSE_ORDER) do
					local def = GadgetConfig.DEFENSES[dId]
					local owned = state ~= nil
						and state.ownedDefenses
						and state.ownedDefenses[dId] == true
					_makeCard(
						def.displayName,
						def.description,
						if owned then "INSTALLIERT" else string.format("BAUEN $%d", def.cost),
						if owned then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.ACCENT_AMBER,
						UiTheme.COLORS.BG_VOID,
						UiTheme.COLORS.ACCENT_CYAN,
						"Turret",
						if owned then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.ACCENT_CYAN,
						"SLOT " .. tostring(def.slot),
						function()
							Remotes.get("BuyDockDefense"):FireServer(dId)
						end
					)
				end
			end
			_makeCard(
				"3× Kern-Fusion",
				"Verschmilzt 3 gleiche Kerne zu 1 höherstufigen Kern!",
				"FUSIONIEREN",
				UiTheme.COLORS.ACCENT_MAGENTA,
				UiTheme.COLORS.TEXT_MAIN,
				UiTheme.COLORS.ACCENT_MAGENTA,
				"Core",
				UiTheme.COLORS.ACCENT_MAGENTA,
				"REAKTOR",
				function()
					Remotes.get("FuseCores"):FireServer("Fuse3")
				end
			)
			_makeCard(
				"Mutation-Altar (Reroll)",
				"Würfelt eine neue Mutation auf deinen getragenen Kern.",
				string.format("REROLL $%d", GadgetConfig.FUSION_REROLL_COST),
				UiTheme.COLORS.ACCENT_MAGENTA,
				UiTheme.COLORS.TEXT_MAIN,
				UiTheme.COLORS.ACCENT_SUCCESS,
				"Core",
				UiTheme.COLORS.ACCENT_MAGENTA,
				nil,
				function()
					Remotes.get("FuseCores"):FireServer("RerollMutation")
				end
			)
		elseif activeTab == "Robux" then
			local passes = {
				{
					def = Monetization.GAMEPASSES.DoubleCarrySpeed,
					badge = "◆ 2x SPEED",
					color = UiTheme.COLORS.ACCENT_CYAN,
				},
				{
					def = Monetization.GAMEPASSES.VIP,
					badge = "⚡ BELIEBT",
					color = UiTheme.COLORS.ACCENT_GOLD,
				},
				{
					def = Monetization.GAMEPASSES.AutoMagnet,
					badge = nil,
					color = UiTheme.COLORS.ACCENT_SUCCESS,
				},
				{
					def = Monetization.GAMEPASSES.DoubleLuck,
					badge = "★ LUCK",
					color = UiTheme.COLORS.ACCENT_MAGENTA,
				},
			}
			for _, entry in ipairs(passes) do
				_makeCard(
					entry.def.displayName,
					"Permanenter Account-Gamepass",
					string.format("%d R$", entry.def.priceRobux),
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					entry.color,
					"Core",
					entry.color,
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
				local prodBadge = if prodKey == "StarterPack" then "★ BEST VALUE" else "⚡ EVENT"
				_makeCard(
					prod.displayName,
					"Sofortiger Server-/Boost-Effekt",
					string.format("%d R$", prod.priceRobux),
					UiTheme.COLORS.ACCENT_AMBER,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_AMBER,
					"Core",
					UiTheme.COLORS.ACCENT_AMBER,
					prodBadge,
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
					if isSel then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.BG_ELEVATED,
					if isSel then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.ACCENT_CYAN,
					"Core",
					if isSel then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.ACCENT_CYAN,
					nil,
					function()
						selectedGiftTarget = p.UserId
						Remotes.get("SetGiftTarget"):FireServer(p.UserId)
						_render()
					end
				)
			end
			for _, giftKey in ipairs({
				"Gift_VIP",
				"Gift_DoubleCarrySpeed",
				"Gift_AutoMagnet",
				"Gift_DoubleLuck",
			}) do
				local prod = Monetization.DEV_PRODUCTS[giftKey]
				_makeCard(
					prod.displayName,
					"Verschenke diesen Pass an den ausgewählten Spieler!",
					string.format("GIFT %d R$", prod.priceRobux),
					UiTheme.COLORS.ACCENT_MAGENTA,
					UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.ACCENT_MAGENTA,
					"Core",
					UiTheme.COLORS.ACCENT_MAGENTA,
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
		{
			id = "Defense",
			label = if FeatureFlags.DOCK_DEFENSE then "Defense & Fusion" else "Fusion",
		},
		{ id = "Robux", label = "Robux Passes" },
		{ id = "Gifts", label = "Gift-Shop" },
	}
	local tabButtons: { [string]: TextButton } = {}
	if FeatureFlags.GADGETS then
		table.insert(tabs, 2, { id = "Gadgets", label = "Gadgets" })
	end
	for _, t in ipairs(tabs) do
		local isActive = t.id == activeTab
		local b = UiTheme.createTacticalButton(
			tabBar,
			"Tab_" .. t.id,
			t.label,
			if isActive then UiTheme.COLORS.ACCENT_AMBER else UiTheme.COLORS.BG_ELEVATED,
			if isActive then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
			UDim2.fromOffset(140, 30),
			if isActive then UiTheme.COLORS.ACCENT_GOLD else UiTheme.COLORS.BG_CARD
		)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.ZIndex = 34
		b.Activated:Connect(function()
			activeTab = t.id
			for id, otherBtn in pairs(tabButtons) do
				local sel = id == activeTab
				otherBtn.BackgroundColor3 = if sel
					then UiTheme.COLORS.ACCENT_AMBER
					else UiTheme.COLORS.BG_ELEVATED
				otherBtn.TextColor3 = if sel
					then UiTheme.COLORS.BG_VOID
					else UiTheme.COLORS.TEXT_MAIN
				local st = otherBtn:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = if sel then UiTheme.COLORS.ACCENT_GOLD else UiTheme.COLORS.BG_CARD
				end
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
