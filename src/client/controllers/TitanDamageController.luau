--!strict
-- Sichtbarer Schaden am Titan (Referenz 094): Rauch bei unter 75, Funken bei unter 50, dichter Qualm und Glut bei unter 25 Prozent.
-- Liest nur das Attribut IntegrityPercent am ActiveTitan; hoechstens 3 Partikel-Quellen und 1 Licht je Titan.
-- Dazu Rost (Farbschleier per Highlight) und Risse (duenne dunkle Teile, an Titan-Teile geschweisst,
-- hoechstens 18 Teile, bei LowVfxMode die Haelfte). Die Risse der letzten Stufe glimmen orange.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local TitanDamageController = {}

local SMOKE_TEXTURE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

local _localPlayer = Players.LocalPlayer
local _folder: Folder? = nil
local _anchor: Part? = nil
local _smoke: ParticleEmitter? = nil
local _sparks: ParticleEmitter? = nil
local _glow: PointLight? = nil
local _conn: RBXScriptConnection? = nil
local _stage = 0
local _rust: Highlight? = nil
local _cracks: { BasePart } = {}
local _crackPlan: { { part: BasePart, face: Vector3, along: number, slide: Vector2 } } = {}

local MAX_CRACK_PARTS = 18
local RUST_BY_STAGE = {
	[0] = { transparency = 1, color = Color3.fromRGB(150, 90, 40) },
	[1] = { transparency = 0.78, color = Color3.fromRGB(165, 85, 30) },
	[2] = { transparency = 0.62, color = Color3.fromRGB(130, 60, 25) },
	[3] = { transparency = 0.48, color = Color3.fromRGB(85, 36, 20) },
}
local CRACKS_BY_STAGE = { [0] = 0, [1] = 3, [2] = 6, [3] = 9 }

local function _isLowVfx(): boolean
	return _localPlayer:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
end

local function _clear(): ()
	if _conn then
		_conn:Disconnect()
		_conn = nil
	end
	if _folder then
		_folder:Destroy()
	end
	_folder, _anchor, _smoke, _sparks, _glow = nil, nil, nil, nil, nil
	if _rust then
		_rust:Destroy()
		_rust = nil
	end
	for _, crack in _cracks do
		crack:Destroy()
	end
	table.clear(_cracks)
	table.clear(_crackPlan)
	_stage = 0
end

local FACES = {
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.yAxis,
	-Vector3.yAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
}

