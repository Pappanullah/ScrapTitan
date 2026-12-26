--!strict

-- O76 P6: drei Faehigkeiten-Wege und der Neustart.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local StudsUi = require(ui:WaitForChild("StudsUi"))

local SkillWindow = {}

local TEXTS: { [string]: { string } } = {
	Scav_CutSpeed = { "Flinke Säge", "15% schneller schneiden" },
	Scav_CritChance = { "Volltreffer", "Manchmal doppelt stark" },
	Scav_MutationLuck = { "Glückspilz", "Mehr seltene Teile" },
	Scav_DoubleDrop = { "Doppelt", "Manchmal zwei Teile" },
	Phan_Cooldown = { "Doppelsprung", "Zweimal springen" },
	Phan_StealthDur = { "Beute-Sog", "Magnet reicht weiter" },
	Phan_VaultBreak = { "Boss-Jäger", "Stark gegen Krabben" },
	Phan_CoreSpeed = { "Starke Beine", "Schneller mit Kern" },
	Tyc_Passive = { "Mietgeld", "15% mehr vom Dock" },
	Tyc_TurretPower = { "Händler", "10% mehr beim Verkauf" },
	Tyc_Overcharge = { "Krabben-Prämie", "Mehr Geld pro Krabbe" },
	Tyc_BonusSocket = { "Extra Platz", "Vierter Kern am Dock" },
}
local PATH_TABS = { "SAMMELN", "TRICKS", "GELD", "NEUSTART" }

function SkillWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"TALENTE",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(700, 350)
	)
	-- Studs-Stil (Welle 8): Rahmen, X-Knopf und Reiter aus den eigenen Bildern; fehlt ein Bild, bleibt der alte Look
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

	local points = WindowKit.label(body, "", 18, 56, 24)

	local pages: { Frame } = {}
	for index = 1, #PATH_TABS do
		local page = Instance.new("Frame")
		page.BackgroundTransparency = 1
		page.Position = UDim2.fromOffset(0, 84)
		page.Size = UDim2.new(1, 0, 1, UiTheme.phoneSize(-84, -88))
		page.ZIndex = 33
		page.Parent = body
		pages[index] = page
	end

	local nodes = {}
	for pathIndex, pathName in ipairs(SkillTreeConfig.PATHS) do
		for _, node in ipairs(SkillTreeConfig.NODES) do
			if node.path ~= pathName then
				continue
			end
			local text = TEXTS[node.id] or { node.name, node.desc }
			local card = WindowKit.box(pages[pathIndex], UiTheme.COLORS.BG_CARD)
			card.Position = UDim2.new((node.tier - 1) * 0.25, 4, 0, 0)
			card.Size = UDim2.new(0.25, -8, 1, UiTheme.phoneSize(-4, -16))
			WindowKit.outline(card)
			local cardSkin = if studsWindow then StudsUi.skin(card, "karte_01", 230) else nil
			if not ShopIcons.draw(card, node.id, 6) then
				WindowKit.label(card, tostring(node.tier), 34, 8, 36).TextColor3 =
					UiTheme.COLORS.ACCENT_CYAN
			end
			WindowKit.label(card, text[1], 20, UiTheme.phoneSize(62, 56), 28)
			WindowKit.label(card, text[2], 16, UiTheme.phoneSize(92, 84), 40)
			local button = WindowKit.button(card, "", UiTheme.COLORS.BG_ELEVATED)
			button.Position = UDim2.new(0, 8, 1, UiTheme.phoneSize(-60, -60))
			button.Size = UDim2.new(1, -16, 0, UiTheme.phoneSize(52, 54))
			button.TextSize = UiTheme.phoneSize(17, 19)
			button.Activated:Connect(function()
				Remotes.get("UnlockSkill"):FireServer(node.id)
			end)
			if cardSkin then
				StudsUi.inset(card, 12)
				StudsUi.cardButton(button, UiTheme.COLORS.INK, 54)
			end
			nodes[node.id] = { button = button, node = node }
		end
	end

	local rebirthPage = pages[4]
	local rank = WindowKit.label(rebirthPage, "", 22, 0, 26)
	WindowKit.label(
		rebirthPage,
		"35% mehr Geld für immer + 2 Punkte",
		20,
		UiTheme.phoneSize(28, 24),
		26
	).TextColor3 =
		UiTheme.COLORS.ACCENT_SUCCESS
	WindowKit.label(
		rebirthPage,
		"Dein Geld und deine Upgrades fangen neu an.",
		UiTheme.phoneSize(17, 18),
		UiTheme.phoneSize(54, 48),
		24
	)
	local rebirth = WindowKit.button(rebirthPage, "", UiTheme.COLORS.ACCENT_MAGENTA)
	rebirth.Position = UDim2.new(0.2, 0, 0, UiTheme.phoneSize(84, 76))
	rebirth.Size = UDim2.new(0.6, 0, 0, UiTheme.phoneSize(56, 52))
	WindowKit.confirmClick(rebirth, function()
		Remotes.get("RequestRebirth"):FireServer()
	end)
	local respec = WindowKit.button(
		rebirthPage,
		string.format("Talente zurück $%d", SkillTreeConfig.RESPEC_COST),
		UiTheme.COLORS.BG_ELEVATED
	)
	respec.Position = UDim2.new(0.2, 0, 0, UiTheme.phoneSize(148, 134))
	respec.Size = UDim2.new(0.6, 0, 0, UiTheme.phoneSize(48, 52))
	respec.TextSize = UiTheme.phoneSize(17, 20)
	WindowKit.confirmClick(respec, function()
		Remotes.get("RespecSkills"):FireServer()
	end)

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
		local state = latest
		local sp = if state then state.skillPoints or 0 else 0
		local unlocked = if state and state.unlockedSkills then state.unlockedSkills else {}
		points.Text = if sp > 0
			then string.format("Punkte: %d", sp)
			else "Punkte: 0 – hol einen Titan-Kern!"
		for id, entry in nodes do
			local has = unlocked[id] == true
			local open = entry.node.prereq == nil or unlocked[entry.node.prereq :: string] == true
			local ready = not has and open and sp >= entry.node.cost
			local before = entry.node.prereq and TEXTS[entry.node.prereq :: string]
			entry.button.Text = if has
				then "Hast du"
				elseif ready then "1 Punkt"
				elseif open then "fehlt 1 Punkt"
				else "erst " .. (if before then before[1] else "davor")
			entry.button.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
			WindowKit.setClickable(
				entry.button,
				ready,
				if has then UiTheme.COLORS.ACCENT_GOLD else nil
			)
		end

		local count = if state then state.rebirths or 0 else 0
		local cash = if state then state.cash else 0
		rank.Text = string.format("Neustarts: %d / %d", count, SkillTreeConfig.MAX_REBIRTH)
		if count >= SkillTreeConfig.MAX_REBIRTH then
			rebirth.Text = "Höchster Rang"
			rebirth.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		else
			local cost = SkillTreeConfig.getRebirthCost(count)
			rebirth.Text = if cash >= cost
				then "Neustart $" .. WindowKit.money(cost)
				else "noch $" .. WindowKit.money(cost - cash)
			rebirth.BackgroundColor3 = if cash >= cost
				then UiTheme.COLORS.ACCENT_MAGENTA
				else UiTheme.COLORS.BG_ELEVATED
		end
	end

	local studsTabs: { [number]: (active: boolean) -> () } = {}
	local choose = WindowKit.tabs(
		body,
		PATH_TABS,
		UiTheme.COLORS.ACCENT_CYAN,
		function(index: number)
			for i, page in ipairs(pages) do
				page.Visible = i == index
			end
			points.Visible = index < 4
			for i, setTab in studsTabs do
				setTab(i == index)
			end
		end
	)
	if studsWindow then
		studsTabs = StudsUi.skinTabs(body, #PATH_TABS, UiTheme.COLORS.INK, UiTheme.COLORS.TEXT_MAIN)
	end
	choose(1)

	return {
		setVisible = function(visible: boolean): ()
			if visible then
				choose(1)
				render()
			end
			shell.setVisible(visible)
		end,
		isVisible = shell.isVisible,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latest = state
			if shell.isVisible() then
				render()
			end
		end,
	}
end

return SkillWindow
