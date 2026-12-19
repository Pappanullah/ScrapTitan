--!strict

-- O76 P6: drei Aufgaben als Karten, Codes auf einem zweiten Reiter.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

local QuestWindow = {}

local TEXTS: { [string]: { string } } = {
	CutParts8 = { "⚡", "Schneide 8 Teile" },
	SellCargo3 = { "⇄", "Verkaufe 3-mal" },
	DefeatTitan1 = { "★", "Besiege 1 Titan" },
}
local ICONS: { [string]: string } = {
	CutParts8 = "CutterPower",
	SellCargo3 = "Tyc_Passive",
	DefeatTitan1 = "Scav_CritChance",
}
local COLORS =
	{ UiTheme.COLORS.ACCENT_CYAN, UiTheme.COLORS.ACCENT_MAGENTA, UiTheme.COLORS.ACCENT_AMBER }

function QuestWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"AUFGABEN",
		UiTheme.COLORS.ACCENT_SUCCESS,
		UDim2.fromOffset(640, 350)
	)
	local body = shell.body

	local questPage = Instance.new("Frame")
	local codePage = Instance.new("Frame")
	local weekPage = Instance.new("Frame")
	local huntPage = Instance.new("Frame")
	for _, page in { questPage, weekPage, huntPage, codePage } do
		page.BackgroundTransparency = 1
		page.Position = UDim2.fromOffset(0, 56)
		page.Size = UDim2.new(1, 0, 1, -56)
		page.ZIndex = 33
		page.Parent = body
	end

	local cards = {}
	for index, questId in ipairs(GadgetConfig.QUEST_ORDER) do
		local def = GadgetConfig.QUESTS[questId]
		local text = TEXTS[questId] or { "✓", def.displayName }
		local card = WindowKit.box(questPage, UiTheme.COLORS.BG_CARD)
		card.Position = UDim2.new((index - 1) / 3, 4, 0, 0)
		card.Size = UDim2.new(1 / 3, -8, 1, -4)
		WindowKit.outline(card)
		local head = WindowKit.box(card, COLORS[index] or UiTheme.COLORS.ACCENT_SUCCESS)
		head.Position = UDim2.fromOffset(8, 8)
		head.Size = UDim2.new(1, -16, 0, 52)
		head.ClipsDescendants = true
		StudsUiKit.createSunburst(
			head,
			(COLORS[index] or UiTheme.COLORS.ACCENT_SUCCESS):Lerp(Color3.new(1, 1, 1), 0.35),
			0.35,
			34
		)
		if not ShopIcons.draw(head, ICONS[questId] or "", -2) then
			WindowKit.label(head, text[1], 36, 4, 44)
		end
		WindowKit.label(card, text[2], 19, 66, 26)
		local progress = WindowKit.label(card, "", 24, UiTheme.phoneSize(94, 90), 28)
		WindowKit.label(card, "$" .. tostring(def.rewardCash), 22, UiTheme.phoneSize(124, 116), 24).TextColor3 =
			UiTheme.COLORS.ACCENT_SUCCESS
		local track = WindowKit.box(card, UiTheme.COLORS.BG_VOID)
		track.Position = UDim2.fromOffset(12, UiTheme.phoneSize(152, 144))
		track.Size = UDim2.new(1, -24, 0, 12)
		local fill = WindowKit.box(track, UiTheme.COLORS.ACCENT_SUCCESS)
		fill.Size = UDim2.fromScale(0, 1)
		fill.ZIndex = track.ZIndex + 1
		local button = WindowKit.button(card, "", UiTheme.COLORS.BG_ELEVATED)
		-- 56: am flachen Handy bleiben davon noch 48 fuer den Daumen
		button.Position = UDim2.new(0, 8, 1, UiTheme.phoneSize(-60, -56))
		button.Size = UDim2.new(1, -16, 0, UiTheme.phoneSize(56, 52))
		StudsUiKit.applyButtonGloss(button, 0.7)
		StudsUiKit.attachMotion(button)
		button.Activated:Connect(function()
			Remotes.get("ClaimQuest"):FireServer(questId)
		end)
		cards[questId] = { progress = progress, button = button, fill = fill }
	end

	local weekDef = GadgetConfig.QUESTS.WeeklyTitan
	local weekCard = WindowKit.box(weekPage, UiTheme.COLORS.BG_CARD)
	weekCard.Position = UDim2.fromOffset(4, 0)
	weekCard.Size = UDim2.new(1, -8, 1, -4)
	WindowKit.outline(weekCard)
	local weekHead = WindowKit.box(weekCard, UiTheme.COLORS.ACCENT_AMBER)
	weekHead.Position = UDim2.fromOffset(8, 8)
	weekHead.Size = UDim2.new(1, -16, 0, 52)
	weekHead.ClipsDescendants = true
	StudsUiKit.createSunburst(
		weekHead,
		UiTheme.COLORS.ACCENT_AMBER:Lerp(Color3.new(1, 1, 1), 0.35),
		0.35,
		34
	)
	ShopIcons.draw(weekHead, "Scav_CritChance", -2)
	-- Bild rechts, damit es die Restzeit links nicht bedraengt
	local weekIcon = weekHead:FindFirstChild("Icon")
	if weekIcon and weekIcon:IsA("GuiObject") then
		weekIcon.Position = UDim2.new(1, -44, 0, -2)
	end
	WindowKit.label(weekCard, weekDef.displayName, 24, 66, 28)
	local weekProgress = WindowKit.label(weekCard, "", 24, UiTheme.phoneSize(96, 92), 28)
	WindowKit.label(
		weekCard,
		string.format("$%d + %d Talent-Punkte", weekDef.rewardCash, weekDef.skillPoints or 1),
		22,
		UiTheme.phoneSize(126, 118),
		24
	).TextColor3 =
		UiTheme.COLORS.ACCENT_SUCCESS
	local weekTrack = WindowKit.box(weekCard, UiTheme.COLORS.BG_VOID)
	weekTrack.Position = UDim2.fromOffset(12, UiTheme.phoneSize(154, 146))
	weekTrack.Size = UDim2.new(1, -24, 0, 12)
	local weekFill = WindowKit.box(weekTrack, UiTheme.COLORS.ACCENT_SUCCESS)
	weekFill.Size = UDim2.fromScale(0, 1)
	weekFill.ZIndex = weekTrack.ZIndex + 1
	local weekLeft = WindowKit.label(weekHead, "", 20, 14, 24)
	weekLeft.Position = UDim2.fromOffset(16, 14)
	weekLeft.Size = UDim2.new(0.6, 0, 0, 24)
	weekLeft.TextXAlignment = Enum.TextXAlignment.Left
	local weekButton = WindowKit.button(weekCard, "", UiTheme.COLORS.BG_ELEVATED)
	weekButton.Position = UDim2.new(0.2, 0, 1, UiTheme.phoneSize(-60, -56))
	weekButton.Size = UDim2.new(0.6, 0, 0, UiTheme.phoneSize(56, 52))
	weekButton.Activated:Connect(function()
		Remotes.get("ClaimQuest"):FireServer("WeeklyTitan")
	end)
	cards.WeeklyTitan = { progress = weekProgress, button = weekButton, fill = weekFill }

	local huntCard = WindowKit.box(huntPage, UiTheme.COLORS.BG_CARD)
	huntCard.Position = UDim2.fromOffset(4, 0)
	huntCard.Size = UDim2.new(1, -8, 1, -4)
	WindowKit.outline(huntCard)
	local huntHead = WindowKit.box(huntCard, UiTheme.COLORS.BG_PANEL)
	huntHead.Position = UDim2.fromOffset(8, 8)
	huntHead.Size = UDim2.new(1, -16, 0, 52)
	huntHead.ClipsDescendants = true
	StudsUiKit.createSunburst(huntHead, StudsUiKit.PALETTE.ACCENT_GOLD, 0.45, 34)
	ShopIcons.draw(huntHead, "GoldScrew", -2)
	WindowKit.label(huntCard, "Versteckte Goldschrauben", 24, 66, 28)
	local huntProgress = WindowKit.label(huntCard, "", 24, 96, 28)
	WindowKit.label(
		huntCard,
		string.format("$%d je Fund, $%d für alle", GoldScrews.REWARD, GoldScrews.ALL_REWARD),
		22,
		126,
		24
	).TextColor3 =
		UiTheme.COLORS.ACCENT_SUCCESS
	local huntTrack = WindowKit.box(huntCard, UiTheme.COLORS.BG_VOID)
	huntTrack.Position = UDim2.fromOffset(12, 154)
	huntTrack.Size = UDim2.new(1, -24, 0, 12)
	local huntFill = WindowKit.box(huntTrack, UiTheme.COLORS.ACCENT_GOLD)
	huntFill.Size = UDim2.fromScale(0, 1)
	huntFill.ZIndex = huntTrack.ZIndex + 1
	local huntHint = WindowKit.label(huntCard, "3 Schrauben: Roboter-Freund!", 20, 180, 26)
	huntHint.TextColor3 = UiTheme.COLORS.TEXT_DIM

	local box = Instance.new("TextBox")
	box.Position = UDim2.new(0.1, 0, 0, 20)
	box.Size = UDim2.new(0.8, 0, 0, 60)
	box.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	box.Font = Enum.Font.FredokaOne
	box.PlaceholderText = "Code hier eingeben"
	box.Text = ""
	box.TextSize = UiTheme.phoneSize(24, 28)
	box.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	box.ClearTextOnFocus = false
	box.ZIndex = 35
	box.Parent = codePage
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)
	WindowKit.outline(box)
	local redeem = WindowKit.button(codePage, "Einlösen", UiTheme.COLORS.ACCENT_SUCCESS)
	redeem.TextSize = UiTheme.phoneSize(20, 28)
	redeem.Position = UDim2.new(0.25, 0, 0, 100)
	redeem.Size = UDim2.new(0.5, 0, 0, 60)
	redeem.Activated:Connect(function()
		if box.Text ~= "" then
			Remotes.get("RedeemCode"):FireServer(box.Text)
			box.Text = ""
		else
			-- leeres Feld: gleich hineinschreiben lassen statt nichts zu tun
			box:CaptureFocus()
		end
	end)

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
		local daysLeft = 7 - (math.floor(os.time() / 86400) + 3) % 7
		weekLeft.Text = if daysLeft == 1
			then "Endet heute"
			else string.format("Noch %d Tage", daysLeft)
		local total = #GoldScrews.POSITIONS
		local mask = Players.LocalPlayer:GetAttribute("Screws")
		local found = 0
		for i = 1, total do
			if type(mask) == "number" and bit32.btest(mask, bit32.lshift(1, i - 1)) then
				found += 1
			end
		end
		huntProgress.Text = string.format("%d / %d", found, total)
		huntFill.Size = UDim2.fromScale(found / total, 1)
		huntFill.Visible = found > 0
		-- wer die dritte Schraube hat, bekommt den Freund schon: das steht dann auch so da
		huntHint.Text = if found >= 3
			then "✓ Roboter-Freund freigeschaltet!"
			else "3 Schrauben: Roboter-Freund!"
		huntHint.TextColor3 = if found >= 3
			then UiTheme.COLORS.ACCENT_SUCCESS
			else UiTheme.COLORS.TEXT_DIM
		for questId, card in cards do
			local def = GadgetConfig.QUESTS[questId]
			local status = if latest and latest.quests then latest.quests[questId] else nil
			local done = if status then math.min(status.progress, def.target) else 0
			local claimed = status ~= nil and status.claimed
			local ready = done >= def.target and not claimed
			card.progress.Text = string.format("%d / %d", done, def.target)
			card.fill.Size = UDim2.fromScale(math.clamp(done / math.max(1, def.target), 0, 1), 1)
			card.fill.Visible = done > 0
			card.button.Text = if claimed
				then "✓ Fertig"
				elseif ready then "Abholen!"
				else "noch nicht"
			card.button.BackgroundTransparency = if ready or claimed then 0 else 1
			card.button.Interactable = ready
			-- blass, damit es nicht wie ein Knopf aussieht
			card.button.TextColor3 = if ready or claimed
				then UiTheme.COLORS.TEXT_MAIN
				else UiTheme.COLORS.TEXT_DIM
			for _, part in card.button:GetDescendants() do
				if part:IsA("UIStroke") then
					part.Enabled = ready or claimed
				elseif part:IsA("Frame") then
					part.Visible = ready or claimed
				end
			end
			card.button.BackgroundColor3 = if ready
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
		end
	end

	local choose = WindowKit.tabs(
		body,
		{ "HEUTE", "WOCHE", "SUCHE", "CODE" },
		UiTheme.COLORS.ACCENT_SUCCESS,
		function(index: number)
			questPage.Visible = index == 1
			weekPage.Visible = index == 2
			huntPage.Visible = index == 3
			codePage.Visible = index == 4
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

return QuestWindow
