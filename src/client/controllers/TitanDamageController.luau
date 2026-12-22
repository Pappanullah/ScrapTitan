--!strict
-- Sichtbarer Schaden am Titan (Referenz 094): Rauch bei unter 75, Funken bei unter 50, dichter Qualm und Glut bei unter 25 Prozent.
-- Liest nur das Attribut IntegrityPercent am ActiveTitan; hoechstens 3 Partikel-Quellen und 1 Licht je Titan.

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
	_stage = 0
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

	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 120, 40)
	glow.Range = 0
	glow.Brightness = 0
	glow.Parent = anchor
	_glow = glow
end

local function _apply(stage: number): ()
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
