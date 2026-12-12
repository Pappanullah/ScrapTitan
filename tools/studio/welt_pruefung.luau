-- Studio-Werkzeug (kein Spielcode): prueft im Spiel (Client-DataModel) alle sichtbaren Objekte.
-- SCHWEBT: keine Kette von Beruehrungen bis zum Boden (gewollt nur mit Attribut "SchwebtGewollt"
--          = sichtbare Ursache, am Teil oder einem Vorfahren)
-- VERSUNKEN: ganz unter der Bodenflaeche      STECKT: Teile zweier Objekte dringen tief ineinander
-- FLACKERN: zwei Flaechen liegen deckungsgleich  RAND: ragt ueber den Inselrand
-- LOCH: kein Boden unter den Fuessen          WAND: unsichtbar, aber fest
-- TEXT: abgeschnittene Schrift in Welt und HUD

local Players = game:GetService("Players")

local ISLAND_RADIUS = 165
local GROUND_TOP = 0.75
local TOUCH = 0.12 -- so viel Luft gilt noch als Beruehrung
local DEEP = 0.9 -- ab dieser Tiefe zwischen zwei Objekten: steckt
local COPLANAR = 0.015
local CELL = 8

local ROOT_NAMES = { IslandGround = true, IslandRockUpper = true, IslandRockMiddle = true, IslandRockTip = true }

type Box = {
	part: BasePart,
	c: Vector3,
	axes: { Vector3 },
	half: { number },
	min: Vector3,
	max: Vector3,
	group: Instance,
}

local boxes: { Box } = {}
local characters = {}
for _, p in Players:GetPlayers() do
	if p.Character then
		table.insert(characters, p.Character)
	end
end

local function isCharacter(part: BasePart): boolean
	for _, character in characters do
		if part:IsDescendantOf(character) then
			return true
		end
	end
	return false
end

-- "Objekt" = das oberste Modell/Ordner unterhalb eines Weltordners
local function groupOf(part: BasePart): Instance
	local current: Instance = part
	while current.Parent and current.Parent ~= workspace do
		local parent = current.Parent
		if parent.Parent == workspace then
			return current
		end
		current = parent
	end
	return current
end

local function wanted(part: BasePart): boolean
	local current: Instance? = part
	while current and current ~= workspace do
		if current:GetAttribute("SchwebtGewollt") then
			return true
		end
		current = current.Parent
	end
	return false
end

local function path(instance: Instance): string
	return (instance:GetFullName():gsub("^Workspace%.", ""))
end

local invisibleWalls = {}
local count = 0
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") and not d:IsA("Terrain") and not isCharacter(d) then
		if d.Transparency >= 0.95 then
			-- gewollte Waende tragen (selbst oder am Vorfahren) das Attribut "GewollteWand"
			local meant = d:GetAttribute("GewollteWand")
				or d:FindFirstAncestorWhichIsA("Model") and (d:FindFirstAncestorWhichIsA("Model") :: Model):GetAttribute("GewollteWand")
			if d.CanCollide and not meant then
				table.insert(invisibleWalls, path(d))
			end
			continue
		end
		local cf, size = d.CFrame, d.Size
		local axes = { cf.RightVector, cf.UpVector, cf.LookVector }
		local half = { size.X / 2, size.Y / 2, size.Z / 2 }
		local extent = Vector3.zero
		for i = 1, 3 do
			extent += Vector3.new(math.abs(axes[i].X), math.abs(axes[i].Y), math.abs(axes[i].Z)) * half[i]
		end
		table.insert(boxes, {
			part = d,
			c = cf.Position,
			axes = axes,
			half = half,
			min = cf.Position - extent,
			max = cf.Position + extent,
			group = groupOf(d),
		})
		count += 1
		if count % 2000 == 0 then
			task.wait()
		end
	end
end

