--!strict
-- Anzeige-Pruefer. Im laufenden Spiel in der Client-Ansicht ausfuehren (Studio-MCP
-- execute_luau, datamodel Client). Meldet, was man am Bildschirm schwer lesen oder
-- schwer treffen kann. Grenzen: Text unter 11 px, Knopf unter 40 px.

local Players = game:GetService("Players")

local MIN_TEXT = 11
local MIN_TOUCH = 40

local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") :: PlayerGui
local view = workspace.CurrentCamera.ViewportSize

local function scaleOf(object: Instance): number
	local scale = 1
	local node: Instance? = object
	while node and node ~= gui do
		local own = node:FindFirstChildOfClass("UIScale")
		if own then
			scale *= own.Scale
		end
		node = node.Parent
	end
	return scale
end

local function shown(object: GuiObject): boolean
	local node: Instance? = object
	while node and node ~= gui do
		if node:IsA("GuiObject") and not node.Visible then
			return false
		end
		if node:IsA("LayerCollector") and not node.Enabled then
			return false
		end
		node = node.Parent
	end
	return object.AbsoluteSize.X > 1 and object.AbsoluteSize.Y > 1
end

local function path(object: Instance): string
	local parts = { object.Name }
	local node = object.Parent
	while node and node ~= gui do
		table.insert(parts, 1, node.Name)
		node = node.Parent
	end
	return table.concat(parts, "/")
end

local function textOf(object: Instance): string?
	if object:IsA("TextLabel") or object:IsA("TextButton") then
		local text = object.Text
		if text ~= "" and object.TextTransparency < 0.9 then
			return text
		end
	end
	return nil
end

local findings: { string } = {}
-- sichtbare Kaesten fuer Flaeche und Ueberlappung
local boxes: { GuiObject } = {}

for _, object in gui:GetDescendants() do
	if not object:IsA("GuiObject") or not shown(object) then
		continue
	end
	local text = textOf(object)
	local position, size = object.AbsolutePosition, object.AbsoluteSize
	if text then
		local label = object :: TextLabel
		local height = if label.TextScaled
			then label.TextBounds.Y
			else label.TextSize * scaleOf(object)
		if not label.TextFits then
			table.insert(findings, `abgeschnitten: "{text}" ({path(object)})`)
		elseif height < MIN_TEXT then
			table.insert(findings, `Schrift {math.floor(height)} px: "{text}" ({path(object)})`)
		end
		-- in einer Rollflaeche liegt Verborgenes absichtlich ausserhalb
		if
			not object:FindFirstAncestorWhichIsA("ScrollingFrame")
			and (
				position.X < -2
				or position.X + size.X > view.X + 2
				or position.Y + size.Y > view.Y + 2
			)
		then
			table.insert(findings, `ragt aus dem Bild: "{text}" ({path(object)})`)
		end
	end
	if object:IsA("GuiButton") and object.Active and math.min(size.X, size.Y) < MIN_TOUCH then
		table.insert(
			findings,
			`Knopf {math.floor(size.X)}x{math.floor(size.Y)}: {text or object.Name} ({path(object)})`
		)
	end
	-- aeusserste sichtbare Flaeche: kein Vorfahr malt selbst schon etwas
	local function paints(node: GuiObject): boolean
		return node.BackgroundTransparency < 0.9 or textOf(node) ~= nil
	end
	local outermost = paints(object) and size.X * size.Y < view.X * view.Y * 0.5
	local up = object.Parent
	while outermost and up and up:IsA("GuiObject") do
		outermost = not paints(up) or up.AbsoluteSize.X * up.AbsoluteSize.Y >= view.X * view.Y * 0.5
		up = up.Parent
	end
	if outermost then
		table.insert(boxes, object)
	end
end

local covered = 0
for i, a in boxes do
	covered += a.AbsoluteSize.X * a.AbsoluteSize.Y
	for j = i + 1, #boxes do
		local b = boxes[j]
		local wide = math.min(
			a.AbsolutePosition.X + a.AbsoluteSize.X,
			b.AbsolutePosition.X + b.AbsoluteSize.X
		) - math.max(a.AbsolutePosition.X, b.AbsolutePosition.X)
		local high = math.min(
			a.AbsolutePosition.Y + a.AbsoluteSize.Y,
			b.AbsolutePosition.Y + b.AbsoluteSize.Y
		) - math.max(a.AbsolutePosition.Y, b.AbsolutePosition.Y)
		if wide > 6 and high > 6 then
			table.insert(
				findings,
				`ueberlappt: {a.Name} und {b.Name} ({math.floor(wide)}x{math.floor(high)})`
			)
		end
	end
end

table.sort(findings)
return `Bild {view.X}x{view.Y} | {#boxes} Kaesten, {math.floor(covered / (view.X * view.Y) * 100)} % verdeckt | {#findings} Funde\n`
	.. table.concat(findings, "\n")
