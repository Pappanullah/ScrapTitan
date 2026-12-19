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
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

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
		-- Visuelle Verbindungspfeile zwischen Tier 1 -> 2 -> 3 -> 4
		for step = 1, 3 do
			local conn = Instance.new("Frame")
			conn.Name = "TierArrow_" .. tostring(step)
			conn.AnchorPoint = Vector2.new(0.5, 0.5)
			conn.Position = UDim2.fromScale(step * 0.25, 0.5)
			conn.Size = UDim2.fromOffset(14, 8)
			conn.BackgroundColor3 = StudsUiKit.PALETTE.ACCENT_SCREW
			conn.BorderSizePixel = 0
			conn.ZIndex = 36
			conn.Parent = pages[pathIndex]
			Instance.new("UICorner", conn).CornerRadius = UDim.new(0, 4)
			StudsUiKit.addOutline(conn, 1.5)
		end
		for _, node in ipairs(SkillTreeConfig.NODES) do
			if node.path ~= pathName then
				continue
			end
			local text = TEXTS[node.id] or { node.name, node.desc }
			local card = WindowKit.box(pages[pathIndex], UiTheme.COLORS.BG_CARD)
			card.Position = UDim2.new((node.tier - 1) * 0.25, 4, 0, 0)
			card.Size = UDim2.new(0.25, -8, 1, UiTheme.phoneSize(-4, -16))
			WindowKit.outline(card)
			if not ShopIcons.draw(card, node.id, 6) then
				WindowKit.label(card, tostring(node.tier), 34, 8, 36).TextColor3 =
					UiTheme.COLORS.ACCENT_CYAN
			end
			WindowKit.label(card, text[1], 20, UiTheme.phoneSize(62, 56), 28)
			WindowKit.label(card, text[2], 16, UiTheme.phoneSize(92, 84), 40)
			local button = WindowKit.button(card, "", UiTheme.COLORS.BG_ELEVATED)
			button.Position = UDim2.new(0, 8, 1, UiTheme.phoneSize(-60, -52))
			button.Size = UDim2.new(1, -16, 0, UiTheme.phoneSize(52, 44))
			button.TextSize = UiTheme.phoneSize(17, 19)
			button.Activated:Connect(function()
				Remotes.get("UnlockSkill"):FireServer(node.id)
			end)
			nodes[node.id] = { button = button, node = node }
		end
	end

	local rebirthPage = pages[4]
	-- Now -> Next Vergleichskarten (Referenz: mockup_06_rebirth_pass_menu)
	local nowCard = WindowKit.box(rebirthPage, StudsUiKit.PALETTE.BG_PANEL)
	nowCard.Name = "NowCard"
	nowCard.Position = UDim2.fromScale(0.06, 0)
	nowCard.Size = UDim2.new(0.38, 0, 0, UiTheme.phoneSize(76, 66))
	nowCard.ZIndex = 34
	WindowKit.outline(nowCard)
	local nowTag = WindowKit.label(nowCard, "JETZT", 14, 4, 16)
	nowTag.TextColor3 = StudsUiKit.PALETTE.TEXT_DIM
	local rank = WindowKit.label(nowCard, "", 20, 20, 26)
	local nowBonus = WindowKit.label(nowCard, "", 16, 46, 20)
	nowBonus.TextColor3 = StudsUiKit.PALETTE.TEXT_DIM

	local arrowLbl = WindowKit.label(rebirthPage, "→", 36, UiTheme.phoneSize(18, 12), 40)
	arrowLbl.Position = UDim2.new(0.45, 0, 0, UiTheme.phoneSize(18, 12))
	arrowLbl.Size = UDim2.new(0.1, 0, 0, 40)
	arrowLbl.TextColor3 = StudsUiKit.PALETTE.ACCENT_REBIRTH

	local nextCard = WindowKit.box(rebirthPage, StudsUiKit.PALETTE.ACCENT_REBIRTH)
	nextCard.Name = "NextCard"
	nextCard.ClipsDescendants = true
	nextCard.Position = UDim2.fromScale(0.56, 0)
	nextCard.Size = UDim2.new(0.38, 0, 0, UiTheme.phoneSize(76, 66))
	nextCard.ZIndex = 34
	WindowKit.outline(nextCard)
	StudsUiKit.createSunburst(nextCard, Color3.fromRGB(255, 160, 220), 0.2, 34)
	local nextTag = WindowKit.label(nextCard, "NÄCHSTER", 14, 4, 16)
	nextTag.ZIndex = 36
	local nextRank = WindowKit.label(nextCard, "", 20, 20, 26)
	nextRank.ZIndex = 36
	nextRank.TextStrokeTransparency = 0.1
	local nextBonus = WindowKit.label(nextCard, "", 15, 46, 20)
	nextBonus.ZIndex = 36
	nextBonus.TextStrokeTransparency = 0.15

	-- 2-Spalten-Info-Box (Referenz: mockup_06_rebirth_pass_menu)
	local keepBox = WindowKit.box(rebirthPage, StudsUiKit.PALETTE.BG_PANEL)
	keepBox.Position = UDim2.new(0.06, 0, 0, UiTheme.phoneSize(80, 70))
	keepBox.Size = UDim2.new(0.42, 0, 0, UiTheme.phoneSize(40, 34))
	keepBox.ZIndex = 34
	WindowKit.outline(keepBox)
	local keepLbl = WindowKit.label(keepBox, "Behältst du: Pets, Index, Talente", 13, 0, 36)
	keepLbl.Position = UDim2.fromOffset(6, 0)
	keepLbl.Size = UDim2.new(1, -12, 1, 0)
	keepLbl.TextColor3 = StudsUiKit.PALETTE.ACCENT_CASH
	keepLbl.ZIndex = 35

	local resetBox = WindowKit.box(rebirthPage, StudsUiKit.PALETTE.BG_PANEL)
	resetBox.Position = UDim2.new(0.52, 0, 0, UiTheme.phoneSize(80, 70))
	resetBox.Size = UDim2.new(0.42, 0, 0, UiTheme.phoneSize(40, 34))
	resetBox.ZIndex = 34
	WindowKit.outline(resetBox)
	local resetLbl = WindowKit.label(resetBox, "Wird zurückgesetzt: Geld, Upgrades", 13, 0, 36)
	resetLbl.Position = UDim2.fromOffset(6, 0)
	resetLbl.Size = UDim2.new(1, -12, 1, 0)
	resetLbl.TextColor3 = StudsUiKit.PALETTE.ACCENT_SHOP
	resetLbl.ZIndex = 35

	local rebirth = WindowKit.button(rebirthPage, "", UiTheme.COLORS.ACCENT_MAGENTA)
	rebirth.Position = UDim2.new(0.2, 0, 0, UiTheme.phoneSize(126, 110))
	rebirth.Size = UDim2.new(0.6, 0, 0, UiTheme.phoneSize(50, 42))
	StudsUiKit.applyButtonGloss(rebirth, 0.65)
	StudsUiKit.applyBarStripes(rebirth, 0.85, 36)
	StudsUiKit.attachMotion(rebirth)
	WindowKit.confirmClick(rebirth, function()
		Remotes.get("RequestRebirth"):FireServer()
	end)
	local respec = WindowKit.button(
		rebirthPage,
		string.format("Talente zurück $%d", SkillTreeConfig.RESPEC_COST),
		UiTheme.COLORS.BG_ELEVATED
	)
	respec.Position = UDim2.new(0.2, 0, 0, UiTheme.phoneSize(180, 156))
	respec.Size = UDim2.new(0.6, 0, 0, UiTheme.phoneSize(40, 36))
	respec.TextSize = UiTheme.phoneSize(16, 18)
	StudsUiKit.attachMotion(respec)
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
				then "✓ Hast du"
				elseif ready then "1 Punkt"
				elseif open then "fehlt 1 Punkt"
				else "erst " .. (if before then before[1] else "davor")
			-- gekauft sieht anders aus als gesperrt: sonst liest sich "Hast du" wie ein toter Knopf
			entry.button.BackgroundColor3 = if ready
				then UiTheme.COLORS.ACCENT_SUCCESS
				elseif has then UiTheme.COLORS.ACCENT_CYAN
				else UiTheme.COLORS.BG_ELEVATED
		end

		local count = if state then state.rebirths or 0 else 0
		local cash = if state then state.cash else 0
		rank.Text = string.format("Neustart %d", count)
		nowBonus.Text = string.format("+%d%% Geld", count * 35)
		if count >= SkillTreeConfig.MAX_REBIRTH then
			nextRank.Text = "MAX"
			nextBonus.Text = "Höchster Rang!"
			rebirth.Text = "Höchster Rang"
			rebirth.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		else
			nextRank.Text = string.format("Neustart %d", count + 1)
			nextBonus.Text = string.format("+%d%% Geld + 2 Pkt", (count + 1) * 35)
			local cost = SkillTreeConfig.getRebirthCost(count)
			rebirth.Text = if cash >= cost
				then string.format("Neustart $%d", cost)
				else string.format("noch $%d", cost - cash)
			rebirth.BackgroundColor3 = if cash >= cost
				then UiTheme.COLORS.ACCENT_MAGENTA
				else UiTheme.COLORS.BG_ELEVATED
		end
	end

	local choose = WindowKit.tabs(
		body,
		PATH_TABS,
		UiTheme.COLORS.ACCENT_CYAN,
		function(index: number)
			for i, page in ipairs(pages) do
				page.Visible = i == index
			end
			points.Visible = index < 4
		end
	)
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
