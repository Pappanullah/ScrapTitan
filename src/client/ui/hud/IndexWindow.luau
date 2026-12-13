--!strict

-- O76 P6: Sammelbuch mit drei Reitern und klarem Fortschritt.

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))

local IndexWindow = {}

export type Entry = {
	key: string,
	name: string,
	category: string,
	color: Color3,
	kind: string,
}

local TAB_NAMES = { "TEILE", "KERNE", "FARBEN" }

-- Geld-Bonus je Anteil, wie ihn der Server vergibt
local MILESTONES = { { 0.25, 10 }, { 0.5, 25 }, { 1, 50 } }

local function _tabOf(entry: Entry): number
	if entry.category == "Mutation" then
		return 3
	end
	return if entry.kind == "Core" then 2 else 1
end

function IndexWindow.create(parent: Instance, entries: { Entry })
	local shell = UiTheme.createModalShell(
		parent,
		"SAMMLUNG",
		UiTheme.COLORS.ACCENT_GOLD,
		UDim2.fromOffset(640, 350)
	)
	local body = shell.body

	local progress = WindowKit.label(body, "", 18, 54, 24)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, 82)
	scroll.Size = UDim2.new(1, 0, 1, -82)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 8
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.ZIndex = 33
	scroll.Parent = body

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.25, -12, 0, 92)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 4)
	padding.PaddingTop = UDim.new(0, 4)
	padding.Parent = scroll

	local discovered: { [string]: boolean } = {}
	local tab = 1

	local function render(): ()
		for _, child in ipairs(scroll:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end

		local found = 0
		for order, entry in ipairs(entries) do
			local has = discovered[entry.key] == true
			if has then
				found += 1
			end
			if _tabOf(entry) ~= tab then
				continue
			end
			local card = WindowKit.box(scroll, UiTheme.COLORS.BG_CARD)
			card.LayoutOrder = if has then order else 1000 + order
			WindowKit.outline(card)
			local icon =
				WindowKit.box(card, if has then entry.color else UiTheme.COLORS.BG_ELEVATED)
			icon.Position = UDim2.new(0.5, -23, 0, 6)
			icon.Size = UDim2.fromOffset(46, 46)
			if not has then
				WindowKit.label(icon, "?", 30, 0, 46)
			end
			WindowKit.label(card, if has then entry.name else "Noch offen", 15, 54, 38)
		end

		local share = found / math.max(1, #entries)
		local goal = ""
		for _, step in ipairs(MILESTONES) do
			if share < step[1] then
				goal = string.format(
					"  ·  noch %d bis +%d%% Geld",
					math.ceil(step[1] * #entries) - found,
					step[2]
				)
				break
			end
		end
		progress.Text = if found == 0
			then "Schneide den Titan und finde Teile!"
			else string.format("%d / %d gefunden%s", found, #entries, goal)
	end

	local chooseTab = WindowKit.tabs(
		body,
		TAB_NAMES,
		UiTheme.COLORS.ACCENT_AMBER,
		function(index: number)
			tab = index
			scroll.CanvasPosition = Vector2.zero
			render()
		end
	)

	return {
		shell = shell,
		updateState = function(state: any): ()
			discovered = state.discoveredIndex or {}
			if shell.isVisible() then
				render()
			end
		end,
		open = function(): ()
			shell.setVisible(true)
			chooseTab(1)
		end,
	}
end

return IndexWindow
