--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local QuestAndCodesModal = {}
local _localPlayer = Players.LocalPlayer

function QuestAndCodesModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "QUESTS, CODES & SETTINGS", UiTheme.COLORS.GREEN, UDim2.fromOffset(620, 420))
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, 36)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabBar

	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, 0, 1, -44)
	content.Position = UDim2.fromOffset(0, 44)
	content.BackgroundTransparency = 1
	content.Parent = body

	local activeTab = "Quests"
	local latestState: Remotes.PlayerStatePayload? = nil

	local function _clearContent(): ()
		for _, child in ipairs(content:GetChildren()) do
			child:Destroy()
		end
	end

	local function _render(): ()
		_clearContent()
		local state = latestState

		if activeTab == "Quests" then
			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 10)
			layout.Parent = content

			for _, qId in ipairs(GadgetConfig.QUEST_ORDER) do
				local def = GadgetConfig.QUESTS[qId]
				local qStatus = if state and state.quests then state.quests[qId] else nil
				local prog = if qStatus then qStatus.progress else 0
				local claimed = if qStatus then qStatus.claimed else false
				local ready = prog >= def.target and not claimed

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 72)
				row.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				row.Parent = content
				UiTheme.stylePanel(row, if ready then UiTheme.COLORS.GREEN else nil, 10)

				local titleLbl = Instance.new("TextLabel")
				titleLbl.Size = UDim2.new(1, -160, 0, 26)
				titleLbl.Position = UDim2.fromOffset(12, 8)
				titleLbl.BackgroundTransparency = 1
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.Text = string.format("%s (%d / %d) — Belohnung: +$%d", def.displayName, prog, def.target, def.rewardCash)
				titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titleLbl.TextScaled = true
				titleLbl.Font = Enum.Font.GothamBold
				titleLbl.Parent = row

				local barBg = Instance.new("Frame")
				barBg.Size = UDim2.new(1, -160, 0, 12)
				barBg.Position = UDim2.fromOffset(12, 42)
				barBg.BackgroundColor3 = UiTheme.COLORS.BG_DARK
				barBg.Parent = row
				Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 6)

				local fill = Instance.new("Frame")
				fill.Size = UDim2.fromScale(math.clamp(prog / def.target, 0, 1), 1)
				fill.BackgroundColor3 = UiTheme.COLORS.GREEN
				fill.Parent = barBg
				Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

				local claimBtn = Instance.new("TextButton")
				claimBtn.Size = UDim2.fromOffset(126, 40)
				claimBtn.Position = UDim2.new(1, -138, 0.5, -20)
				claimBtn.BackgroundColor3 = if claimed then UiTheme.COLORS.BG_PANEL elseif ready then UiTheme.COLORS.GREEN else Color3.fromRGB(65, 72, 86)
				claimBtn.Text = if claimed then "ABGEHOLT" elseif ready then "ABHOLEN!" else "IN ARBEIT"
				claimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				claimBtn.TextScaled = true
				claimBtn.Font = Enum.Font.GothamBold
				claimBtn.Parent = row
				Instance.new("UICorner", claimBtn).CornerRadius = UDim.new(0, 8)
				UiTheme.addButtonJuice(claimBtn)
				claimBtn.Activated:Connect(function()
					if ready then
						Remotes.get("ClaimQuest"):FireServer(qId)
					end
				end)
			end

			local friendBtn = Instance.new("TextButton")
			friendBtn.Size = UDim2.new(1, 0, 0, 44)
			friendBtn.BackgroundColor3 = Color3.fromRGB(55, 120, 210)
			local bonusPct = if state then state.friendBonusPercent else 0
			friendBtn.Text = string.format("FREUND EINLADEN (Aktiver Bonus: +%d%% Cash)", bonusPct)
			friendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			friendBtn.TextScaled = true
			friendBtn.Font = Enum.Font.GothamBold
			friendBtn.Parent = content
			Instance.new("UICorner", friendBtn).CornerRadius = UDim.new(0, 8)
			UiTheme.addButtonJuice(friendBtn)
			friendBtn.Activated:Connect(function()
				pcall(function()
					SocialService:PromptGameInvite(_localPlayer)
				end)
			end)
		elseif activeTab == "Codes" then
			local info = Instance.new("TextLabel")
			info.Size = UDim2.new(1, 0, 0, 32)
			info.BackgroundTransparency = 1
			info.Text = "Gib Promo-Codes aus TikTok & Launch-Clips ein (z. B. LAUNCH100, TIKTOK250):"
			info.TextColor3 = UiTheme.COLORS.TEXT_DIM
			info.TextScaled = true
			info.Font = Enum.Font.Gotham
			info.Parent = content

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, 0, 0, 48)
			box.Position = UDim2.fromOffset(0, 46)
			box.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			box.PlaceholderText = "Code hier eintippen..."
			box.Text = ""
			box.TextColor3 = Color3.fromRGB(255, 255, 255)
			box.TextSize = 20
			box.Font = Enum.Font.GothamBold
			box.Parent = content
			UiTheme.stylePanel(box, UiTheme.COLORS.CYAN, 8)

			local redeemBtn = Instance.new("TextButton")
			redeemBtn.Size = UDim2.fromOffset(220, 46)
			redeemBtn.Position = UDim2.new(0.5, -110, 0, 110)
			redeemBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
			redeemBtn.Text = "CODE EINLÖSEN"
			redeemBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			redeemBtn.TextScaled = true
			redeemBtn.Font = Enum.Font.GothamBold
			redeemBtn.Parent = content
			Instance.new("UICorner", redeemBtn).CornerRadius = UDim.new(0, 8)
			UiTheme.addButtonJuice(redeemBtn)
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
			sfxLbl.Text = string.format("SFX-Lautstärke: %d%%", math.round(UiTheme.getSfxVolume() * 100))
			sfxLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			sfxLbl.TextScaled = true
			sfxLbl.Font = Enum.Font.GothamBold
			sfxLbl.Parent = content

			local volPresets = { 0, 0.5, 1.0 }
			for idx, val in ipairs(volPresets) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.fromOffset(140, 40)
				b.Position = UDim2.fromOffset(50 + (idx - 1) * 165, 40)
				b.BackgroundColor3 = if math.abs(UiTheme.getSfxVolume() - val) < 0.05 then UiTheme.COLORS.CYAN else UiTheme.COLORS.BG_CARD
				b.Text = string.format("%d%%", math.round(val * 100))
				b.TextColor3 = Color3.fromRGB(255, 255, 255)
				b.TextScaled = true
				b.Font = Enum.Font.GothamBold
				b.Parent = content
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
				UiTheme.addButtonJuice(b)
				b.Activated:Connect(function()
					UiTheme.setSfxVolume(val)
					_render()
				end)
			end

			local gfxBtn = Instance.new("TextButton")
			gfxBtn.Size = UDim2.fromOffset(320, 48)
			gfxBtn.Position = UDim2.new(0.5, -160, 0, 110)
			gfxBtn.BackgroundColor3 = if UiTheme.isLowGraphics() then UiTheme.COLORS.OCHRE else UiTheme.COLORS.BG_CARD
			gfxBtn.Text = if UiTheme.isLowGraphics() then "Low-Graphics (Mobile): AN" else "Low-Graphics (Mobile): AUS"
			gfxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			gfxBtn.TextScaled = true
			gfxBtn.Font = Enum.Font.GothamBold
			gfxBtn.Parent = content
			Instance.new("UICorner", gfxBtn).CornerRadius = UDim.new(0, 8)
			UiTheme.addButtonJuice(gfxBtn)
			gfxBtn.Activated:Connect(function()
				UiTheme.setLowGraphics(not UiTheme.isLowGraphics())
				_render()
			end)
		end
	end

	local tabs = {
		{ id = "Quests", label = "Daily Quests" },
		{ id = "Codes", label = "Promo-Codes" },
		{ id = "Settings", label = "Settings" },
	}
	local tabBtns: { [string]: TextButton } = {}
	for _, t in ipairs(tabs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(180, 34)
		b.BackgroundColor3 = if t.id == activeTab then UiTheme.COLORS.GREEN else UiTheme.COLORS.BG_CARD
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
				btn.BackgroundColor3 = if id == activeTab then UiTheme.COLORS.GREEN else UiTheme.COLORS.BG_CARD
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
