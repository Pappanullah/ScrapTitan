--!strict
-- Entwickler-Konsole (nur fuer den Besitzer, siehe DevConsoleController): das Fenster.
-- Alle Knoepfe schicken nur einen Aktionsnamen an den Server. Der Client setzt nie selbst Werte.

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local BossConfig = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("BossConfig")
)
local EnemyConfig = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("EnemyConfig")
)

local WorldEventConfig = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("WorldEventConfig")
)

local DevConsoleWindow = {}

export type Api = {
	fire: (action: string, params: { [string]: any }?) -> (),
}

export type Handle = {
	shell: UiTheme.ModalHandle,
	onState: (payload: { [string]: any }) -> (),
	open: () -> (),
	close: () -> (),
	toggle: () -> (),
}

local COLORS = UiTheme.COLORS
local ROW_H = 52

local function _tabH(): number
	return UiTheme.phoneSize(54, 64)
end

local function _fs(): number
	return UiTheme.phoneSize(20, 21)
end

local function _newPage(body: Frame): ScrollingFrame
	local page = Instance.new("ScrollingFrame")
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	local top = _tabH() + 64
	page.Position = UDim2.fromOffset(0, top)
	page.Size = UDim2.new(1, 0, 1, -(top + 66))
	page.ScrollBarThickness = 8
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.fromOffset(0, 0)
	page.ZIndex = 33
	page.Visible = false
	page.Parent = body
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page
	local pad = Instance.new("UIPadding")
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = page
	return page
end

local function _heading(page: ScrollingFrame, text: string): ()
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 28)
	label.Font = Enum.Font.FredokaOne
	label.Text = text
	label.TextSize = _fs()
	label.TextColor3 = COLORS.ACCENT_GOLD
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 35
	label.Parent = page
end

local function _row(page: ScrollingFrame): Frame
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, ROW_H)
	row.ZIndex = 34
	row.Parent = page
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = row
	return row
end

local function _smallButton(
	row: Frame,
	text: string,
	color: Color3,
	width: UDim,
	onClick: () -> ()
): TextButton
	local button = WindowKit.button(row, text, color)
	button.Size = UDim2.new(width.Scale, width.Offset, 1, 0)
	button.TextSize = _fs()
	button.Activated:Connect(onClick)
	return button
end

