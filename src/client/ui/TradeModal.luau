--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local TradeModal = {}
local _localPlayer = Players.LocalPlayer

function TradeModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "SOCIAL — TRADING & 3-SPIELER-CREWS", UiTheme.COLORS.CYAN, UDim2.fromOffset(720, 460))
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, 36)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabBar

	local content = Instance.new("ScrollingFrame")
	content.Size = UDim2.new(1, 0, 1, -44)
	content.Position = UDim2.fromOffset(0, 44)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 6
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.fromScale(0, 0)
	content.Parent = body

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.Parent = content

	local activeTab = "Trading"
	local latestPlayerState: Remotes.PlayerStatePayload? = nil
	local latestTrade: Remotes.TradeUpdatePayload? = nil
	local latestCrew: Remotes.CrewUpdatePayload? = nil

	local function _clear(): ()
		for _, c in ipairs(content:GetChildren()) do
			if not c:IsA("UIListLayout") then
				c:Destroy()
			end
		end
	end

	local function _addButton(parentFrame: Instance, text: string, size: UDim2, pos: UDim2, color: Color3, onClick: () -> ()): TextButton
		local b = Instance.new("TextButton")
		b.Size = size
		b.Position = pos
		b.BackgroundColor3 = color
		b.Text = text
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.TextScaled = true
		b.Font = Enum.Font.GothamBold
		b.Parent = parentFrame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		UiTheme.addButtonJuice(b)
		b.Activated:Connect(onClick)
		return b
	end

	local function _render(): ()
		_clear()

		if activeTab == "Trading" then
			local trade = latestTrade
			if trade and trade.pendingFromUserId and not trade.active then
				local reqCard = Instance.new("Frame")
				reqCard.Size = UDim2.new(1, -10, 0, 56)
				reqCard.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				reqCard.Parent = content
				UiTheme.stylePanel(reqCard, UiTheme.COLORS.OCHRE, 10)

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -240, 1, 0)
				lbl.Position = UDim2.fromOffset(12, 0)
				lbl.BackgroundTransparency = 1
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Text = string.format("Trade-Anfrage von %s!", trade.pendingFromName or "Spieler")
				lbl.TextColor3 = UiTheme.COLORS.OCHRE
				lbl.TextScaled = true
				lbl.Font = Enum.Font.GothamBold
				lbl.Parent = reqCard

				_addButton(reqCard, "ANNEHMEN", UDim2.fromOffset(105, 36), UDim2.new(1, -225, 0.5, -18), UiTheme.COLORS.GREEN, function()
					Remotes.get("TradeAction"):FireServer("Accept")
				end)
				_addButton(reqCard, "ABLEHNEN", UDim2.fromOffset(105, 36), UDim2.new(1, -112, 0.5, -18), UiTheme.COLORS.RED, function()
					Remotes.get("TradeAction"):FireServer("Decline")
				end)
			end

			if trade and trade.active then
				local panel = Instance.new("Frame")
				panel.Size = UDim2.new(1, -10, 0, 290)
				panel.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				panel.Parent = content
				UiTheme.stylePanel(panel, UiTheme.COLORS.CYAN, 10)

				local header = Instance.new("TextLabel")
				header.Size = UDim2.new(1, -20, 0, 28)
				header.Position = UDim2.fromOffset(10, 8)
				header.BackgroundTransparency = 1
				header.Text = if trade.countdown > 0
					then string.format("ABSCHLUSS IN %d... (Jede Änderung bricht Lock ab!)", trade.countdown)
					else string.format("LIVE-TRADE MIT %s", string.upper(trade.partnerName))
				header.TextColor3 = if trade.countdown > 0 then UiTheme.COLORS.GREEN else UiTheme.COLORS.CYAN
				header.TextScaled = true
				header.Font = Enum.Font.GothamBold
				header.Parent = panel

				local mySummary = Instance.new("TextLabel")
				mySummary.Size = UDim2.new(0.48, -12, 0, 74)
				mySummary.Position = UDim2.fromOffset(12, 42)
				mySummary.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				mySummary.Text = string.format("DEIN ANGEBOT\nCash: $%d | Kerne: %d\n[%s]", trade.myCash, #trade.myCoreIds, if trade.myLocked then "LOCKED" else "OFFEN")
				mySummary.TextColor3 = if trade.myLocked then UiTheme.COLORS.GREEN else UiTheme.COLORS.TEXT_MAIN
				mySummary.TextScaled = true
				mySummary.Font = Enum.Font.GothamBold
				mySummary.Parent = panel
				Instance.new("UICorner", mySummary).CornerRadius = UDim.new(0, 8)

				local theirSummary = Instance.new("TextLabel")
				theirSummary.Size = UDim2.new(0.48, -12, 0, 74)
				theirSummary.Position = UDim2.new(0.52, 0, 0, 42)
				theirSummary.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				theirSummary.Text = string.format("%s ANGEBOT\nCash: $%d | Kerne: %s\n[%s]", trade.partnerName, trade.theirCash, if #trade.theirCoreNames > 0 then table.concat(trade.theirCoreNames, ", ") else "0", if trade.theirLocked then "LOCKED" else "OFFEN")
				theirSummary.TextColor3 = if trade.theirLocked then UiTheme.COLORS.GREEN else UiTheme.COLORS.TEXT_MAIN
				theirSummary.TextScaled = true
				theirSummary.Font = Enum.Font.GothamBold
				theirSummary.Parent = panel
				Instance.new("UICorner", theirSummary).CornerRadius = UDim.new(0, 8)

				_addButton(panel, "+$100", UDim2.fromOffset(96, 32), UDim2.fromOffset(12, 126), UiTheme.COLORS.OCHRE, function()
					Remotes.get("TradeAction"):FireServer("SetCash", trade.myCash + 100)
				end)
				_addButton(panel, "+$500", UDim2.fromOffset(96, 32), UDim2.fromOffset(116, 126), UiTheme.COLORS.OCHRE, function()
					Remotes.get("TradeAction"):FireServer("SetCash", trade.myCash + 500)
				end)
				_addButton(panel, "Cash Reset", UDim2.fromOffset(105, 32), UDim2.fromOffset(220, 126), UiTheme.COLORS.BG_PANEL, function()
					Remotes.get("TradeAction"):FireServer("SetCash", 0)
				end)

				-- Getragene Kerne zum Einlegen
				local myCoreSet: { [string]: boolean } = {}
				for _, cid in ipairs(trade.myCoreIds) do
					myCoreSet[cid] = true
				end
				local xCore = 12
				if latestPlayerState then
					for _, item in ipairs(latestPlayerState.carriedItems) do
						if item.isCore then
							local inOffer = myCoreSet[item.id] == true
							_addButton(
								panel,
								(if inOffer then "[OK] " else "+ ") .. item.name,
								UDim2.fromOffset(160, 34),
								UDim2.fromOffset(xCore, 170),
								if inOffer then UiTheme.COLORS.GREEN else UiTheme.COLORS.PURPLE,
								function()
									Remotes.get("TradeAction"):FireServer("ToggleCore", item.id)
								end
							)
							xCore += 168
							if xCore > 520 then
								break
							end
						end
					end
				end

				_addButton(
					panel,
					if trade.myLocked then "LOCK AUFHEBEN" else "ANGEBOT LOCKEN",
					UDim2.fromOffset(220, 44),
					UDim2.new(0.5, -230, 1, -54),
					if trade.myLocked then UiTheme.COLORS.OCHRE else UiTheme.COLORS.GREEN,
					function()
						Remotes.get("TradeAction"):FireServer("ToggleLock")
					end
				)
				_addButton(panel, "ABBRECHEN", UDim2.fromOffset(180, 44), UDim2.new(0.5, 20, 1, -54), UiTheme.COLORS.RED, function()
					Remotes.get("TradeAction"):FireServer("Cancel")
				end)
			else
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= _localPlayer then
						local row = Instance.new("Frame")
						row.Size = UDim2.new(1, -10, 0, 52)
						row.BackgroundColor3 = UiTheme.COLORS.BG_CARD
						row.Parent = content
						UiTheme.stylePanel(row, nil, 8)

						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.new(1, -180, 1, 0)
						lbl.Position = UDim2.fromOffset(12, 0)
						lbl.BackgroundTransparency = 1
						lbl.TextXAlignment = Enum.TextXAlignment.Left
						lbl.Text = p.DisplayName
						lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
						lbl.TextScaled = true
						lbl.Font = Enum.Font.GothamBold
						lbl.Parent = row

						_addButton(row, "TRADE ANFRAGEN", UDim2.fromOffset(155, 36), UDim2.new(1, -165, 0.5, -18), UiTheme.COLORS.CYAN, function()
							Remotes.get("TradeAction"):FireServer("Request", p.UserId)
						end)
					end
				end
			end
		elseif activeTab == "Crews" then
			local crew = latestCrew
			local topRow = Instance.new("Frame")
			topRow.Size = UDim2.new(1, -10, 0, 64)
			topRow.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			topRow.Parent = content
			UiTheme.stylePanel(topRow, UiTheme.COLORS.GREEN, 10)

			local statusLbl = Instance.new("TextLabel")
			statusLbl.Size = UDim2.new(1, -190, 1, -10)
			statusLbl.Position = UDim2.fromOffset(12, 5)
			statusLbl.BackgroundTransparency = 1
			statusLbl.TextXAlignment = Enum.TextXAlignment.Left
			statusLbl.Text = if crew and crew.inCrew
				then string.format("DEINE CREW (%s): %s\n+15%% Co-op Schnitt • Kein Dock-Diebstahl!", crew.leaderName, table.concat(crew.memberNames, ", "))
				else "Keine Crew — Gründe eine Crew (max. 3) für +15% Co-op Schnitt & Dock-Schutz!"
			statusLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			statusLbl.TextScaled = true
			statusLbl.Font = Enum.Font.GothamBold
			statusLbl.Parent = topRow

			if crew and crew.inCrew then
				_addButton(topRow, "VERLASSEN", UDim2.fromOffset(155, 40), UDim2.new(1, -167, 0.5, -20), UiTheme.COLORS.RED, function()
					Remotes.get("CrewAction"):FireServer("Leave")
				end)
			else
				_addButton(topRow, "CREW GRÜNDEN", UDim2.fromOffset(155, 40), UDim2.new(1, -167, 0.5, -20), UiTheme.COLORS.GREEN, function()
					Remotes.get("CrewAction"):FireServer("Create")
				end)
			end

			if crew then
				for _, summary in ipairs(crew.availableCrews) do
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -10, 0, 50)
					row.BackgroundColor3 = UiTheme.COLORS.BG_CARD
					row.Parent = content
					UiTheme.stylePanel(row, nil, 8)

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, -170, 1, 0)
					lbl.Position = UDim2.fromOffset(12, 0)
					lbl.BackgroundTransparency = 1
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.Text = string.format("Crew von %s (%d/3)", summary.leaderName, summary.count)
					lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
					lbl.TextScaled = true
					lbl.Font = Enum.Font.GothamBold
					lbl.Parent = row

					_addButton(row, "BEITRETEN", UDim2.fromOffset(145, 34), UDim2.new(1, -155, 0.5, -17), UiTheme.COLORS.CYAN, function()
						Remotes.get("CrewAction"):FireServer("Join", summary.leaderUserId)
					end)
				end
			end
		end
	end

	local tabs = {
		{ id = "Trading", label = "2-Schritt-Trading" },
		{ id = "Crews", label = "3-Spieler-Crews" },
	}
	local tabBtns: { [string]: TextButton } = {}
	for _, t in ipairs(tabs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(200, 34)
		b.BackgroundColor3 = if t.id == activeTab then UiTheme.COLORS.CYAN else UiTheme.COLORS.BG_CARD
		b.Text = t.label
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.TextScaled = true
		b.Font = Enum.Font.GothamBold
		b.Parent = tabBar
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		UiTheme.addButtonJuice(b)
		b.Activated:Connect(function()
			activeTab = t.id
			for id, btn in pairs(tabBtns) do
				btn.BackgroundColor3 = if id == activeTab then UiTheme.COLORS.CYAN else UiTheme.COLORS.BG_CARD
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