-- kleinste Ueberlappung ueber alle 15 Trennachsen; negativ = Luft dazwischen
local function penetration(a: Box, b: Box): number
	local delta = b.c - a.c
	local smallest = math.huge
	local function test(axis: Vector3): boolean
		if axis.Magnitude < 1e-4 then
			return true
		end
		axis = axis.Unit
		local ra, rb = 0, 0
		for i = 1, 3 do
			ra += math.abs(a.axes[i]:Dot(axis)) * a.half[i]
			rb += math.abs(b.axes[i]:Dot(axis)) * b.half[i]
		end
		local overlap = ra + rb - math.abs(delta:Dot(axis))
		if overlap < smallest then
			smallest = overlap
		end
		return overlap > -TOUCH
	end
	for i = 1, 3 do
		if not test(a.axes[i]) or not test(b.axes[i]) then
			return -1
		end
	end
	for i = 1, 3 do
		for j = 1, 3 do
			if not test(a.axes[i]:Cross(b.axes[j])) then
				return -1
			end
		end
	end
	return smallest
end

local function coplanar(a: Box, b: Box): boolean
	for i = 1, 3 do
		for j = 1, 3 do
			local n = a.axes[i]
			if math.abs(n:Dot(b.axes[j])) > 0.9995 then
				for _, side in { 1, -1 } do
					local outward = n * side
					local faceA = a.c:Dot(outward) + a.half[i]
					local faceB = b.c:Dot(outward) + b.half[j]
					-- Unterseiten auf Bodenhoehe sieht niemand, dort flackert nichts
					local onFloor = outward.Y < -0.99 and -faceA <= 1.9
					if math.abs(faceA - faceB) < COPLANAR and not onFloor then
						local areaOk = true
						for k = 1, 3 do
							if k ~= i then
								local u = a.axes[k]
								local rb = 0
								for m = 1, 3 do
									rb += math.abs(b.axes[m]:Dot(u)) * b.half[m]
								end
								if a.half[k] + rb - math.abs((b.c - a.c):Dot(u)) < 0.6 then
									areaOk = false
								end
							end
						end
						if areaOk then
							return true
						end
					end
				end
			end
		end
	end
	return false
end

-- Raster fuer Nachbarschaft; sehr grosse Teile werden gegen alle geprueft
local grid: { [string]: { number } } = {}
local large: { number } = {}
for index, box in boxes do
	local lo, hi = box.min, box.max
	if (hi.X - lo.X) > 80 or (hi.Z - lo.Z) > 80 then
		table.insert(large, index)
		continue
	end
	for x = math.floor(lo.X / CELL), math.floor(hi.X / CELL) do
		for z = math.floor(lo.Z / CELL), math.floor(hi.Z / CELL) do
			local key = x .. ":" .. z
			local cell = grid[key]
			if not cell then
				cell = {}
				grid[key] = cell
			end
			table.insert(cell, index)
		end
	end
end

local neighbours: { { number } } = {}
for i = 1, #boxes do
	neighbours[i] = {}
end

local flicker, stuck = {}, {}
local stuckSeen: { [string]: boolean } = {}
local seen: { [number]: boolean } = {}
local tests = 0

local function visit(i: number, j: number)
	if i == j then
		return
	end
	if i > j then
		i, j = j, i
	end
	local key = i * 100000 + j
	if seen[key] then
		return
	end
	seen[key] = true
	local a, b = boxes[i], boxes[j]
	if a.min.X > b.max.X + TOUCH or b.min.X > a.max.X + TOUCH then
		return
	end
	if a.min.Y > b.max.Y + TOUCH or b.min.Y > a.max.Y + TOUCH then
		return
	end
	if a.min.Z > b.max.Z + TOUCH or b.min.Z > a.max.Z + TOUCH then
		return
	end
	tests += 1
	if tests % 20000 == 0 then
		task.wait()
	end
	local depth = penetration(a, b)
	if depth <= -TOUCH then
		return
	end
	table.insert(neighbours[i], j)
	table.insert(neighbours[j], i)
	if a.part.Transparency < 0.5 and b.part.Transparency < 0.5 then
		if a.part.Color ~= b.part.Color and coplanar(a, b) then
			table.insert(flicker, path(a.part) .. " | " .. b.part.Name .. " " .. tostring(a.c))
		end
		if a.group ~= b.group and depth > DEEP and not ROOT_NAMES[a.part.Name] and not ROOT_NAMES[b.part.Name] then
			local pair = path(a.group) .. " / " .. path(b.group)
			if not stuckSeen[pair] then
				stuckSeen[pair] = true
				table.insert(stuck, string.format("%s (%.1f) %s", pair, depth, tostring(a.c)))
			end
		end
	end