-- Zahlenfeld mit Knoepfen; jeder Knopf schickt die Zahl unter "paramName"
local function _inputRow(
	page: ScrollingFrame,
	label: string,
	default: string,
	buttons: {
		{
			text: string,
			action: string,
			param: string,
			color: Color3?,
			negate: boolean?,
		}
	},
	api: Api
): ()
	local row = _row(page)
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.fromScale(0.26, 1)
	name.Font = Enum.Font.FredokaOne
	name.Text = label
	name.TextSize = _fs()
	name.TextWrapped = true
	name.TextColor3 = COLORS.TEXT_MAIN
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.ZIndex = 35
	name.Parent = row
	local box = Instance.new("TextBox")
	box.Size = UDim2.fromScale(0.22, 1)
	box.BackgroundColor3 = COLORS.BG_VOID
	box.Font = Enum.Font.FredokaOne
	box.Text = default
	box.PlaceholderText = "Zahl"
	box.TextSize = _fs()
	box.TextColor3 = COLORS.TEXT_MAIN
	box.ClearTextOnFocus = false
	box.ZIndex = 35
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
	WindowKit.outline(box)
	local share = 0.52 / math.max(1, #buttons)
	for _, spec in ipairs(buttons) do
		_smallButton(
			row,
			spec.text,
			spec.color or COLORS.ACCENT_CYAN,
			UDim.new(share, -6),
			function()
				local value = tonumber(box.Text)
				if value == nil then
					box.Text = "?"
					return
				end
				api.fire(spec.action, { [spec.param] = if spec.negate then -value else value })
			end
		)
	end
end

local function _buttonRow(
	page: ScrollingFrame,
	buttons: {
		{
			text: string,
			action: string,
			params: { [string]: any }?,
			color: Color3?,
		}
	},
	api: Api
): ()
	local row = _row(page)
	local share = 1 / math.max(1, #buttons)
	for _, spec in ipairs(buttons) do
		_smallButton(
			row,
			spec.text,
			spec.color or COLORS.ACCENT_CYAN,
			UDim.new(share, -6),
			function()
				api.fire(spec.action, spec.params)
			end
		)
	end
end

function DevConsoleWindow.create(parent: Instance, api: Api): Handle
	local shell = UiTheme.createModalShell(
		parent,
		"DEV-KONSOLE",
		COLORS.ACCENT_AMBER,
		UDim2.fromOffset(UiTheme.phoneSize(900, 640), UiTheme.phoneSize(540, 400))
	)
	local body = shell.body

	local logLines: { string } = {}
	local refreshLogRef: () -> () = function() end
	local handleRef = { status = function(_text: string, _ok: boolean) end, mode = "TEST" }
	local pages: { ScrollingFrame } = {}
	local names: { string } = {}
	local function addPage(name: string): ScrollingFrame
		local page = _newPage(body)
		table.insert(pages, page)
		table.insert(names, name)
		return page
	end

	-- ========== PROFIL ==========
	local profile = addPage("PROFIL")
	_heading(profile, "Geld")
	_inputRow(profile, "Geld", "1000", {
		{ text = "+ dazu", action = "cash_add", param = "amount", color = COLORS.ACCENT_SUCCESS },
		{ text = "setzen", action = "cash_set", param = "amount" },
	}, api)
	_buttonRow(profile, {
		{ text = "+$1.000", action = "cash_add", params = { amount = 1000 } },
		{ text = "+$100K", action = "cash_add", params = { amount = 100000 } },
		{ text = "+$1 Mio", action = "cash_add", params = { amount = 1000000 } },
		{ text = "+$1 Mrd", action = "cash_add", params = { amount = 1000000000 } },
		{
			text = "auf $0",
			action = "cash_set",
			params = { amount = 0 },
			color = COLORS.ACCENT_DANGER,
		},
	}, api)
	_heading(profile, "Talente und Neustarts")
	_inputRow(profile, "Punkte", "3", {
		{ text = "+ dazu", action = "points_add", param = "amount", color = COLORS.ACCENT_SUCCESS },
		{
			text = "- weg",
			action = "points_add",
			param = "amount",
			color = COLORS.ACCENT_DANGER,
			negate = true,
		},
	}, api)
	_inputRow(profile, "Neustarts", "0", {
		{ text = "setzen (0-10)", action = "rebirth_set", param = "n" },
	}, api)
	_inputRow(profile, "Besiegte Titanen", "0", {
		{ text = "setzen (0-100)", action = "titans_set", param = "n" },
	}, api)
	_buttonRow(profile, {
		{ text = "Alle Talente an", action = "skills_all", color = COLORS.ACCENT_SUCCESS },
		{ text = "Alle Talente aus", action = "skills_none", color = COLORS.ACCENT_DANGER },
	}, api)
	_heading(profile, "Ausbauten (Stufe setzen)")
	for _, id in ipairs({
		"CutterPower",
		"CarryCapacity",
		"WalkSpeed",
		"DockShieldDuration",
		"MagnetRadius",
	}) do
		local row = _row(profile)
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Size = UDim2.fromScale(0.34, 1)
		name.Font = Enum.Font.FredokaOne
		name.Text = id
		name.TextSize = _fs()
		name.TextWrapped = true
		name.TextColor3 = COLORS.TEXT_MAIN
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.ZIndex = 35
		name.Parent = row
		for _, level in ipairs({ 1, 3, 5, 8 }) do
			_smallButton(row, "Stufe " .. level, COLORS.ACCENT_CYAN, UDim.new(0.16, -6), function()
				api.fire("upgrade_set", { id = id, level = level })
			end)
		end
	end
	_heading(profile, "Goldschrauben (10 Stueck)")
	do
		local row1 = _row(profile)
		local row2 = _row(profile)
		for i = 1, 10 do
			_smallButton(
				if i <= 5 then row1 else row2,
				tostring(i),
				COLORS.ACCENT_GOLD,
				UDim.new(0.2, -6),
				function()
					api.fire("screw_toggle", { index = i })
				end
			)
		end
		_buttonRow(profile, {
			{
				text = "Alle 10 an",
				action = "screws_set",
				params = { mask = 1023 },
				color = COLORS.ACCENT_SUCCESS,
			},
			{
				text = "Alle aus",
				action = "screws_set",
				params = { mask = 0 },
				color = COLORS.ACCENT_DANGER,
			},
		}, api)
	end
	_heading(profile, "Tag, Serie, Tutorial")
	_buttonRow(profile, {
		{ text = "Tagesgeschenk neu", action = "daily_reset" },
		{ text = "Tutorial von vorn", action = "onboarding_set", params = { step = 0 } },
	}, api)
	_inputRow(profile, "Serie", "5", {
		{ text = "Serie setzen", action = "streak_set", param = "n" },
	}, api)
	_inputRow(profile, "Drehungen", "3", {
		{ text = "setzen", action = "spins_set", param = "n" },
	}, api)
	_heading(profile, "Neuling und Stand sichern")
	_buttonRow(profile, {
		{
			text = "Neuling: frisches Profil",
			action = "fresh_profile",
			color = COLORS.ACCENT_MAGENTA,
		},
	}, api)
	_buttonRow(profile, {
		{ text = "Stand sichern", action = "snapshot_save", color = COLORS.ACCENT_SUCCESS },
		{ text = "Stand zurueckholen", action = "snapshot_restore", color = COLORS.ACCENT_AMBER },
	}, api)

	-- ========== WELT ==========
	local world = addPage("WELT")
	_heading(world, "Titan holen")
	do
		local row = _row(world)
		for _, key in ipairs({ "mk1", "mk2", "mk3", "mk4", "mk5" }) do
			_smallButton(
				row,
				string.upper(key),
				COLORS.ACCENT_MAGENTA,
				UDim.new(0.2, -6),
				function()
					api.fire("titan_spawn", { cls = key })
				end
			)
		end
	end
	_buttonRow(
		world,
		{ { text = "Kern freilegen", action = "core_expose", color = COLORS.ACCENT_AMBER } },
		api
	)
	_buttonRow(world, {
		{ text = "Beutel voll mit Kern", action = "bag_core_full", color = COLORS.ACCENT_AMBER },
		{ text = "Beutel leeren", action = "bag_clear", color = COLORS.ACCENT_DANGER },
	}, api)
	_heading(world, "Ereignisse")
	_buttonRow(world, {
		{ text = "Blackout", action = "event_start", params = { id = "blackout" } },
		{ text = "Meteore", action = "event_start", params = { id = "meteor" } },
		{ text = "Saeure", action = "event_start", params = { id = "acid" } },
		{ text = "Ueberlast", action = "event_start", params = { id = "overload" } },
	}, api)
	for first = 5, #WorldEventConfig.ORDER, 4 do
		local entries = {}
		for i = first, math.min(first + 3, #WorldEventConfig.ORDER) do
			local id = WorldEventConfig.ORDER[i]
			table.insert(entries, {
				text = WorldEventConfig.DEFINITIONS[id].displayName,
				action = "event_start",
				params = { id = id },
			})
		end
		_buttonRow(world, entries, api)
	end
	_heading(world, "Titan-Angriffszeichen (ohne Schaden)")
	_buttonRow(world, {
		{ text = "Schlacke", action = "boss_telegraph", params = { kind = "MoltenSlagSlam" } },
		{ text = "Bogen", action = "boss_telegraph", params = { kind = "OrbitalArcBarrage" } },
		{ text = "Kern-Puls", action = "boss_telegraph", params = { kind = "AbyssalCorePulse" } },
	}, api)
	_heading(world, "Gegner (Test, 14 Studs vor dir)")
	do
		local entries = {}
		for _, def in EnemyConfig.LIST do
			table.insert(
				entries,
				{ text = def.name, action = "enemy_spawn", params = { id = def.id } }
			)
			if #entries == 4 then
				_buttonRow(world, entries, api)
				entries = {}
			end
		end
		table.insert(
			entries,
			{ text = "Alle weg", action = "enemy_clear", color = COLORS.ACCENT_DANGER }
		)
		_buttonRow(world, entries, api)
	end
	_heading(world, "Werkstatt")
	_buttonRow(world, { { text = "+100 Material", action = "mats_add" } }, api)
	_heading(world, "Bosse")
	do
		local entries = {}
		for _, def in BossConfig.LIST do
			table.insert(entries, { text = def.name, action = "boss_go", params = { id = def.id } })
		end
		_buttonRow(world, entries, api)
		_buttonRow(world, {
			{ text = "-34% Boss", action = "boss_hit", params = { fraction = 0.34 } },
			{
				text = "Boss besiegen",
				action = "boss_hit",
				params = { fraction = 2 },
				color = COLORS.ACCENT_DANGER,
			},
		}, api)
	end
	_heading(world, "Hinbeamen")
	_buttonRow(world, {
		{ text = "Dock", action = "teleport", params = { to = "dock" } },
		{ text = "Grube", action = "teleport", params = { to = "pit" } },
		{ text = "Schmiede", action = "teleport", params = { to = "smithy" } },
		{ text = "Katapult", action = "teleport", params = { to = "catapult" } },
		{ text = "Drohnen-Schm.", action = "teleport", params = { to = "forge" } },
	}, api)
	_buttonRow(world, {
		{ text = "Wueste", action = "teleport", params = { to = "wueste" } },
		{ text = "Suempfe", action = "teleport", params = { to = "suempfe" } },
		{ text = "Eisfabrik", action = "teleport", params = { to = "eis" } },
		{ text = "Lava", action = "teleport", params = { to = "lava" } },
		{ text = "Himmel", action = "teleport", params = { to = "himmel" } },
	}, api)
	_buttonRow(world, {
		{ text = "Tiefsee", action = "teleport", params = { to = "tiefsee" } },
		{ text = "Neon", action = "teleport", params = { to = "neon" } },
		{ text = "Reaktor", action = "teleport", params = { to = "reaktor" } },
	}, api)
	do
		local row1 = _row(world)
		local row2 = _row(world)
		for i = 1, 10 do
			_smallButton(
				if i <= 5 then row1 else row2,
				"Schr. " .. i,
				COLORS.ACCENT_GOLD,
				UDim.new(0.2, -6),
				function()
					api.fire("teleport", { to = "screw" .. i })
				end
			)
		end
	end
	_heading(world, "Figur")
	_buttonRow(world, {
		{
			text = "Unverwundbar an",
			action = "god",
			params = { on = true },
			color = COLORS.ACCENT_SUCCESS,
		},
		{ text = "Aus", action = "god", params = { on = false }, color = COLORS.ACCENT_DANGER },
		{ text = "Leben voll", action = "heal" },
	}, api)
	_buttonRow(world, {
		{ text = "Tempo 40", action = "speed", params = { value = 40 } },
		{ text = "Tempo 80", action = "speed", params = { value = 80 } },
		{ text = "Tempo normal", action = "speed_reset", color = COLORS.ACCENT_AMBER },
	}, api)

	-- ========== ANZEIGE (nur lokal, nichts wird gespeichert) ==========
	local display = addPage("ANZEIGE")
	local localPlayer = game:GetService("Players").LocalPlayer
	local function note(text: string, ok: boolean): ()
		table.insert(logLines, string.format("%s  %s", os.date("%H:%M:%S"), text))
		refreshLogRef()
		handleRef.status(text, ok)
	end
	_heading(display, "Fenster direkt oeffnen")
	do
		local windows = {
			{ "Shop", "Shop" },
			{ "Index", "Index" },
			{ "Quests", "Quests" },
			{ "Social", "Social" },
			{ "Skills", "Skills" },
			{ "Taeglich", "Daily" },
			{ "Optionen", "Settings" },
			{ "Pass", "Pass" },
			{ "Stil", "Style" },
		}
		local row
		for i, entry in ipairs(windows) do
			if (i - 1) % 3 == 0 then
				row = _row(display)
			end
			_smallButton(row, entry[1], COLORS.ACCENT_CYAN, UDim.new(1 / 3, -6), function()
				shell.setVisible(false)
				localPlayer:SetAttribute("QAOpenModal", "")
				task.defer(function()
					localPlayer:SetAttribute("QAOpenModal", entry[2])
				end)
				note("Fenster " .. entry[2] .. " geoeffnet (Konsole zu)", true)
			end)
		end
	end
	_heading(display, "Schalter (nur diese Sitzung, nur hier)")
	do
		local switches = {
			{ "Weniger Effekte", "LowVfxMode" },
			{ "Kein Kamerawackeln", "DisableCameraShake" },
			{ "Ton aus", "MuteAudio" },
			{ "Schadenszahlen aus", "HideDamageNumbers" },
		}
		for _, entry in ipairs(switches) do
			local row = _row(display)
			local button: TextButton
			local function paint(): ()
				local on = localPlayer:GetAttribute(entry[2]) == true
				button.Text = entry[1] .. (if on then ": AN" else ": aus")
				button.BackgroundColor3 = if on then COLORS.ACCENT_SUCCESS else COLORS.BG_ELEVATED
			end
			button = _smallButton(row, entry[1], COLORS.BG_ELEVATED, UDim.new(1, -6), function()
				local on = localPlayer:GetAttribute(entry[2]) == true
				localPlayer:SetAttribute(entry[2], not on)
				paint()
				note(entry[2] .. (if not on then " an" else " aus"), true)
			end)
			paint()
		end
	end
	_heading(display, "Touch-Pruefer (alle sichtbaren Knoepfe, Mindestgroesse 48 px)")
	do
		local row = _row(display)
		_smallButton(row, "Pruefen", COLORS.ACCENT_MAGENTA, UDim.new(0.5, -6), function()
			local gui = localPlayer:FindFirstChildOfClass("PlayerGui")
			local small: { string } = {}
			local total = 0
			local unfit: { string } = {}
			if gui then
				for _, d in ipairs(gui:GetDescendants()) do
					if d:IsA("GuiButton") and d.Name ~= "DevOpenButton" then
						local ancestor = d:FindFirstAncestorOfClass("ScreenGui")
						if ancestor and ancestor.Name ~= "DevConsoleGui" and ancestor.Enabled then
							local visible = true
							local node: Instance? = d
							while node and node ~= gui do
								if node:IsA("GuiObject") and not node.Visible then
									visible = false
									break
								end
								node = node.Parent
							end
							if visible and d.AbsoluteSize.X > 0 then
								total += 1
								local m = math.min(d.AbsoluteSize.X, d.AbsoluteSize.Y)
								if m < 48 then
									table.insert(
										small,
										string.format(
											"%s (%dx%d)",
											(d:GetFullName():gsub("^.-PlayerGui%.", "")),
											d.AbsoluteSize.X,
											d.AbsoluteSize.Y
										)
									)
								end
								if d:IsA("TextButton") and not d.TextFits then
									table.insert(
										unfit,
										(d:GetFullName():gsub("^.-PlayerGui%.", ""))
									)
								end
							end
						end
					end
				end
			end
			for i = 1, math.min(#small, 25) do
				table.insert(logLines, "KLEIN: " .. small[i])
			end
			for i = 1, math.min(#unfit, 25) do
				table.insert(logLines, "TEXT ZU GROSS: " .. unfit[i])
			end
			note(
				string.format(
					"Touch-Pruefer: %d Knoepfe, %d unter 48 px, %d mit abgeschnittenem Text (Liste im LOG)",
					total,
					#small,
					#unfit
				),
				#small == 0 and #unfit == 0
			)
		end)
	end

	-- ========== MESSEN ==========
	local measure = addPage("MESSEN")
	local RunService = game:GetService("RunService")
	local Stats = game:GetService("Stats")
	local report: { string } = {}
	local reportBox = Instance.new("TextLabel")
	reportBox.Size = UDim2.new(1, 0, 0, 200)
	reportBox.BackgroundColor3 = COLORS.BG_VOID
	reportBox.Font = Enum.Font.Code
	reportBox.Text = "Noch nichts gemessen."
	reportBox.TextSize = UiTheme.phoneSize(16, 18)
	reportBox.TextColor3 = COLORS.TEXT_MAIN
	reportBox.TextXAlignment = Enum.TextXAlignment.Left
	reportBox.TextYAlignment = Enum.TextYAlignment.Top
	reportBox.TextWrapped = true
	reportBox.ZIndex = 35
	Instance.new("UICorner", reportBox).CornerRadius = UDim.new(0, 12)
	local function show(): ()
		reportBox.Text = table.concat(report, "\n")
	end
	local function addReport(line: string): ()
		table.insert(report, line)
		if #report > 12 then
			table.remove(report, 1)
		end
		table.insert(logLines, os.date("%H:%M:%S") .. "  MESSEN  " .. line)
		refreshLogRef()
		show()
	end
	local measuring = false
	local cashProbe: ((number) -> ())? = nil
	local function pingMs(): number
		local ok, value = pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		return if ok and type(value) == "number" then value else -1
	end
	_heading(measure, "Bilder pro Sekunde (Dauer waehlen)")
	do
		local row = _row(measure)
		for _, seconds in ipairs({ 10, 30, 60 }) do
			_smallButton(
				row,
				seconds .. " s messen",
				COLORS.ACCENT_MAGENTA,
				UDim.new(1 / 3, -6),
				function()
					if measuring then
						handleRef.status("Es laeuft schon eine Messung", false)
						return
					end
					measuring = true
					local frames: { number } = {}
					local started = os.clock()
					local conn: RBXScriptConnection
					conn = RunService.Heartbeat:Connect(function(dt: number)
						table.insert(frames, dt)
						if os.clock() - started >= seconds then
							conn:Disconnect()
							measuring = false
							table.sort(frames)
							local sum = 0
							for _, dt2 in ipairs(frames) do
								sum += dt2
							end
							local meanFps = #frames / math.max(sum, 0.001)
							local worstDt = frames[#frames]
							local worst1 = math.max(1, math.floor(#frames * 0.01))
							local sumWorst = 0
							for i = #frames - worst1 + 1, #frames do
								sumWorst += frames[i]
							end
							addReport(
								string.format(
									"FPS %ds: mittel %.0f, schlechtester Moment %.0f, 1%% schlecht %.0f | Ping %.0f ms | Speicher %.0f MB",
									seconds,
									meanFps,
									1 / math.max(worstDt, 0.0001),
									worst1 / math.max(sumWorst, 0.0001),
									pingMs(),
									Stats:GetTotalMemoryUsageMb()
								)
							)
							handleRef.status("FPS-Messung fertig", true)
						end
					end)
					handleRef.status("Messe " .. seconds .. " s ... bitte normal spielen", true)
				end
			)
		end
	end
	_heading(measure, "Zaehlen (einmalig, nicht im Dauerlauf)")
	do
		local row = _row(measure)
		_smallButton(row, "Effekte zaehlen", COLORS.ACCENT_CYAN, UDim.new(0.5, -6), function()
			local particles, sounds, lights, playing = 0, 0, 0, 0
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("ParticleEmitter") then
					if d.Enabled then
						particles += 1
					end
				elseif d:IsA("Sound") then
					sounds += 1
					if d.Playing then
						playing += 1
					end
				elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
					if d.Enabled then
						lights += 1
					end
				end
			end
			addReport(
				string.format(
					"Zaehlung: %d Partikel an, %d Lichter an, %d Sounds (%d spielen) | Speicher %.0f MB | Ping %.0f ms",
					particles,
					lights,
					sounds,
					playing,
					Stats:GetTotalMemoryUsageMb(),
					pingMs()
				)
			)
		end)
	end
	_heading(measure, "Einnahmen je Quelle (Antwort steht im LOG)")
	_buttonRow(measure, {
		{ text = "Zeigen", action = "income_report" },
		{ text = "Auf null", action = "income_reset" },
	}, api)
	_heading(measure, "Geld pro Minute (spiele normal waehrenddessen)")
	do
		local row = _row(measure)
		for _, spec in ipairs({ { 60, "1 Min" }, { 300, "5 Min" } }) do
			_smallButton(row, "Geld " .. spec[2], COLORS.ACCENT_GOLD, UDim.new(0.5, -6), function()
				if measuring then
					handleRef.status("Es laeuft schon eine Messung", false)
					return
				end
				measuring = true
				local seconds = spec[1] :: number
				local startCash: number? = nil
				local lastCash = 0
				local gained = 0
				local function probe(): ()
					api.fire("cash_probe")
				end
				cashProbe = function(cash: number): ()
					if startCash == nil then
						startCash = cash
						lastCash = cash
						return
					end
					-- nur Zuwaechse zaehlen (Kaeufe und Konsolen-Abzuege nicht)
					if cash > lastCash then
						gained += cash - lastCash
					end
					lastCash = cash
				end
				task.spawn(function()
					local t0 = os.clock()
					while os.clock() - t0 < seconds and measuring do
						probe()
						task.wait(1)
					end
					probe()
					task.wait(0.5)
					cashProbe = nil
					measuring = false
					addReport(
						string.format(
							"Geld %s: +$%d eingenommen = $%.0f pro Minute (nur Zuwachs, Ausgaben nicht abgezogen; Konsolen-Geld faelscht das Ergebnis)",
							spec[2],
							gained,
							gained / (seconds / 60)
						)
					)
					handleRef.status("Geld-Messung fertig", true)
				end)
				handleRef.status("Messe Geld " .. spec[2] .. " ... spiele jetzt normal", true)
			end)
		end
	end
	reportBox.Parent = measure
	_heading(measure, "Ergebnis (steht auch im LOG)")
	reportBox.LayoutOrder = 999

	-- ========== PRUEFEN ==========
	local check = addPage("PRUEFEN")
	local isStudio = game:GetService("RunService"):IsStudio()
	_heading(check, "Rauchtest und Selbsttest (nur Studio, ca. 25 s)")
	_buttonRow(check, {
		{ text = "Rauchtest starten", action = "smoke_run", color = COLORS.ACCENT_SUCCESS },
		{ text = "Sicherheits-Selbsttest", action = "self_test", color = COLORS.ACCENT_SUCCESS },
	}, api)
	_heading(check, "Fehlermeldungen")
	_buttonRow(check, { { text = "Server-Fehler zaehlen", action = "server_errors" } }, api)
	do
		local row = _row(check)
		_smallButton(row, "Client-Fehler zaehlen", COLORS.ACCENT_CYAN, UDim.new(1, -6), function()
			local counts: { [string]: number } = {}
			local errors, warnings = 0, 0
			for _, entry in ipairs(game:GetService("LogService"):GetLogHistory()) do
				if entry.messageType == Enum.MessageType.MessageError then
					errors += 1
					local key = "FEHLER " .. string.sub(entry.message, 1, 70)
					counts[key] = (counts[key] or 0) + 1
				elseif entry.messageType == Enum.MessageType.MessageWarning then
					warnings += 1
					local key = "WARNUNG " .. string.sub(entry.message, 1, 70)
					counts[key] = (counts[key] or 0) + 1
				end
			end
			local keys: { string } = {}
			for key in counts do
				table.insert(keys, key)
			end
			table.sort(keys, function(x: string, y: string): boolean
				return counts[x] > counts[y]
			end)
			for i = 1, math.min(#keys, 8) do
				table.insert(logLines, string.format("%dx %s", counts[keys[i]], keys[i]))
			end
			note(
				string.format("Client: %d Fehler, %d Warnungen (Liste im LOG)", errors, warnings),
				errors == 0
			)
		end)
	end
	_heading(check, "Angriffe (nur Studio und Test-Speicher)")
	do
		local row = _row(check)
		_smallButton(
			row,
			"Tipp-Angriff (30x Geld)",
			COLORS.ACCENT_DANGER,
			UDim.new(0.5, -6),
			function()
				if not isStudio or handleRef.mode ~= "TEST" then
					handleRef.status("Angriff nur im Studio mit Test-Speicher", false)
					return
				end
				if measuring then
					handleRef.status("Es laeuft schon eine Messung", false)
					return
				end
				measuring = true
				local before: number? = nil
				local after: number? = nil
				cashProbe = function(cash: number): ()
					if before == nil then
						before = cash
					else
						after = cash
					end
				end
				task.spawn(function()
					api.fire("snapshot_save")
					api.fire("cash_probe")
					task.wait(0.7)
					for _ = 1, 30 do
						api.fire("cash_add", { amount = 10000 })
					end
					task.wait(1.5)
					api.fire("cash_probe")
					task.wait(0.7)
					cashProbe = nil
					measuring = false
					api.fire("snapshot_restore")
					if before and after then
						local applied = math.floor((after - before + 5000) / 10000)
						note(
							string.format(
								"Tipp-Angriff: 30 Schnellschuesse, %d durchgelassen (Erlaubt: hoechstens 20)",
								applied
							),
							applied <= 20
						)
					else
						note("Tipp-Angriff: keine Antwort vom Server", false)
					end
				end)
			end
		)
		_smallButton(
			row,
			"Fuzzer: Unsinn an alle",
			COLORS.ACCENT_DANGER,
			UDim.new(0.5, -6),
			function()
				if not isStudio or handleRef.mode ~= "TEST" then
					handleRef.status("Fuzzer nur im Studio mit Test-Speicher", false)
					return
				end
				if measuring then
					handleRef.status("Es laeuft schon eine Messung", false)
					return
				end
				measuring = true
				task.spawn(function()
					api.fire("snapshot_save")
					api.fire("server_errors")
					task.wait(1)
					local payloads: { { any } } = {
						{},
						{ "" },
						{ string.rep("A", 5000) },
						{ 0 / 0 },
						{ math.huge },
						{ -1e308 },
						{ { { {} } } },
						{ true },
						{ Vector3.new(1e9, 1e9, 1e9) },
						{ { a = 1, b = "x" } },
						{ "x", 0 / 0 },
					}
					local remotes = 0
					local sent = 0
					for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
						if d:IsA("RemoteEvent") and string.sub(d.Name, 1, 10) ~= "DevConsole" then
							remotes += 1
							for _, args in ipairs(payloads) do
								pcall(function()
									d:FireServer(table.unpack(args, 1, 2))
								end)
								sent += 1
							end
							task.wait(0.03)
						end
					end
					task.wait(2)
					api.fire("server_errors")
					api.fire("snapshot_restore")
					measuring = false
					note(
						string.format(
							"Fuzzer: %d Unsinn-Pakete an %d Schnittstellen. Server-Fehler davor/danach im LOG, Stand zurueckgeholt",
							sent,
							remotes
						),
						true
					)
				end)
			end
		)
	end
	_heading(check, "Hinweis")
	do
		local hint = Instance.new("TextLabel")
		hint.BackgroundTransparency = 1
		hint.Size = UDim2.new(1, 0, 0, 84)
		hint.Font = Enum.Font.FredokaOne
		hint.TextWrapped = true
		hint.Text =
			"Das Release-Gate (Pruefbefehl) laeuft ausserhalb des Spiels in der Eingabeaufforderung und kann hier nicht gestartet werden."
		hint.TextSize = _fs()
		hint.TextColor3 = COLORS.TEXT_DIM
		hint.TextXAlignment = Enum.TextXAlignment.Left
		hint.TextYAlignment = Enum.TextYAlignment.Top
		hint.ZIndex = 35
		hint.Parent = check
	end

	-- ========== LOG ==========
	local logPage = addPage("LOG")
	_heading(logPage, "Alles, was die Konsole getan hat (zum Kopieren markieren)")
	local logBox = Instance.new("TextBox")
	logBox.Size = UDim2.new(1, 0, 0, 280)
	logBox.BackgroundColor3 = COLORS.BG_VOID
	logBox.Font = Enum.Font.Code
	logBox.Text = ""
	logBox.TextSize = UiTheme.phoneSize(16, 18)
	logBox.TextColor3 = COLORS.TEXT_MAIN
	logBox.TextXAlignment = Enum.TextXAlignment.Left
	logBox.TextYAlignment = Enum.TextYAlignment.Top
	logBox.MultiLine = true
	logBox.TextWrapped = true
	logBox.ClearTextOnFocus = false
	logBox.ZIndex = 35
	logBox.Parent = logPage
	Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 12)
	WindowKit.outline(logBox)
	local function refreshLog(): ()
		logBox.Text = table.concat(logLines, "\n")
	end
	refreshLogRef = refreshLog
	do
		local row = _row(logPage)
		_smallButton(row, "Verlauf leeren", COLORS.ACCENT_DANGER, UDim.new(0.5, -6), function()
			table.clear(logLines)
			refreshLog()
		end)
	end

	-- ========== EINSTELLUNGEN ==========
	local settings = addPage("EINST.")
	_heading(settings, "Wer darf die Konsole nutzen?")
	local who = Instance.new("TextLabel")
	who.BackgroundTransparency = 1
	who.Size = UDim2.new(1, 0, 0, 84)
	who.Font = Enum.Font.FredokaOne
	who.TextWrapped = true
	who.Text =
		"Nur du (Besitzer). Im Studio jeder, der dort testet. Aenderung nur im Code: CREATOR_USER_IDS in DevConsoleService."
	who.TextSize = _fs()
	who.TextColor3 = COLORS.TEXT_DIM
	who.TextXAlignment = Enum.TextXAlignment.Left
	who.TextYAlignment = Enum.TextYAlignment.Top
	who.ZIndex = 35
	who.Parent = settings
	_heading(settings, "Test-Speicher oder LIVE")
	do
		local row = _row(settings)
		_smallButton(
			row,
			"LIVE freigeben (2x tippen)",
			COLORS.ACCENT_DANGER,
			UDim.new(0.6, -6),
			function()
				api.fire("live_arm", { confirm = true })
			end
		)
		_smallButton(row, "LIVE sperren", COLORS.ACCENT_SUCCESS, UDim.new(0.4, -6), function()
			api.fire("live_disarm")
		end)
	end
	local liveNote = Instance.new("TextLabel")
	liveNote.BackgroundTransparency = 1
	liveNote.Size = UDim2.new(1, 0, 0, 84)
	liveNote.Font = Enum.Font.FredokaOne
	liveNote.TextWrapped = true
	liveNote.TextSize = _fs()
	liveNote.TextColor3 = COLORS.TEXT_DIM
	liveNote.TextXAlignment = Enum.TextXAlignment.Left
	liveNote.TextYAlignment = Enum.TextYAlignment.Top
	liveNote.ZIndex = 35
	liveNote.Parent = settings

	-- ========== Rahmen: Reiter, Streifen, Status, Zuruecknehmen ==========
	local choose = WindowKit.tabs(body, names, COLORS.ACCENT_AMBER, function(index: number)
		for i, page in ipairs(pages) do
			page.Visible = i == index
		end
	end)
	choose(1)
	for _, tabButton in ipairs(body:GetDescendants()) do
		if tabButton:IsA("TextButton") and string.sub(tabButton.Name, 1, 3) == "Tab" then
			tabButton.TextScaled = true
			tabButton.Size = UDim2.new(tabButton.Size.X.Scale, tabButton.Size.X.Offset, 0, _tabH())
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = UiTheme.phoneSize(22, 20)
			limit.MinTextSize = 10
			limit.Parent = tabButton
		end
	end

	local banner = Instance.new("TextLabel")
	banner.Position = UDim2.fromOffset(0, _tabH() + 6)
	banner.Size = UDim2.new(1, 0, 0, 32)
	banner.Font = Enum.Font.FredokaOne
	banner.Text = "..."
	banner.TextSize = _fs()
	banner.TextColor3 = COLORS.TEXT_MAIN
	banner.BackgroundColor3 = COLORS.ACCENT_DANGER
	banner.ZIndex = 35
	banner.Parent = body
	Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 10)

	local status = Instance.new("TextLabel")
	status.Position = UDim2.new(0, 0, 1, -58)
	status.Size = UDim2.new(0.68, 0, 0, 52)
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.FredokaOne
	status.Text = "Bereit."
	status.TextSize = _fs()
	status.TextWrapped = true
	status.TextColor3 = COLORS.TEXT_DIM
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.ZIndex = 35
	status.Parent = body

	local undoButton = WindowKit.button(body, "Zuruecknehmen", COLORS.ACCENT_AMBER)
	undoButton.Position = UDim2.new(0.7, 0, 1, -58)
	undoButton.Size = UDim2.new(0.3, 0, 0, 52)
	undoButton.TextSize = _fs()
	undoButton.Activated:Connect(function()
		api.fire("undo")
	end)

	local function setStatus(text: string, ok: boolean): ()
		status.Text = (if ok then "OK: " else "X ") .. text
		status.TextColor3 = if ok then COLORS.ACCENT_SUCCESS else COLORS.ACCENT_DANGER
	end
	handleRef.status = setStatus

	local function applyMode(mode: string, armed: boolean): ()
		handleRef.mode = mode
		if mode == "TEST" then
			banner.Text = "TEST-SPEICHER - dein echter Spielstand bleibt unberuehrt"
			banner.BackgroundColor3 = COLORS.ACCENT_DANGER
			liveNote.Text =
				"Du bist im Studio: alles landet im Test-Speicher. LIVE gibt es hier nicht."
		else
			banner.Text = if armed
				then "LIVE (frei fuer 2 Min) - Aenderungen zaehlen!"
				else "LIVE (gesperrt) - Aenderungen zaehlen"
			banner.BackgroundColor3 = COLORS.ACCENT_GOLD
			banner.TextColor3 = COLORS.BG_VOID
			liveNote.Text =
				"LIVE: Du tippst zweimal im Abstand von mindestens 3 Sekunden. Danach 2 Minuten frei."
		end
	end

	local function setUndo(depth: number): ()
		undoButton.Text = string.format("Zuruecknehmen (%d)", depth)
		undoButton.BackgroundColor3 = if depth > 0 then COLORS.ACCENT_AMBER else COLORS.BG_ELEVATED
	end
	setUndo(0)

	local handle: Handle
	handle = {
		shell = shell,
		onState = function(payload: { [string]: any }): ()
			local kind = payload.kind
			if kind == "probe" then
				if cashProbe and type(payload.cash) == "number" then
					cashProbe(payload.cash)
				end
				return
			end
			if kind == "init" or kind == "result" then
				applyMode(tostring(payload.mode or "TEST"), payload.armed == true)
				if type(payload.undoDepth) == "number" then
					setUndo(payload.undoDepth)
				end
			end
			if kind == "result" then
				local ok = payload.ok == true
				local text = tostring(payload.text or "")
				status.Text = (if ok then "OK: " else "X ") .. text
				status.TextColor3 = if ok then COLORS.ACCENT_SUCCESS else COLORS.ACCENT_DANGER
				table.insert(
					logLines,
					string.format(
						"%s  %s  %s  %s",
						tostring(payload.time or ""),
						tostring(payload.action or ""),
						if ok then "OK" else "FEHLER",
						text
					)
				)
				if #logLines > 200 then
					table.remove(logLines, 1)
				end
				refreshLog()
			end
		end,
		open = function(): ()
			shell.setVisible(true)
		end,
		close = function(): ()
			shell.setVisible(false)
		end,
		toggle = function(): ()
			shell.setVisible(not shell.isVisible())
		end,
	}
	applyMode("TEST", false)
	return handle
end

return DevConsoleWindow
