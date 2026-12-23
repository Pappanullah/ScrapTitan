--!strict
-- Gemeinsame Angriffs-Effekte fuer Gegner: echtes Geschoss im Wurfbogen und Einschlag (Ring, Funken, Staub).
-- Physik statt Tween (laeuft bei jedem Spieler fluessig); alles wird per Debris aufgeraeumt, hoechstens 24 gleichzeitig.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local AttackFx = {}

local MAX_LIVE = 24
local _live = 0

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

-- vor einem Mehrfach-Angriff pruefen, ob genug Effekt-Plaetze frei sind (ein Burst zaehlt wie ein Platz)
function AttackFx.canSpend(count: number): boolean
	return _live + count * 2 <= MAX_LIVE
end

function AttackFx.burst(at: Vector3, radius: number, color: Color3, groundY: number): ()
	if not _claim(1.5) then
		return
	end
	local ring = Instance.new("Part")
	ring.Name = "ImpactRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.5, 2, 2)
	ring.CFrame = CFrame.new(at.X, groundY + 0.4, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Color = color
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.2
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring:SetAttribute("KeepColor", true)
	ring.Parent = Workspace
	TweenService
		:Create(ring, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.5, radius * 2, radius * 2),
			Transparency = 1,
		})
		:Play()
	Debris:AddItem(ring, 0.5)

	local anchor = Instance.new("Part")
	anchor.Name = "ImpactFx"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = Vector3.new(at.X, groundY + 1, at.Z)
	anchor.Parent = Workspace
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color)
	sparks.Size = NumberSequence.new(1.6, 0)
	sparks.Lifetime = NumberRange.new(0.4, 0.8)
	sparks.Speed = NumberRange.new(14, 28)
	sparks.SpreadAngle = Vector2.new(80, 80)
	sparks.Acceleration = Vector3.new(0, -50, 0)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Rate = 0
	sparks.Parent = anchor
	sparks:Emit(16)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(Color3.fromRGB(190, 175, 150))
	dust.Size = NumberSequence.new(2, 6)
	dust.Transparency = NumberSequence.new(0.35, 1)
	dust.Lifetime = NumberRange.new(0.6, 1)
	dust.Speed = NumberRange.new(5, 10)
	dust.SpreadAngle = Vector2.new(180, 20)
	dust.LightInfluence = 0
	dust.Rate = 0
	dust.Parent = anchor
	dust:Emit(8)
	Debris:AddItem(anchor, 1.5)
end

function AttackFx.projectile(
	from: Vector3,
	to: Vector3,
	seconds: number,
	color: Color3,
	radius: number,
	groundY: number
): ()
	if not _claim(seconds + 0.2) then
		AttackFx.burst(to, radius, color, groundY)
		return
	end
	local orb = Instance.new("Part")
	orb.Name = "EnemyProjectile"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * math.clamp(radius * 0.5, 1.4, 3.5)
	orb.Color = color
	orb.Material = Enum.Material.Neon
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	orb.Massless = true
	orb:SetAttribute("KeepColor", true)
	orb.CFrame = CFrame.new(from)
	orb.Parent = Workspace
	local gravity = Workspace.Gravity
	orb.AssemblyLinearVelocity = (to - from - Vector3.new(0, -gravity, 0) * 0.5 * seconds * seconds)
		/ seconds

	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, orb.Size.Y * 0.4, 0)
	a0.Parent = orb
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -orb.Size.Y * 0.4, 0)
	a1.Parent = orb
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(color, Color3.fromRGB(255, 240, 180))
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.Lifetime = 0.4
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Parent = orb
	Debris:AddItem(orb, seconds + 0.3)
	task.delay(seconds, function()
		if orb.Parent then
			orb:Destroy()
		end
		AttackFx.burst(to, radius, color, groundY)
	end)
end

-- Koerper-Auftakt: 0..1 Fortschritt -> Versatz; je Typ eine eigene Pose (M-0552):
-- Springer geht tief in die Hocke, Bluete pumpt sich auf, Charger scharrt mit gesenktem Kopf,
-- Heiler hebt sich mit zurueckgelehntem Oberkoerper (Arme hoch). Alle anderen: duecken, zurueck, zittern.
function AttackFx.windupOffset(progress: number, now: number, kind: string?): CFrame
	local p = math.clamp(progress, 0, 1)
	if kind == "jumper" then
		-- Hocke: tief runter, Oberkoerper leicht nach vorn, nur ein feines Zittern
		local shake = 0.08 * p
		return CFrame.new(math.sin(now * 40) * shake, -1.6 * p * p, 0)
			* CFrame.Angles(0.22 * p, 0, 0)
	elseif kind == "bloom" then
		-- Aufblaehen: steigt an und pumpt immer schneller auf und ab
		local pump = math.abs(math.sin(now * (6 + 10 * p))) * 0.55 * p
		return CFrame.new(0, 0.5 * p + pump, 0)
	elseif kind == "charger" then
		-- Scharren: Kopf gesenkt, stampft im Takt, rueckt einen Schritt zurueck
		local stamp = math.abs(math.sin(now * 12)) * 0.45 * p
		return CFrame.new(0, -0.3 * p + stamp, 0.7 * p) * CFrame.Angles(0.32 * p, 0, 0)
	elseif kind == "mender" then
		-- Arme hoch: hebt sich, lehnt nach hinten, schwingt langsam hin und her
		return CFrame.new(math.sin(now * 5) * 0.25 * p, 0.9 * p, 0)
			* CFrame.Angles(-0.4 * p, 0, math.sin(now * 5) * 0.08 * p)
	end
	local crouch = -0.9 * p * p
	local pitch = -0.28 * p
	local shake = 0.35 * p
	return CFrame.new(math.sin(now * 52) * shake, crouch, math.cos(now * 44) * shake)
		* CFrame.Angles(pitch, 0, 0)
end

return AttackFx