-- Plan: welche Teile Risse bekommen (feste Reihenfolge je Titan, damit die Risse bei jeder Stufe gleich bleiben)
local function _planCracks(model: Model): ()
	local candidates: { BasePart } = {}
	for _, desc in model:GetDescendants() do
		if
			desc:IsA("BasePart")
			and desc.Transparency < 0.5
			and desc.Name ~= "TitanCore"
			and not desc:FindFirstAncestor("WeakpointMark")
			and math.max(desc.Size.X, desc.Size.Y, desc.Size.Z) >= 3
		then
			table.insert(candidates, desc)
		end
	end
	table.sort(candidates, function(a: BasePart, b: BasePart): boolean
		return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z
	end)
	local rng = Random.new(7)
	local pool = math.min(#candidates, 40)
	for _ = 1, 9 do
		if pool == 0 then
			break
		end
		local part = candidates[rng:NextInteger(1, pool)]
		-- nur Flaechen, die nach vorn (Kamera-Seite des Titans, +Z) oder nach oben zeigen
		local face = FACES[1]
		for _ = 1, 12 do
			local pick = FACES[rng:NextInteger(1, #FACES)]
			local worldNormal = part.CFrame:VectorToWorldSpace(pick)
			face = pick
			if worldNormal.Z > 0.5 or worldNormal.Y > 0.6 then
				break
			end
		end
		table.insert(_crackPlan, {
			part = part,
			face = face,
			along = rng:NextNumber(0, math.pi),
			slide = Vector2.new(rng:NextNumber(-0.3, 0.3), rng:NextNumber(-0.3, 0.3)),
		})
	end
end

-- ein Riss = zwei Teile (langer Strich plus kurzer Knick), flach auf der Flaeche, fest am Teil
local function _makeCrack(
	entry: { part: BasePart, face: Vector3, along: number, slide: Vector2 },
	glow: boolean
): ()
	local part = entry.part
	if not part.Parent then
		return
	end
	local cf = part.CFrame
	local normal = cf:VectorToWorldSpace(entry.face)
	local half = part.Size / 2
	local local3 = Vector3.new(
		entry.face.X * half.X + entry.slide.X * part.Size.X * (1 - math.abs(entry.face.X)),
		entry.face.Y * half.Y + entry.slide.Y * part.Size.Y * (1 - math.abs(entry.face.Y)),
		entry.face.Z * half.Z
	)
	local pos = cf:PointToWorldSpace(local3) + normal * 0.08
	local side = if math.abs(normal.Y) > 0.9
		then Vector3.xAxis
		else normal:Cross(Vector3.yAxis).Unit
	side = CFrame.fromAxisAngle(normal, entry.along):VectorToWorldSpace(side)
	local base = CFrame.fromMatrix(pos, side, normal)
	local length = math.clamp(math.min(part.Size.X, part.Size.Y, part.Size.Z) * 2, 3, 9)
	local specs = {
		{ off = CFrame.new(), size = Vector3.new(length, 0.3, 0.55) },
		{
			off = CFrame.new(length * 0.42, 0, length * 0.18) * CFrame.Angles(0, math.rad(-35), 0),
			size = Vector3.new(length * 0.55, 0.3, 0.45),
		},
	}
	for _, spec in specs do
		local crack = Instance.new("Part")
		crack.Name = "DamageCrack"
		crack.Size = spec.size
		crack.Color = if glow then Color3.fromRGB(255, 130, 40) else Color3.fromRGB(26, 20, 18)
		crack.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
		crack.Massless = true
		crack.CanCollide = false
		crack.CanQuery = false
		crack.CanTouch = false
		crack.CastShadow = false
		crack.Anchored = false
		crack.CFrame = base * spec.off
		crack.Parent = part
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = part
		weld.Part1 = crack
		weld.Parent = crack
		table.insert(_cracks, crack)
	end
end

local function _applyBody(stage: number): ()
	local rust = _rust
	if rust then
		local spec = RUST_BY_STAGE[stage]
		rust.FillColor = spec.color
		rust.FillTransparency = spec.transparency
	end
	-- Glimmen der Risse (jedes zweite Paar) ab Stufe 3, gilt auch fuer schon gebaute
	for i, crack in _cracks do
		local glowing = stage >= 3 and ((i + 1) // 2) % 2 == 0
		crack.Color = if glowing then Color3.fromRGB(255, 130, 40) else Color3.fromRGB(26, 20, 18)
		crack.Material = if glowing then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	local want = CRACKS_BY_STAGE[stage]
	if _isLowVfx() then
		want = math.floor(want / 2)
	end
	want = math.min(want, math.floor(MAX_CRACK_PARTS / 2))
	local have = #_cracks // 2
	if want < have then
		for i = #_cracks, want * 2 + 1, -1 do
			local crack = table.remove(_cracks, i)
			if crack then
				crack:Destroy()
			end
		end
	else
		for i = have + 1, want do
			local entry = _crackPlan[i]
			if entry then
				_makeCrack(entry, stage >= 3 and i % 2 == 0)
			end
		end
	end
end

local function _stageFor(integrity: number): number
	if integrity < 25 then
		return 3
	elseif integrity < 50 then
		return 2
	elseif integrity < 75 then
		return 1
	end
	return 0
end

local function _build(model: Model): ()
	local top = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if not top then
		return
	end
	local size = model:GetExtentsSize()
	local folder = Instance.new("Folder")
	folder.Name = "TitanDamageFx"
	folder.Parent = Workspace
	_folder = folder

	-- unsichtbarer Anker an der Schulter-Hoehe des Titans; nie kollidierend, nie abfragbar
	local anchor = Instance.new("Part")
	anchor.Name = "DamageAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(2, 2, 2)
	local boxCenter = model:GetBoundingBox().Position
	anchor.CFrame = CFrame.new(boxCenter + Vector3.new(0, size.Y * 0.15, 0))
	anchor.Parent = folder
	_anchor = anchor

	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = SMOKE_TEXTURE
	smoke.Color = ColorSequence.new(Color3.fromRGB(150, 140, 135))
	smoke.Size = NumberSequence.new(size.Y * 0.12, size.Y * 0.32)
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Lifetime = NumberRange.new(2, 3.5)
	smoke.Speed = NumberRange.new(4, 8)
	smoke.SpreadAngle = Vector2.new(25, 25)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.LightInfluence = 0
	smoke.Rate = 0
	smoke.Parent = anchor
	_smoke = smoke

	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARK_TEXTURE
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 190, 70))
	sparks.Size = NumberSequence.new(1.6, 0)
	sparks.Lifetime = NumberRange.new(0.4, 0.9)
	sparks.Speed = NumberRange.new(10, 22)
	sparks.SpreadAngle = Vector2.new(70, 70)
	sparks.Acceleration = Vector3.new(0, -30, 0)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Rate = 0
	sparks.Parent = anchor
	_sparks = sparks

	local rust = Instance.new("Highlight")
	rust.Name = "TitanRustTint"
	rust.FillColor = RUST_BY_STAGE[0].color
	rust.FillTransparency = 1
	rust.OutlineTransparency = 1
	rust.DepthMode = Enum.HighlightDepthMode.Occluded
	rust.Parent = model
	_rust = rust
	_planCracks(model)

	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 120, 40)
	glow.Range = 0
	glow.Brightness = 0
	glow.Parent = anchor
	_glow = glow
end

local function _apply(stage: number): ()
	_applyBody(stage)
	local smoke, sparks, glow = _smoke, _sparks, _glow
	if not smoke or not sparks or not glow then
		return
	end
	if _isLowVfx() then
		-- schlanke Stufe: nur Qualm, keine Funken, kein Licht
		smoke.Rate = if stage >= 1 then 3 + stage * 2 else 0
		sparks.Rate = 0
		glow.Range = 0
		glow.Brightness = 0
		return
	end
	smoke.Rate = if stage == 0 then 0 elseif stage == 1 then 8 elseif stage == 2 then 16 else 30
	sparks.Rate = if stage == 2 then 6 elseif stage == 3 then 14 else 0
	glow.Range = if stage == 3 then 28 else 0
	glow.Brightness = if stage == 3 then 1.4 else 0
	if stage > _stage then
		smoke:Emit(10 + stage * 6)
	end
end

local function _watch(model: Model): ()
	_clear()
	_build(model)
	local function refresh(): ()
		local value = model:GetAttribute("IntegrityPercent")
		local integrity = if type(value) == "number" then value else 100
		local stage = _stageFor(integrity)
		if stage ~= _stage then
			_apply(stage)
			_stage = stage
		end
	end
	_conn = model:GetAttributeChangedSignal("IntegrityPercent"):Connect(refresh)
	refresh()
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then
			_clear()
		end
	end)
end

function TitanDamageController.init(): ()
	local existing = Workspace:FindFirstChild("ActiveTitan")
	if existing and existing:IsA("Model") then
		_watch(existing)
	end
	Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == "ActiveTitan" and child:IsA("Model") then
			_watch(child)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		if player == _localPlayer then
			_clear()
		end
	end)
end

return TitanDamageController