end

for _, cell in grid do
	for x = 1, #cell do
		for y = x + 1, #cell do
			visit(cell[x], cell[y])
		end
	end
end
for _, i in large do
	for j = 1, #boxes do
		visit(i, j)
	end
end

-- Schwebt: Breitensuche vom Boden aus
local grounded: { [number]: boolean } = {}
local queue = {}
for i, box in boxes do
	if ROOT_NAMES[box.part.Name] then
		grounded[i] = true
		table.insert(queue, i)
	end
end
local head = 1
while head <= #queue do
	local i = queue[head]
	head += 1
	for _, j in neighbours[i] do
		if not grounded[j] then
			grounded[j] = true
			table.insert(queue, j)
		end
	end
end

local floating: { [string]: { n: number, at: Vector3 } } = {}
local floatingParts = 0
local buried, outside = {}, {}
for i, box in boxes do
	if not grounded[i] and not wanted(box.part) then
		floatingParts += 1
		local key = path(box.group)
		local entry = floating[key]
		if not entry then
			floating[key] = { n = 1, at = box.c }
		else
			entry.n += 1
		end
	end
	local flat = Vector3.new(box.c.X, 0, box.c.Z).Magnitude
	if not ROOT_NAMES[box.part.Name] then
		if box.max.Y < GROUND_TOP - 0.05 and flat < ISLAND_RADIUS then
			table.insert(buried, path(box.part) .. " " .. tostring(box.c))
		end
		if flat > ISLAND_RADIUS + 1 and box.min.Y < 6 and box.max.Y > -4 and not wanted(box.part) then
			table.insert(outside, path(box.part) .. " " .. tostring(box.c))
		end
	end
end

local floatingList = {}
for key, entry in floating do
	table.insert(floatingList, string.format("%s x%d %s", key, entry.n, tostring(entry.at)))
end
table.sort(floatingList)

-- Loecher: Raster ueber die Insel
local holes = {}
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = characters
params.RespectCanCollide = true
for x = -ISLAND_RADIUS + 3, ISLAND_RADIUS - 3, 4 do
	for z = -ISLAND_RADIUS + 3, ISLAND_RADIUS - 3, 4 do
		if x * x + z * z < (ISLAND_RADIUS - 4) ^ 2 then
			if not workspace:Raycast(Vector3.new(x, 40, z), Vector3.new(0, -60, 0), params) then
				table.insert(holes, x .. "," .. z)
			end
		end
	end
	task.wait()
end

-- abgeschnittene Texte
local cut = {}
local function checkText(root: Instance)
	for _, d in root:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.Visible and not d.TextFits then
			local shown = true
			local current: Instance? = d
			while current and current ~= root do
				if current:IsA("GuiObject") and not current.Visible then
					shown = false
				elseif current:IsA("LayerCollector") and not current.Enabled then
					shown = false
				end
				current = current.Parent
			end
			if shown and d.AbsoluteSize.X > 0 then
				table.insert(cut, path(d) .. ' "' .. d.Text:sub(1, 40) .. '"')
			end
		end
	end
end
checkText(workspace)
checkText(Players.LocalPlayer.PlayerGui)

local function block(title: string, list: { string }, limit: number): string
	local out = { string.format("== %s: %d", title, #list) }
	for i = 1, math.min(limit, #list) do
		table.insert(out, list[i])
	end
	return table.concat(out, "\n")
end

local LIMIT = 25
return table.concat({
	string.format("sichtbare Teile: %d, schwebende Teile: %d", #boxes, floatingParts),
	block("SCHWEBT (Objekte)", floatingList, 60),
	block("VERSUNKEN", buried, LIMIT),
	block("STECKT", stuck, LIMIT),
	block("FLACKERN", flicker, LIMIT),
	block("RAND", outside, LIMIT),
	block("LOCH", holes, LIMIT),
	block("WAND", invisibleWalls, LIMIT),
	block("TEXT", cut, LIMIT),
}, "\n")
