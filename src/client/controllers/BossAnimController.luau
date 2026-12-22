--!strict
-- Boss lebt: atmet im Leerlauf, holt vor jedem Angriff sichtbar aus (steigt, lehnt sich zurueck, zittert)
-- und schlaegt beim Wurf nach vorn. Rein am Client; der Server aendert die Lage des Bosses nie.
-- Liest nur die Attribute Callout/CalloutAt/CalloutFor/Phase am Boss-Modell (Ordner Workspace.ZoneBosses).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BossAnimController = {}

local RANGE = 260
local RELEASE = 0.45
local PHASE_SHAKE = 1.2

local _player = Players.LocalPlayer
local _base: { [Model]: CFrame } = {}
local _lastApplied: { [Model]: CFrame } = {}
local _phase: { [Model]: number } = {}
local _phaseAt: { [Model]: number } = {}
local _conn: RBXScriptConnection? = nil

local function _offset(model: Model, now: number, serverNow: number): CFrame
	local at = (model:GetAttribute("CalloutAt") :: number?) or -100
	local length = (model:GetAttribute("CalloutFor") :: number?) or 0
	local elapsed = serverNow - at
	local lift = math.sin(now * 1.6) * 0.5
	local pitch = math.sin(now * 1.1) * 0.02
	local yaw = math.sin(now * 0.8) * 0.05
	local roll = 0.0
	local shakeX, shakeZ = 0.0, 0.0
	if length > 0 and elapsed >= 0 and elapsed < length then
		-- Auftakt: wird groesser, lehnt sich zurueck, zittert staerker
		local p = elapsed / length
		lift += p * p * 3.5
		pitch -= p * 0.2
		local tremble = p * 0.5
		shakeX = math.sin(now * 55) * tremble
		shakeZ = math.cos(now * 47) * tremble
	elseif length > 0 and elapsed >= length and elapsed < length + RELEASE then
		-- Wurf: schneller Schlag nach vorn, dann zurueck in die Ruhe
		local q = (elapsed - length) / RELEASE
		local ease = (1 - q) * (1 - q)
		pitch += ease * 0.3
		lift -= ease * 1.8
	end
	local phase = (model:GetAttribute("Phase") :: number?) or 1
	local lastPhase = _phase[model]
	if lastPhase and phase ~= lastPhase then
		_phaseAt[model] = now
	end
	_phase[model] = phase
	local since = now - (_phaseAt[model] or -100)
	if since >= 0 and since < PHASE_SHAKE then
		-- Phasenwechsel: Boss bruellt und schuettelt sich
		local k = 1 - since / PHASE_SHAKE
		shakeX += math.sin(now * 60) * 1.2 * k
		shakeZ += math.cos(now * 52) * 1.2 * k
		lift += math.sin(since * math.pi) * 2
		roll = math.sin(now * 40) * 0.05 * k
	end
	return CFrame.new(shakeX, lift, shakeZ) * CFrame.Angles(pitch, yaw, roll)
end

local function _step(): ()
	local folder = Workspace:FindFirstChild("ZoneBosses")
	if not folder then
		return
	end
	local character = _player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local now = os.clock()
	local serverNow = Workspace:GetServerTimeNow()
	for _, model in folder:GetChildren() do
		if not model:IsA("Model") then
			continue
		end
		local pivot = model:GetPivot()
		local known = _lastApplied[model]
		-- Server hat den Boss verschoben (neu entstanden): Grundlage neu merken
		if not _base[model] or not known or (pivot.Position - known.Position).Magnitude > 0.5 then
			_base[model] = pivot
		end
		local base = _base[model]
		if root and root:IsA("BasePart") and (root.Position - base.Position).Magnitude > RANGE then
			continue
		end
		local target = base * _offset(model, now, serverNow)
		model:PivotTo(target)
		_lastApplied[model] = target
	end
end

function BossAnimController.init(): ()
	if _conn then
		return
	end
	_conn = RunService.RenderStepped:Connect(_step)
	Workspace.DescendantRemoving:Connect(function(removed: Instance)
		if removed:IsA("Model") then
			_base[removed] = nil
			_lastApplied[removed] = nil
			_phase[removed] = nil
			_phaseAt[removed] = nil
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		if player == _player and _conn then
			_conn:Disconnect()
			_conn = nil
		end
	end)
end

return BossAnimController
