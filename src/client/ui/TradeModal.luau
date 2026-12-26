--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))
local StudsUi = require(script.Parent:WaitForChild("StudsUi"))

local TradeModal = {}
local _localPlayer = Players.LocalPlayer

local function _createTradeSlot(
	parent: Instance,
	name: string,
	size: UDim2,
	pos: UDim2,
	text: string,
	isLocked: boolean,
	accentColor: Color3
): Frame
	local slot = Instance.new("Frame")
	slot.Name = name
	slot.Size = size
	slot.Position = pos
	slot.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	slot.BackgroundTransparency = 0.08
	slot.ZIndex = 35
	slot.Parent = parent
	Instance.new("UICorner", slot).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.Color = if isLocked then UiTheme.COLORS.ACCENT_SUCCESS else accentColor
	stroke.Thickness = if isLocked then UiTheme.STROKES.PANEL else UiTheme.STROKES.HAIRLINE
	stroke.Transparency = if isLocked then 0.1 else 0.3
	stroke.Parent = slot

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = slot

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = if isLocked then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.TEXT_MAIN
	lbl.TextSize = 14
	lbl.TextWrapped = true
	lbl.Font = Enum.Font.GothamBold
	lbl.ZIndex = 36
	lbl.Parent = slot

	return slot
end

function TradeModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"TAUSCH & TEAM",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(740, UiTheme.phoneSize(480, 360))
	)
	-- Studs-Stil (Welle 8): Rahmen und X-Knopf aus den eigenen Bildern; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(30, 10)
	)
	local body = shell.body

	-- Studs-Zeile (Welle 9): Ring links bleibt frei, Texte rutschen dahinter, der bunte Streifen entfaellt
	local function _skinRow(row: Frame, height: number): ()
		if not studsWindow then
			return
		end
		local skin = StudsUi.skin(row, "zeile_01", height)
		if not skin then
			return
		end
		local ringX = math.floor(height * 0.9)
		local strip = row:FindFirstChild("RarityStrip")
		if strip then
			strip:Destroy()
		end
		row.ChildAdded:Connect(function(child: Instance)
			if child:IsA("TextLabel") and child.Position.X.Offset == 14 then
				child.Position = UDim2.new(
					child.Position.X.Scale,
					14 + ringX,
					child.Position.Y.Scale,
					child.Position.Y.Offset
				)
				child.Size = UDim2.new(
					child.Size.X.Scale,
					child.Size.X.Offset - ringX,
					child.Size.Y.Scale,
					child.Size.Y.Offset
				)
			end
		end)
	end

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	local tabH = UiTheme.phoneSize(36, 58)
	tabBar.Size = UDim2.new(1, 0, 0, tabH)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 33
	tabBar.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabBar

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -(tabH + 8))
	content.Position = UDim2.fromOffset(0, tabH + 8)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 6
	content.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_CYAN
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.fromScale(0, 0)
	content.ZIndex = 33
	content.Parent = body

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = content

	local listPad = Instance.new("UIPadding")
	listPad.PaddingRight = UDim.new(0, 6)
	listPad.PaddingBottom = UDim.new(0, 4)
	listPad.Parent = content

	local activeTab = "Trading"
	local latestPlayerState: Remotes.PlayerStatePayload? = nil
	local latestTrade: Remotes.TradeUpdatePayload? = nil
	local latestCrew: Remotes.CrewUpdatePayload? = nil

	local function _clear(): ()
		for _, c in ipairs(content:GetChildren()) do
			if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
				c:Destroy()
			end
		end
	end

	local function _addButton(
		parentFrame: Instance,
		name: string,
		text: string,
		size: UDim2,
		pos: UDim2,
		bgColor: Color3,
		textColor: Color3,
		borderColor: Color3?,
		onClick: () -> ()
	): TextButton
		local b = UiTheme.createTacticalButton(
			parentFrame,
			name,
			text,
			bgColor,
			textColor,
			size,
			borderColor
		)
		b.Position = pos
		b.TextSize = 14
		b.ZIndex = 36
		b.Activated:Connect(onClick)
		return b
	end

	local function _render(): ()
		_clear()

		if activeTab == "Trading" then
			local trade = latestTrade
			if trade and trade.pendingFromUserId and not trade.active then
				local reqCard = UiTheme.createRarityCard(
					content,
					"TradeRequestCard",
					UiTheme.COLORS.ACCENT_AMBER,
					UDim2.new(1, -4, 0, UiTheme.phoneSize(58, 68))
				)
				reqCard.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
				reqCard.LayoutOrder = 1
				_skinRow(reqCard, UiTheme.phoneSize(58, 68))

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -244, 1, 0)
				lbl.Position = UDim2.fromOffset(14, 0)
				lbl.BackgroundTransparency = 1
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Text = string.format("%s will tauschen!", trade.pendingFromName or "Spieler")
				lbl.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
				lbl.TextSize = 15
				lbl.Font = Enum.Font.GothamBlack
				lbl.ZIndex = 35
				lbl.Parent = reqCard

				_addButton(
					reqCard,
					"AcceptTradeBtn",
					"ANNEHMEN",
					UDim2.fromOffset(108, UiTheme.phoneSize(36, 58)),
					UDim2.new(1, -228, 0.5, -UiTheme.phoneSize(36, 58) / 2),
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_SUCCESS,
					function()
						Remotes.get("TradeAction"):FireServer("Accept")
					end
				)
				_addButton(
					reqCard,
					"DeclineTradeBtn",
					"ABLEHNEN",
					UDim2.fromOffset(108, UiTheme.phoneSize(36, 58)),
					UDim2.new(1, -112, 0.5, -UiTheme.phoneSize(36, 58) / 2),
					UiTheme.COLORS.ACCENT_DANGER,
					UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.ACCENT_DANGER,
					function()
						Remotes.get("TradeAction"):FireServer("Decline")
					end
				)
			end

			if trade and trade.active then
				local panel = Instance.new("Frame")
				panel.Name = "LiveTradePanel"
				panel.Size = UDim2.new(1, -4, 0, UiTheme.phoneSize(304, 340))
				panel.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
				panel.LayoutOrder = 2
				panel.ZIndex = 34
				panel.Parent = content
				Instance.new("UICorner", panel).CornerRadius = UiTheme.RADII.MD

				local panelStroke = Instance.new("UIStroke")
				panelStroke.Color = if trade.countdown > 0
					then UiTheme.COLORS.ACCENT_SUCCESS
					else UiTheme.COLORS.ACCENT_CYAN
				panelStroke.Thickness = UiTheme.STROKES.HAIRLINE
				panelStroke.Transparency = 0.2
				panelStroke.Parent = panel

				local header = Instance.new("TextLabel")
				header.Size = UDim2.new(1, -24, 0, 28)
				header.Position = UDim2.fromOffset(12, 8)
				header.BackgroundTransparency = 1
				header.Text = if trade.countdown > 0
					then string.format("FERTIG IN %d... Ändern bricht ab!", trade.countdown)
					else string.format("TAUSCH MIT %s", string.upper(trade.partnerName))
				header.TextColor3 = if trade.countdown > 0
					then UiTheme.COLORS.ACCENT_SUCCESS
					else UiTheme.COLORS.ACCENT_CYAN
				header.TextSize = 15
				header.TextTruncate = Enum.TextTruncate.AtEnd
				header.Font = Enum.Font.GothamBlack
				header.ZIndex = 35
				header.Parent = panel

				_createTradeSlot(
					panel,
					"MyTradeSlot",
					UDim2.new(0.48, -12, 0, 78),
					UDim2.fromOffset(12, 42),
					string.format(
						"DEIN ANGEBOT\nGeld: $%d | Kerne: %d\n[%s]",
						trade.myCash,
						#trade.myCoreIds,
						if trade.myLocked then "FERTIG" else "OFFEN"
					),
					trade.myLocked,
					UiTheme.COLORS.ACCENT_CYAN
				)

				_createTradeSlot(
					panel,
					"TheirTradeSlot",
					UDim2.new(0.48, -12, 0, 78),
					UDim2.new(0.52, 0, 0, 42),
					string.format(
						"%s ANGEBOT\nGeld: $%d | Kerne: %s\n[%s]",
						trade.partnerName,
						trade.theirCash,
						if #trade.theirCoreNames > 0
							then table.concat(trade.theirCoreNames, ", ")
							else "0",
						if trade.theirLocked then "FERTIG" else "OFFEN"
					),
					trade.theirLocked,
					UiTheme.COLORS.ACCENT_MAGENTA
				)

				_addButton(
					panel,
					"Add100Btn",
					"+$100",
					UDim2.fromOffset(96, UiTheme.phoneSize(34, 58)),
					UDim2.fromOffset(12, 130),
					UiTheme.COLORS.ACCENT_AMBER,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_AMBER,
					function()
						Remotes.get("TradeAction"):FireServer("SetCash", trade.myCash + 100)
					end
				)
				_addButton(
					panel,
					"Add500Btn",
					"+$500",
					UDim2.fromOffset(96, UiTheme.phoneSize(34, 58)),
					UDim2.fromOffset(116, 130),
					UiTheme.COLORS.ACCENT_AMBER,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_AMBER,
					function()
						Remotes.get("TradeAction"):FireServer("SetCash", trade.myCash + 500)
					end
				)
				_addButton(
					panel,
					"ResetCashBtn",
					"Geld auf 0",
					UDim2.fromOffset(110, UiTheme.phoneSize(34, 58)),
					UDim2.fromOffset(220, 130),
					UiTheme.COLORS.BG_GLASS,
					UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.BG_CARD,
					function()
						Remotes.get("TradeAction"):FireServer("SetCash", 0)
					end
				)

				-- Getragene Kerne zum Einlegen
				local myCoreSet: { [string]: boolean } = {}
				for _, cid in ipairs(trade.myCoreIds) do
					myCoreSet[cid] = true
				end
				local xCore = 12
				local coreIdx = 0
				if latestPlayerState then
					for _, item in ipairs(latestPlayerState.carriedItems) do
						if item.isCore then
							coreIdx += 1
							local inOffer = myCoreSet[item.id] == true
							_addButton(
								panel,
								"CoreSlotBtn_" .. tostring(coreIdx),
								(if inOffer then "- " else "+ ") .. item.name,
								UDim2.fromOffset(164, UiTheme.phoneSize(34, 58)),
								UDim2.fromOffset(xCore, UiTheme.phoneSize(174, 196)),
								if inOffer
									then UiTheme.COLORS.ACCENT_SUCCESS
									else UiTheme.COLORS.ACCENT_MAGENTA,
								if inOffer then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
								if inOffer
									then UiTheme.COLORS.ACCENT_SUCCESS
									else UiTheme.COLORS.ACCENT_MAGENTA,
								function()
									Remotes.get("TradeAction"):FireServer("ToggleCore", item.id)
								end
							)
							xCore += 172
							if xCore > 530 then
								break
							end
						end
					end
				end

				local lockBtn = _addButton(
					panel,
					"ToggleLockBtn",
					if trade.myLocked then "DOCH ÄNDERN" else "ICH BIN FERTIG",
					UDim2.fromOffset(220, UiTheme.phoneSize(44, 58)),
					UDim2.new(0.5, -225, 1, -UiTheme.phoneSize(56, 66)),
					if trade.myLocked
						then UiTheme.COLORS.ACCENT_AMBER
						else UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					if trade.myLocked
						then UiTheme.COLORS.ACCENT_AMBER
						else UiTheme.COLORS.ACCENT_GOLD,
					function()
						Remotes.get("TradeAction"):FireServer("ToggleLock")
					end
				)
				lockBtn.TextSize = 14

				local cancelBtn = _addButton(
					panel,
					"CancelTradeBtn",
					"ABBRECHEN",
					UDim2.fromOffset(180, UiTheme.phoneSize(44, 58)),
					UDim2.new(0.5, 15, 1, -UiTheme.phoneSize(56, 66)),
					UiTheme.COLORS.ACCENT_DANGER,
					UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.ACCENT_DANGER,
					function()
						Remotes.get("TradeAction"):FireServer("Cancel")
					end
				)
				cancelBtn.TextSize = 14
			else
				local orderIdx = 10
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= _localPlayer then
						orderIdx += 1
						local row = UiTheme.createRarityCard(
							content,
							"Player_" .. tostring(p.UserId),
							UiTheme.COLORS.ACCENT_CYAN,
							UDim2.new(1, -4, 0, UiTheme.phoneSize(54, 68))
						)
						row.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
						row.LayoutOrder = orderIdx
						_skinRow(row, UiTheme.phoneSize(54, 68))

						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.new(1, -186, 1, 0)
						lbl.Position = UDim2.fromOffset(14, 0)
						lbl.BackgroundTransparency = 1
						lbl.TextXAlignment = Enum.TextXAlignment.Left
						lbl.TextTruncate = Enum.TextTruncate.AtEnd
						lbl.Text = p.DisplayName
						lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
						lbl.TextSize = 15
						lbl.Font = Enum.Font.GothamBold
						lbl.ZIndex = 35
						lbl.Parent = row

						_addButton(
							row,
							"RequestTradeBtn",
							"TAUSCHEN",
							UDim2.fromOffset(158, UiTheme.phoneSize(36, 58)),
							UDim2.new(1, -168, 0.5, -UiTheme.phoneSize(36, 58) / 2),
							UiTheme.COLORS.ACCENT_CYAN,
							UiTheme.COLORS.BG_VOID,
							UiTheme.COLORS.ACCENT_CYAN,
							function()
								Remotes.get("TradeAction"):FireServer("Request", p.UserId)
							end
						)
					end
				end
				if orderIdx == 10 then
					local emptyLbl = Instance.new("TextLabel")
					emptyLbl.Name = "NoPlayersLabel"
					emptyLbl.Size = UDim2.new(1, -4, 0, 60)
					emptyLbl.LayoutOrder = 10
					emptyLbl.BackgroundTransparency = 1
					emptyLbl.TextWrapped = true
					emptyLbl.Text = "Noch niemand da zum Tauschen. Lade Freunde ein!"
					emptyLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
					emptyLbl.TextSize = UiTheme.phoneSize(15, 18)
					emptyLbl.Font = Enum.Font.GothamBold
					emptyLbl.ZIndex = 35
					emptyLbl.Parent = content
				end
			end
		elseif activeTab == "Crews" then
			local crew = latestCrew
			local inCrew = crew ~= nil and crew.inCrew
			local topRow = UiTheme.createRarityCard(
				content,
				"CrewStatusCard",
				if inCrew then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.ACCENT_CYAN,
				UDim2.new(1, -4, 0, UiTheme.phoneSize(68, 72))
			)
			topRow.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
			topRow.LayoutOrder = 1
			_skinRow(topRow, UiTheme.phoneSize(68, 72))

			local statusLbl = Instance.new("TextLabel")
			statusLbl.Size = UDim2.new(1, -196, 1, -12)
			statusLbl.Position = UDim2.fromOffset(14, 6)
			statusLbl.BackgroundTransparency = 1
			statusLbl.TextXAlignment = Enum.TextXAlignment.Left
			statusLbl.TextWrapped = true
			statusLbl.Text = if crew and crew.inCrew
				then string.format(
					"TEAM VON %s: %s\n+15%% Schnittkraft, kein Stehlen!",
					crew.leaderName,
					table.concat(crew.memberNames, ", ")
				)
				else "Noch kein Team. Gründe eins (bis 3): +15% Schnittkraft!"
			statusLbl.TextColor3 = if inCrew
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.TEXT_MAIN
			statusLbl.TextSize = 14
			statusLbl.Font = Enum.Font.GothamBold
			statusLbl.ZIndex = 35
			statusLbl.Parent = topRow

			if crew and crew.inCrew then
				_addButton(
					topRow,
					"LeaveCrewBtn",
					"VERLASSEN",
					UDim2.fromOffset(160, UiTheme.phoneSize(40, 58)),
					UDim2.new(1, -172, 0.5, -UiTheme.phoneSize(40, 58) / 2),
					UiTheme.COLORS.ACCENT_DANGER,
					UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.ACCENT_DANGER,
					function()
						Remotes.get("CrewAction"):FireServer("Leave")
					end
				)
			else
				_addButton(
					topRow,
					"CreateCrewBtn",
					"TEAM GRÜNDEN",
					UDim2.fromOffset(160, UiTheme.phoneSize(40, 58)),
					UDim2.new(1, -172, 0.5, -UiTheme.phoneSize(40, 58) / 2),
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_SUCCESS,
					function()
						Remotes.get("CrewAction"):FireServer("Create")
					end
				)
			end

			if crew then
				for idx, summary in ipairs(crew.availableCrews) do
					local row = UiTheme.createRarityCard(
						content,
						"CrewRow_" .. tostring(summary.leaderUserId),
						UiTheme.COLORS.ACCENT_MAGENTA,
						UDim2.new(1, -4, 0, UiTheme.phoneSize(54, 68))
					)
					row.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
					row.LayoutOrder = idx + 1
					_skinRow(row, UiTheme.phoneSize(54, 68))

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, -178, 1, 0)
					lbl.Position = UDim2.fromOffset(14, 0)
					lbl.BackgroundTransparency = 1
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.TextTruncate = Enum.TextTruncate.AtEnd
					lbl.Text =
						string.format("Team von %s (%d/3)", summary.leaderName, summary.count)
					lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
					lbl.TextSize = 14
					lbl.Font = Enum.Font.GothamBold
					lbl.ZIndex = 35
					lbl.Parent = row

					_addButton(
						row,
						"JoinCrewBtn",
						"BEITRETEN",
						UDim2.fromOffset(148, UiTheme.phoneSize(36, 58)),
						UDim2.new(1, -158, 0.5, -UiTheme.phoneSize(36, 58) / 2),
						UiTheme.COLORS.ACCENT_CYAN,
						UiTheme.COLORS.BG_VOID,
						UiTheme.COLORS.ACCENT_CYAN,
						function()
							Remotes.get("CrewAction"):FireServer("Join", summary.leaderUserId)
						end
					)
				end
			end
		end
	end

	local tabs = {
		{ id = "Trading", label = "Tauschen" },
		{ id = "Crews", label = "Team (bis 3)" },
	}
	local tabBtns: { [string]: TextButton } = {}
	for idx, t in ipairs(tabs) do
		local isSelected = t.id == activeTab
		local b = UiTheme.createTacticalButton(
			tabBar,
			t.id .. "Tab",
			t.label,
			if isSelected then UiTheme.COLORS.ACCENT_CYAN else UiTheme.COLORS.BG_ELEVATED,
			if isSelected then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
			UDim2.fromOffset(210, UiTheme.phoneSize(34, 58)),
			if isSelected then UiTheme.COLORS.ACCENT_CYAN else UiTheme.COLORS.BG_CARD
		)
		b.LayoutOrder = idx
		b.TextSize = UiTheme.phoneSize(14, 18)
		b.ZIndex = 34

		b.Activated:Connect(function()
			activeTab = t.id
			for id, btn in pairs(tabBtns) do
				local active = id == activeTab
				btn.BackgroundColor3 = if active
					then UiTheme.COLORS.ACCENT_CYAN
					else UiTheme.COLORS.BG_ELEVATED
				btn.TextColor3 = if active then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN
				-- dunkle Schrift braucht keinen dunklen Rand, sonst verschmiert sie
				local outline = btn:FindFirstChild("_TextOutline")
				if outline and outline:IsA("UIStroke") then
					outline.Enabled = not active
				end
				local stroke = btn:FindFirstChildOfClass("UIStroke")
				if stroke then
					stroke.Color = if active
						then UiTheme.COLORS.ACCENT_CYAN
						else UiTheme.COLORS.BG_CARD
				end
			end
			_render()
		end)
		tabBtns[t.id] = b
	end

	return {
		shell = shell,
		updatePlayerState = function(state: Remotes.PlayerStatePayload): ()
			latestPlayerState = state
			if shell.isVisible() then
				_render()
			end
		end,
		updateTrade = function(payload: Remotes.TradeUpdatePayload): ()
			latestTrade = payload
			if payload.active or shell.isVisible() then
				if payload.active then
					shell.setVisible(true)
				end
				_render()
			end
		end,
		updateCrew = function(payload: Remotes.CrewUpdatePayload): ()
			latestCrew = payload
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

return TradeModal
