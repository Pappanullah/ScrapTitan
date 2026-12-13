--!strict

-- O76 P6: drei Aufgaben als Karten, Codes auf einem zweiten Reiter.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))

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
	for _, page in { questPage, codePage } do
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
		if not ShopIcons.draw(head, ICONS[questId] or "", -2) then
			WindowKit.label(head, text[1], 36, 4, 44)
		end
		WindowKit.label(card, text[2], 19, 66, 26)
		local progress = WindowKit.label(card, "", 24, 94, 28)
		WindowKit.label(card, "$" .. tostring(def.rewardCash), 22, 124, 24).TextColor3 =
			UiTheme.COLORS.ACCENT_SUCCESS
		local track = WindowKit.box(card, UiTheme.COLORS.BG_VOID)
		track.Position = UDim2.fromOffset(12, 152)
		track.Size = UDim2.new(1, -24, 0, 12)
		local fill = WindowKit.box(track, UiTheme.COLORS.ACCENT_SUCCESS)
		fill.Size = UDim2.fromScale(0, 1)
		fill.ZIndex = track.ZIndex + 1
		local button = WindowKit.button(card, "", UiTheme.COLORS.BG_ELEVATED)
		button.Position = UDim2.new(0, 8, 1, -56)
		button.Size = UDim2.new(1, -16, 0, 50)
		button.Activated:Connect(function()
			Remotes.get("ClaimQuest"):FireServer(questId)
		end)
		cards[questId] = { progress = progress, button = button, fill = fill }
	end

	local box = Instance.new("TextBox")
	box.Position = UDim2.new(0.1, 0, 0, 20)
	box.Size = UDim2.new(0.8, 0, 0, 60)
	box.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	box.Font = Enum.Font.FredokaOne
	box.PlaceholderText = "Code hier eingeben"
	box.Text = ""
	box.TextSize = 24
	box.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	box.ClearTextOnFocus = false
	box.ZIndex = 35
	box.Parent = codePage
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)
	WindowKit.outline(box)
	local redeem = WindowKit.button(codePage, "Einlösen", UiTheme.COLORS.ACCENT_SUCCESS)
	redeem.Position = UDim2.new(0.25, 0, 0, 100)
	redeem.Size = UDim2.new(0.5, 0, 0, 60)
	redeem.Activated:Connect(function()
		if box.Text ~= "" then
			Remotes.get("RedeemCode"):FireServer(box.Text)
			box.Text = ""
		end
	end)

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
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
				else "Läuft"
			card.button.BackgroundColor3 = if ready
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
		end
	end

	local choose = WindowKit.tabs(
		body,
		{ "AUFGABEN", "CODE" },
		UiTheme.COLORS.ACCENT_SUCCESS,
		function(index: number)
			questPage.Visible = index == 1
			codePage.Visible = index == 2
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
