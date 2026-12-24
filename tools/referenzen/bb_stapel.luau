--!strict
-- Stapel-Bruecke Claude Design -> Spiel (Studio, Edit-Modus, per execute_luau). Baut mehrere BB_<Id> in einem Lauf.
-- Erwartet je Eintrag ein importiertes Modell `<Id>_import` im Workspace (per insert_asset nach "Upload jetzt").
-- Pro Modell wie bb_bauen.luau: Boden Y = 0, Mitte 0, 180 Grad gedreht (Importer +Z, Spiel -Z), flache MeshPart-Liste,
-- Color weiss, Neon + Attribut Glow bei Hex aus MESH_GLOW, alte BB_<Id> wird zu BB_<Id>_alt (nichts geloescht).
-- tools/referenzen/stapel.py --luau ersetzt die Zeilen zwischen STAPEL-ANFANG und STAPEL-ENDE durch die Liste.
-- Rueckgabe: je Modell eine Zeile mit Teilen, Glow, Box gegen Ziel und tiefstem Punkt. Speichert nichts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- STAPEL-ANFANG
local STAPEL: { { id: string, target: Vector3 } } = {
	{ id = "LavaSlug", target = Vector3.new(6.6, 4.8, 7.0) },
	{ id = "SnowGolem", target = Vector3.new(12.2, 9.8, 6.0) },
}
-- STAPEL-ENDE

local MESH_GLOW: { [string]: boolean } = {
	FFF0A0 = true,
	["3CC8FF"] = true,
	FFB3B8 = true,
	F7F0C0 = true,
	["9CFF3C"] = true,
	FF4FD8 = true,
	FF7A1A = true,
	["7FE8FF"] = true,
	FF3B4E = true,
	B26BFF = true,
	["5CFFB0"] = true,
}

local function boxOf(list: { BasePart }): (Vector3, Vector3)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in list do
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local offset =
						CFrame.new(sx * p.Size.X / 2, sy * p.Size.Y / 2, sz * p.Size.Z / 2)
					local w = (p.CFrame * offset).Position
					lo = Vector3.new(math.min(lo.X, w.X), math.min(lo.Y, w.Y), math.min(lo.Z, w.Z))
					hi = Vector3.new(math.max(hi.X, w.X), math.max(hi.Y, w.Y), math.max(hi.Z, w.Z))
				end
			end
		end
	end
	return lo, hi
end

local function baue(assets: Instance, id: string, target: Vector3): string
	local source = workspace:FindFirstChild(id .. "_import")
	if not source then
		return id .. ": FEHLT Quelle " .. id .. "_import"
	end
	local parts: { BasePart } = {}
	for _, d in source:GetDescendants() do
		if d:IsA("MeshPart") then
			table.insert(parts, d)
		end
	end
	if #parts == 0 then
		return id .. ": FEHLT MeshParts"
	end
	local lo, hi = boxOf(parts)
	local mitte = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
	local toOrigin = CFrame.Angles(0, math.pi, 0) * mitte:Inverse()
	local alt = assets:FindFirstChild("BB_" .. id)
	if alt then
		local weg = assets:FindFirstChild("BB_" .. id .. "_alt")
		alt.Name = if weg
			then "BB_" .. id .. "_alt_" .. tostring(os.time())
			else "BB_" .. id .. "_alt"
	end
	local template = Instance.new("Model")
	template.Name = "BB_" .. id
	local glow = 0
	local hexCount = 0
	for _, p in parts do
		local c = p:Clone()
		for _, k in c:GetChildren() do
			if k:IsA("Motor6D") then
				k:Destroy()
			end
		end
		local hex = string.match(p.Name, "__(%x%x%x%x%x%x)$")
		if hex then
			hexCount += 1
		end
		local g = hex ~= nil and MESH_GLOW[string.upper(hex)] == true
		c.CFrame = toOrigin * p.CFrame
		c.Anchored = true
		c.Color = Color3.new(1, 1, 1)
		c.Material = if g then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if g then
			c:SetAttribute("Glow", true)
			glow += 1
		end
		c.Parent = template
	end
	template.Parent = assets
	local neu: { BasePart } = {}
	for _, c in template:GetChildren() do
		if c:IsA("BasePart") then
			table.insert(neu, c)
		end
	end
	local a, b = boxOf(neu)
	local s = b - a
	local abw = math.max(
		math.abs(s.X / target.X - 1),
		math.abs(s.Y / target.Y - 1),
		math.abs(s.Z / target.Z - 1)
	)
	return string.format(
		"BB_%s: %d Teile, %d Hex, %d Glow, Box %.2f x %.2f x %.2f, Ziel %.2f x %.2f x %.2f, Abweichung %.1f%%, unten %.3f%s",
		id,
		#neu,
		hexCount,
		glow,
		s.X,
		s.Y,
		s.Z,
		target.X,
		target.Y,
		target.Z,
		abw * 100,
		a.Y,
		if abw > 0.05 then "  <-- ZU GROSS ODER KLEIN" else ""
	)
end

local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets fehlt")
local zeilen: { string } = {}
for _, e in STAPEL do
	table.insert(zeilen, baue(assets, e.id, e.target))
end
return table.concat(zeilen, "\n")
