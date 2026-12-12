--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local QuestWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("QuestWindow"))

local QuestAndCodesModal = {}
local _localPlayer = Players.LocalPlayer
local _lastInvitePromptAt = -math.huge

function QuestAndCodesModal.create(parent: Instance)
	if FeatureFlags.NEW_HUD then
		return QuestWindow.create(parent) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"QUESTS, CODES & SETTINGS",
		UiTheme.COLORS.ACCENT_SUCCESS,
		UDim2.fromOffset(640, 440)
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

	local content = Instance.new("ScrollingFrame")
	content.Name = "ContentScroll"
	content.Size = UDim2.new(1, 0, 1, -48)
	content.Position = UDim2.fromOffset(0, 46)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 6
	content.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.fromScale(0, 0)
	content.ZIndex = 33
	content.Parent = body

	local contentPad = Instance.new("UIPadding")
	contentPad.PaddingRight = UDim.new(0, 8)
	contentPad.PaddingTop = UDim.new(0, 2)
	contentPad.PaddingBottom = UDim.new(0, 4)
	contentPad.Parent = content

	local activeTab = "Quests"
	local latestState: Remotes.PlayerStatePayload? = nil

	local function _clearContent(): ()
		for _, child in ipairs(content:GetChildren()) do
			if not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
	end

	local function _render(): ()
		_clearContent()
		local state = latestState

		if activeTab == "Quests" then
			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 10)
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = content

			local totalQuests = #GadgetConfig.QUEST_ORDER
			local claimedCount = 0
			local readyCount = 0
			for _, qId in ipairs(GadgetConfig.QUEST_ORDER) do
				local def = GadgetConfig.QUESTS[qId]
				local qStatus = if state and state.quests then state.quests[qId] else nil
				local prog = if qStatus then qStatus.progress else 0
				local claimed = if qStatus then qStatus.claimed else false
				if claimed then
					claimedCount += 1
				elseif prog >= def.target then
					readyCount += 1
				end
			end
			local bonusPct = if state then state.friendBonusPercent else 0

			local statusHeader = Instance.new("Frame")
			statusHeader.Name = "ContractsStatusHeader"
			statusHeader.LayoutOrder = 0
			statusHeader.Size = UDim2.new(1, 0, 0, 56)
			statusHeader.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
			statusHeader.BackgroundTransparency = 0.1
			statusHeader.ZIndex = 34
			statusHeader.Parent = content
			Instance.new("UICorner", statusHeader).CornerRadius = UiTheme.RADII.MD

			local headerStroke = Instance.new("UIStroke")
			headerStroke.Color = UiTheme.COLORS.ACCENT_GOLD
			headerStroke.Thickness = UiTheme.STROKES.ACCENT
			headerStroke.Transparency = 0.18
			headerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			headerStroke.Parent = statusHeader

			local headerAccentBar = Instance.new("Frame")
			headerAccentBar.Name = "AccentBar"
			headerAccentBar.Size = UDim2.new(0, 4, 1, -14)
			headerAccentBar.Position = UDim2.fromOffset(8, 7)
			headerAccentBar.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
			headerAccentBar.BorderSizePixel = 0
			headerAccentBar.ZIndex = 35
			headerAccentBar.Parent = statusHeader
			Instance.new("UICorner", headerAccentBar).CornerRadius = UiTheme.RADII.SM

			local headerTitle = Instance.new("TextLabel")
			headerTitle.Name = "HeaderTitle"
			headerTitle.Size = UDim2.new(1, -220, 0, 20)
			headerTitle.Position = UDim2.fromOffset(20, 8)
			headerTitle.BackgroundTransparency = 1
			headerTitle.TextXAlignment = Enum.TextXAlignment.Left
			headerTitle.Font = Enum.Font.GothamBlack
			headerTitle.TextSize = 13
			headerTitle.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
			headerTitle.Text = "★ AUFTRAGS- & WOCHEN-FORTSCHRITT"
			headerTitle.TextTruncate = Enum.TextTruncate.AtEnd
			headerTitle.ZIndex = 35
			headerTitle.Parent = statusHeader

			local headerSub = Instance.new("TextLabel")
			headerSub.Name = "HeaderSubtitle"
			headerSub.Size = UDim2.new(1, -220, 0, 18)
			headerSub.Position = UDim2.fromOffset(20, 30)
			headerSub.BackgroundTransparency = 1
			headerSub.TextXAlignment = Enum.TextXAlignment.Left
			headerSub.Font = Enum.Font.GothamMedium
			headerSub.TextSize = 11
			headerSub.TextColor3 = UiTheme.COLORS.TEXT_DIM
			headerSub.Text = string.format(
				"◈ %d / %d abgeschlossen • %d abholbereit",
				claimedCount,
				totalQuests,
				readyCount
			)
			headerSub.TextTruncate = Enum.TextTruncate.AtEnd
			headerSub.ZIndex = 35
			headerSub.Parent = statusHeader

			local badgeRow = Instance.new("Frame")
			badgeRow.Name = "ProgressBadgeRow"
			badgeRow.Size = UDim2.fromOffset(188, 28)
			badgeRow.Position = UDim2.new(1, -198, 0.5, -14)
			badgeRow.BackgroundTransparency = 1
			badgeRow.ZIndex = 35
			badgeRow.Parent = statusHeader

			local badgeLayout = Instance.new("UIListLayout")
			badgeLayout.FillDirection = Enum.FillDirection.Horizontal
			badgeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			badgeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			badgeLayout.SortOrder = Enum.SortOrder.LayoutOrder
			badgeLayout.Padding = UDim.new(0, 6)
			badgeLayout.Parent = badgeRow

			local progressBadge = Instance.new("TextLabel")
			progressBadge.Name = "WeeklyProgressBadge"
			progressBadge.LayoutOrder = 1
			progressBadge.Size = UDim2.fromOffset(86, 26)
			progressBadge.BackgroundColor3 = UiTheme.COLORS.BG_VOID
			progressBadge.BackgroundTransparency = 0.08
			progressBadge.Font = Enum.Font.GothamBlack
			progressBadge.TextSize = 11
			progressBadge.TextColor3 = if claimedCount >= totalQuests
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.ACCENT_GOLD
			progressBadge.Text = string.format("✓ %d/%d", claimedCount, totalQuests)
			progressBadge.TextTruncate = Enum.TextTruncate.AtEnd
			progressBadge.ZIndex = 36
			progressBadge.Parent = badgeRow
			Instance.new("UICorner", progressBadge).CornerRadius = UiTheme.RADII.PILL

			local progressBadgeStroke = Instance.new("UIStroke")
			progressBadgeStroke.Color = if claimedCount >= totalQuests
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.ACCENT_GOLD
			progressBadgeStroke.Thickness = UiTheme.STROKES.HAIRLINE
			progressBadgeStroke.Transparency = 0.2
			progressBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			progressBadgeStroke.Parent = progressBadge

			local bonusBadge = Instance.new("TextLabel")
			bonusBadge.Name = "FriendBonusBadge"
			bonusBadge.LayoutOrder = 2
			bonusBadge.Size = UDim2.fromOffset(92, 26)
			bonusBadge.BackgroundColor3 = UiTheme.COLORS.BG_VOID
			bonusBadge.BackgroundTransparency = 0.08
			bonusBadge.Font = Enum.Font.GothamBlack
			bonusBadge.TextSize = 11
			bonusBadge.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
			bonusBadge.Text = string.format("⚡ +%d%%", bonusPct)
			bonusBadge.TextTruncate = Enum.TextTruncate.AtEnd
			bonusBadge.ZIndex = 36
			bonusBadge.Parent = badgeRow
			Instance.new("UICorner", bonusBadge).CornerRadius = UiTheme.RADII.PILL

			local bonusBadgeStroke = Instance.new("UIStroke")
			bonusBadgeStroke.Color = UiTheme.COLORS.ACCENT_CYAN
			bonusBadgeStroke.Thickness = UiTheme.STROKES.HAIRLINE
			bonusBadgeStroke.Transparency = 0.25
			bonusBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			bonusBadgeStroke.Parent = bonusBadge

			for idx, qId in ipairs(GadgetConfig.QUEST_ORDER) do
				local def = GadgetConfig.QUESTS[qId]
				local qStatus = if state and state.quests then state.quests[qId] else nil
				local prog = if qStatus then qStatus.progress else 0
				local claimed = if qStatus then qStatus.claimed else false
				local ready = prog >= def.target and not claimed

				local rowAccent = if claimed
					then UiTheme.COLORS.BG_ELEVATED
					elseif ready then UiTheme.COLORS.ACCENT_SUCCESS
					else UiTheme.COLORS.ACCENT_CYAN

				local row = UiTheme.createRarityCard(
					content,
					"Quest_" .. qId,
					rowAccent,
					UDim2.new(1, 0, 0, 76)
				)
				row.LayoutOrder = idx

				local titleLbl = Instance.new("TextLabel")
				titleLbl.Size = UDim2.new(1, -168, 0, 24)
				titleLbl.Position = UDim2.fromOffset(16, 10)
				titleLbl.BackgroundTransparency = 1
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Text = string.format(
					"%s (%d / %d) — Belohnung: +$%d",
					def.displayName,
					prog,
					def.target,
					def.rewardCash
				)
				titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titleLbl.TextSize = 14
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.Font = Enum.Font.GothamBlack
				titleLbl.ZIndex = 35
				titleLbl.Parent = row

				local barBg = Instance.new("Frame")
				barBg.Size = UDim2.new(1, -168, 0, 14)
				barBg.Position = UDim2.fromOffset(16, 44)
				barBg.BackgroundColor3 = UiTheme.COLORS.BG_VOID
				barBg.ZIndex = 35
				barBg.Parent = row
				Instance.new("UICorner", barBg).CornerRadius = UiTheme.RADII.SM

				local barStroke = Instance.new("UIStroke")
				barStroke.Color = UiTheme.COLORS.BG_ELEVATED
				barStroke.Thickness = UiTheme.STROKES.HAIRLINE
				barStroke.Parent = barBg

				local fill = Instance.new("Frame")
				fill.Size = UDim2.fromScale(math.clamp(prog / def.target, 0, 1), 1)
				fill.BackgroundColor3 = if claimed
					then UiTheme.COLORS.TEXT_DIM
					else UiTheme.COLORS.ACCENT_SUCCESS
				fill.BorderSizePixel = 0
				fill.ZIndex = 36
				fill.Parent = barBg
				Instance.new("UICorner", fill).CornerRadius = UiTheme.RADII.SM

				local claimBg = if claimed
					then UiTheme.COLORS.BG_PANEL
					elseif ready then UiTheme.COLORS.ACCENT_SUCCESS
					else UiTheme.COLORS.BG_ELEVATED
				local claimTxtColor = if ready
					then UiTheme.COLORS.BG_VOID
					else UiTheme.COLORS.TEXT_DIM
				local claimText = if claimed
					then "✓ ABGEHOLT"
					elseif ready then "★ ABHOLEN!"
					else "◆ IN ARBEIT"

				local claimBtn = UiTheme.createTacticalButton(
					row,
					"ClaimBtn",
					claimText,
					claimBg,
					claimTxtColor,
					UDim2.fromOffset(132, 42),
					claimBg
				)
				claimBtn.Position = UDim2.new(1, -144, 0.5, -21)
				claimBtn.TextSize = 13
				claimBtn.TextTruncate = Enum.TextTruncate.AtEnd
				claimBtn.ZIndex = 36
				claimBtn.Activated:Connect(function()
					if ready then
						Remotes.get("ClaimQuest"):FireServer(qId)
					end
				end)
			end

			local friendBtn = UiTheme.createTacticalButton(
				content,
				"InviteFriendBtn",
				string.format("⚡ FREUND EINLADEN (Aktiver Bonus: +%d%% Cash)", bonusPct),
				UiTheme.COLORS.ACCENT_CYAN,
				UiTheme.COLORS.BG_VOID,
				UDim2.new(1, 0, 0, 46),
				UiTheme.COLORS.ACCENT_CYAN
			)
			friendBtn.LayoutOrder = totalQuests + 1
			friendBtn.TextSize = 14
			friendBtn.TextTruncate = Enum.TextTruncate.AtEnd
			friendBtn.ZIndex = 35
			friendBtn.Activated:Connect(function()
				-- O73: Invite nur wenn erlaubt (CanSendGameInviteAsync), 5-s-Cooldown
				local nowClock = os.clock()
				if nowClock - _lastInvitePromptAt < 5 then
					return
				end
				_lastInvitePromptAt = nowClock
				task.spawn(function()
					local okCan, canInvite = pcall(function()
						return SocialService:CanSendGameInviteAsync(_localPlayer)
					end)
					if okCan and canInvite then
						pcall(function()
							SocialService:PromptGameInvite(_localPlayer)
						end)
					end
				end)
			end)
		elseif activeTab == "Codes" then
			local info = Instance.new("TextLabel")
			info.Size = UDim2.new(1, 0, 0, 36)
			info.BackgroundTransparency = 1
			info.Text =
				"Gib Promo-Codes aus TikTok & Launch-Clips ein (z. B. LAUNCH100, TIKTOK250):"
			info.TextColor3 = UiTheme.COLORS.TEXT_DIM
			info.TextSize = 13
			info.TextWrapped = true
			info.TextTruncate = Enum.TextTruncate.AtEnd
			info.Font = Enum.Font.GothamBold
			info.ZIndex = 34
			info.Parent = content

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, 0, 0, 50)
			box.Position = UDim2.fromOffset(0, 48)
			box.BackgroundColor3 = UiTheme.COLORS.BG_VOID
			box.PlaceholderText = "Code hier eintippen..."
			box.PlaceholderColor3 = UiTheme.COLORS.TEXT_DIM
			box.Text = ""
			box.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			box.TextSize = 18
			box.Font = Enum.Font.GothamBlack
			box.ClearTextOnFocus = false
			box.ZIndex = 34
			box.Parent = content
			Instance.new("UICorner", box).CornerRadius = UiTheme.RADII.MD

			local boxStroke = Instance.new("UIStroke")
			boxStroke.Color = UiTheme.COLORS.ACCENT_CYAN
			boxStroke.Thickness = UiTheme.STROKES.PANEL
			boxStroke.Transparency = 0.2
			boxStroke.Parent = box

			local boxPad = Instance.new("UIPadding")
			boxPad.PaddingLeft = UDim.new(0, 12)
			boxPad.PaddingRight = UDim.new(0, 12)
			boxPad.Parent = box

			local redeemBtn = UiTheme.createTacticalButton(
				content,
				"RedeemBtn",
				"CODE EINLÖSEN",
				UiTheme.COLORS.ACCENT_SUCCESS,
				UiTheme.COLORS.BG_VOID,
				UDim2.fromOffset(240, 48),
				UiTheme.COLORS.ACCENT_SUCCESS
			)
			redeemBtn.Position = UDim2.new(0.5, -120, 0, 114)
			redeemBtn.TextSize = 15
			redeemBtn.TextTruncate = Enum.TextTruncate.AtEnd
			redeemBtn.ZIndex = 35
			redeemBtn.Activated:Connect(function()
				if box.Text ~= "" then
					Remotes.get("RedeemCode"):FireServer(box.Text)
					box.Text = ""
				end
			end)
		elseif activeTab == "Settings" then
			local sfxLbl = Instance.new("TextLabel")
			sfxLbl.Size = UDim2.new(1, 0, 0, 28)
			sfxLbl.BackgroundTransparency = 1
			sfxLbl.Text =
				string.format("SFX-Lautstärke: %d%%", math.round(UiTheme.getSfxVolume() * 100))
			sfxLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			sfxLbl.TextSize = 15
			sfxLbl.TextTruncate = Enum.TextTruncate.AtEnd
			sfxLbl.Font = Enum.Font.GothamBlack
			sfxLbl.ZIndex = 34
			sfxLbl.Parent = content

			local volPresets = { 0, 0.5, 1.0 }
			for idx, val in ipairs(volPresets) do
				local isSelected = math.abs(UiTheme.getSfxVolume() - val) < 0.05
				local b = UiTheme.createTacticalButton(
					content,
					"VolPreset_" .. tostring(idx),
					string.format("%d%%", math.round(val * 100)),
					if isSelected then UiTheme.COLORS.ACCENT_CYAN else UiTheme.COLORS.BG_ELEVATED,
					if isSelected then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
					UDim2.fromOffset(150, 42),
					if isSelected then UiTheme.COLORS.ACCENT_CYAN else UiTheme.COLORS.BG_CARD
				)
				b.Position = UDim2.fromOffset(52 + (idx - 1) * 170, 42)
				b.TextSize = 14
				b.ZIndex = 35
				b.Activated:Connect(function()
					UiTheme.setSfxVolume(val)
					_render()
				end)
			end

			local lowGfx = UiTheme.isLowGraphics()
			local gfxBtn = UiTheme.createTacticalButton(
				content,
				"LowGfxBtn",
				if lowGfx then "Low-Graphics (Mobile): AN" else "Low-Graphics (Mobile): AUS",
				if lowGfx then UiTheme.COLORS.ACCENT_AMBER else UiTheme.COLORS.BG_ELEVATED,
				if lowGfx then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
				UDim2.fromOffset(340, 48),
				if lowGfx then UiTheme.COLORS.ACCENT_AMBER else UiTheme.COLORS.BG_CARD
			)
			gfxBtn.Position = UDim2.new(0.5, -170, 0, 114)
			gfxBtn.TextSize = 14
			gfxBtn.TextTruncate = Enum.TextTruncate.AtEnd
			gfxBtn.ZIndex = 35
			gfxBtn.Activated:Connect(function()
				UiTheme.setLowGraphics(not UiTheme.isLowGraphics())
				_render()
			end)
		end
	end

	local tabs = {
		{ id = "Quests", label = "★ Daily Quests" },
		{ id = "Codes", label = "◈ Promo-Codes" },
		{ id = "Settings", label = "⚙ Settings" },
	}
	local tabBtns: { [string]: TextButton } = {}
	for _, t in ipairs(tabs) do
		local isActive = t.id == activeTab
		local b = UiTheme.createTacticalButton(
			tabBar,
			"Tab_" .. t.id,
			t.label,
			if isActive then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.BG_ELEVATED,
			if isActive then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
			UDim2.fromOffset(188, 30),
			if isActive then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.BG_CARD
		)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 13
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.ZIndex = 34
		b.Activated:Connect(function()
			activeTab = t.id
			for id, btn in pairs(tabBtns) do
				local sel = id == activeTab
				btn.BackgroundColor3 = if sel
					then UiTheme.COLORS.ACCENT_SUCCESS
					else UiTheme.COLORS.BG_ELEVATED
				btn.TextColor3 = if sel then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN
				local st = btn:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = if sel then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.BG_CARD
				end
			end
			_render()
		end)
		tabBtns[t.id] = b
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

return QuestAndCodesModal
