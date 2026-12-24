--!strict
-- Treffer und Tod der Gegner am Client: Funken bei jedem Treffer (Attribut HitSeq), beim Tod (Attribut Dying)
-- fliegen bis zu 8 Teile als Kopien weg. Server schickt nur die Zaehler; hier gilt LowVfxMode.
-- Alle Effekte sind zeitlich begrenzt; hoechstens 24 gleichzeitig.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local EnemyFxController = {}

local MAX_LIVE = 24
local MAX_SHARDS = 8
local SPARK_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

local _player = Players.LocalPlayer
local _live = 0
local _connected: { [Instance]: boolean } = {}

local function _isLowVfx(): boolean
	return _player:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
end

local function _claim(seconds: number): boolean
	if _live >= MAX_LIVE then
		return false
	end
	_live += 1
	task.delay(seconds, function()
		_live = math.max(0, _live - 1)
	end)
	return true
end

local function _color(model: Model): Color3
	for _, child in model:GetChildren() do
		if child:IsA("BasePart") and child.Transparency < 1 then
			return child.Color
		end
	end
	return Color3.fromRGB(255, 200, 80)
end

local function _hit(model: Model): ()
	if not _claim(0.7) then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Name = "EnemyHitFx"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = model:GetPivot().Position + Vector3.new(0, 1.5, 0)
	anchor.Parent = Workspace
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARK_TEXTURE
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 235, 150), _color(model))
	sparks.Size = NumberSequence.new(1.2, 0)
	sparks.Lifetime = NumberRange.new(0.2, 0.45)
	sparks.Speed = NumberRange.new(12, 24)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Rate = 0
	sparks.Parent = anchor
	sparks:Emit(if _isLowVfx() then 3 else 8)
	Debris:AddItem(anchor, 0.7)
end

local function _shatter(model: Model): ()
	local count = if _isLowVfx() then 3 else MAX_SHARDS
	local origin = model:GetPivot().Position
	local made = 0
	for _, child in model:GetChildren() do
		if made >= count then
			break
		end
		if child:IsA("BasePart") and child.Transparency < 0.9 and child.Size.Magnitude > 0.5 then
			if not _claim(1.4) then
				break
			end
			local shard = child:Clone()
			for _, extra in shard:GetChildren() do
				if not extra:IsA("SpecialMesh") then
					extra:Destroy()
				end
			end
			shard.Anchored = false
			shard.CanCollide = false
			shard.CanQuery = false
			shard.CanTouch = false
			shard.Massless = true
			shard.Name = "EnemyShard"
			shard.Parent = Workspace
			local away = shard.Position - origin
			away = if away.Magnitude > 0.1 then away.Unit else Vector3.yAxis
			shard.AssemblyLinearVelocity = away * math.random(14, 26)
				+ Vector3.new(0, math.random(18, 30), 0)
			shard.AssemblyAngularVelocity =
				Vector3.new(math.random(-8, 8), math.random(-8, 8), math.random(-8, 8))
			Debris:AddItem(shard, 1.2)
			made += 1
		end
	end
	for _, child in model:GetChildren() do
		if child:IsA("BasePart") then
			child.Transparency = 1
		end
	end
end

local function _watch(model: Instance): ()
	if not model:IsA("Model") or _connected[model] then
		return
	end
	_connected[model] = true
	model:GetAttributeChangedSignal("HitSeq"):Connect(function()
		_hit(model)
	end)
	model:GetAttributeChangedSignal("Dying"):Connect(function()
		if model:GetAttribute("Dying") == true then
			if model:GetAttribute("AnimId") ~= nil then
				-- Animiertes Modell: erst zusammenbrechen (Clip death, gemessen ca. 1,2 s), dann zerspringen
				task.delay(1.3, function()
					if model.Parent then
						_shatter(model)
					end
				end)
			else
				_shatter(model)
			end
		end
	end)
	model.Destroying:Connect(function()
		_connected[model] = nil
	end)
end

function EnemyFxController.init(): ()
	task.spawn(function()
		local folder = Workspace:WaitForChild("ZoneEnemies", 60)
		if not folder then
			return
		end
		for _, child in folder:GetChildren() do
			_watch(child)
		end
		folder.ChildAdded:Connect(_watch)
	end)
end

return EnemyFxController
