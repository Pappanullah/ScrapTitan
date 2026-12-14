--!strict
-- Spielplatz auf dem eigenen Geraet: Trampoline werfen mit jedem Sprung hoeher,
-- eingesammelte Muenzen werden ausgeblendet.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local PlayFun = {}

local JUMPS = { 70, 86, 100 } -- etwa 12, 19 und 26 Studs hoch
local CHAIN_SECONDS = 1.6 -- so lange zaehlt der naechste Sprung als Serie

local _localPlayer = Players.LocalPlayer
local _initialized = false
local _chain = 0
local _lastBounce = 0
local _airSeconds = 0

local REACH = 6 -- wie beim Server (BonusCoinService)
local CONFIRM_SECONDS = 3
-- selbst beruehrt: sofort ausblenden, auch wenn der Server erst spaeter antwortet
local _grabbedAt: { [string]: number } = {}

local function _bounce(humanoid: Humanoid, root: BasePart, speed: number): ()
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	local velocity = root.AssemblyLinearVelocity
	-- wer nicht lenkt, bleibt ueber dem Tuch statt wegzutreiben
	local side = if humanoid.MoveDirection.Magnitude > 0.1
		then Vector3.new(velocity.X, 0, velocity.Z)
		else Vector3.zero
	root.AssemblyLinearVelocity = side + Vector3.new(0, speed, 0)
end

local function _step(): ()
	local character = _localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end
	local now = os.clock()
	if now - _lastBounce < 0.25 or root.AssemblyLinearVelocity.Y > 2 then
		return
	end
	for _, mat in CollectionService:GetTagged("Trampoline") do
		if not mat:IsA("BasePart") then
			continue
		end
		local offset = root.Position - mat.Position
		local radius = mat.Size.Y / 2
		if
			Vector2.new(offset.X, offset.Z).Magnitude <= radius
			and offset.Y > 0
			and offset.Y < 4.5
		then
			-- Flugzeit zaehlt nicht mit: nur wer gleich wieder landet, steigt weiter
			if now - _lastBounce - _airSeconds > CHAIN_SECONDS then
				_chain = 0
			end
			_chain = math.min(_chain + 1, #JUMPS)
			local speed = JUMPS[_chain]
			_airSeconds = 2 * speed / workspace.Gravity
			_lastBounce = now
			_bounce(humanoid, root, speed)
			FeedbackController.playSfx("JETPACK_BOOST")
			return
		end
	end
end

local function _showCoins(): ()
	local character = _localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local now = os.clock()
	for _, coin in CollectionService:GetTagged("BonusCoin") do
		local id = coin:GetAttribute("CoinId")
		if not coin:IsA("BasePart") or type(id) ~= "string" then
			continue
		end
		local taken = _localPlayer:GetAttribute("Coin_" .. id) == true
		local near = root ~= nil
			and root:IsA("BasePart")
			and (root.Position - coin.Position).Magnitude <= REACH
		local grabbed = _grabbedAt[id]
		if near and not taken and not grabbed then
			grabbed = now
			_grabbedAt[id] = now
			FeedbackController.playSfx("SCRAP_PICKUP")
		elseif grabbed and not near and now - grabbed > CONFIRM_SECONDS then
			-- erst wieder scharf, wenn man weg ist
			_grabbedAt[id] = nil
			grabbed = nil
		end
		-- kam keine Bestaetigung, erscheint die Muenze wieder
		local hidden = taken or (grabbed ~= nil and now - grabbed < CONFIRM_SECONDS)
		coin.LocalTransparencyModifier = if hidden then 1 else 0
		for _, mark in coin:GetChildren() do
			if mark:IsA("SurfaceGui") then
				mark.Enabled = not hidden
			end
		end
	end
end

function PlayFun.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	RunService.Heartbeat:Connect(_step)
	RunService.RenderStepped:Connect(_showCoins)
end

return PlayFun
