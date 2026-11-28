--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sounds = require(Shared:WaitForChild("config"):WaitForChild("Sounds"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = {}

local _localPlayer = Players.LocalPlayer
local _rng = Random.new()
local _shakeAmplitude = 0
local _shakeEndTime = 0
local _shakeDuration = 0.01
local _lastKnownCash: number? = nil
local _wasAlarmActive = false
local _fxGui: ScreenGui? = nil

local function _ensureFxGui(): ScreenGui
	if _fxGui and _fxGui.Parent then
		return _fxGui
	end
	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanFeedbackGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = playerGui
	_fxGui = gui
	return gui
end

function FeedbackController.playSfx(key: Sounds.SoundKey): ()
	local spec = Sounds.SLOTS[key]
	if not spec then
		return
	end

	local sound = Instance.new("Sound")
	sound.SoundId = spec.id
	sound.Volume = spec.volume
	sound.PlaybackSpeed = math.max(0.25, spec.pitch + _rng:NextNumber(-spec.jitter, spec.jitter))
	sound.Parent = SoundService
	pcall(function()
		sound:Play()
	end)
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
	task.delay(4, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

function FeedbackController.shake(intensity: number, duration: number): ()
	_shakeAmplitude = math.max(_shakeAmplitude, intensity)
	_shakeDuration = math.max(0.05, duration)
	_shakeEndTime = os.clock() + _shakeDuration
end

function FeedbackController.flashPart(part: BasePart): ()
	if not part.Parent then
		return
	end
	local existing = part:FindFirstChild("CutHitFlash")
	if existing then
		existing:Destroy()
	end

	local flash = Instance.new("Highlight")
	flash.Name = "CutHitFlash"
	flash.FillColor = Color3.fromRGB(255, 245, 190)
	flash.FillTransparency = 0.25
	flash.OutlineColor = Color3.fromRGB(255, 200, 75)
	flash.OutlineTransparency = 0
	flash.Parent = part

	task.delay(0.11, function()
		if flash.Parent then
			flash:Destroy()
		end
	end)
end

function FeedbackController.spawnCashPopup(delta: number): ()
	if delta <= 0 then
		return
	end
	local gui = _ensureFxGui()

	local popup = Instance.new("TextLabel")
	popup.Size = UDim2.fromOffset(180, 36)
	popup.Position = UDim2.new(0.5, _rng:NextInteger(-55, 55), 0.72, 0)
	popup.AnchorPoint = Vector2.new(0.5, 0.5)
	popup.BackgroundTransparency = 1
	popup.Text = string.format("+$%d", math.floor(delta))
	popup.TextColor3 = Color3.fromRGB(100, 255, 145)
	popup.TextStrokeColor3 = Color3.fromRGB(15, 25, 18)
	popup.TextStrokeTransparency = 0.2
	popup.TextScaled = true
	popup.Font = Enum.Font.GothamBold
	popup.Parent = gui

	local tween = TweenService:Create(
		popup,
		TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Position = popup.Position - UDim2.fromOffset(0, 70),
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		}
	)
	tween:Play()
	tween.Completed:Connect(function()
		popup:Destroy()
	end)
end

function FeedbackController.showGlobalBanner(title: string, subtitle: string, accentColor: Color3): ()
	local gui = _ensureFxGui()

	local banner = Instance.new("Frame")
	banner.Size = UDim2.fromOffset(440, 66)
	banner.Position = UDim2.new(0.5, 0, 0, -80)
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	banner.BackgroundTransparency = 0.1
	banner.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = banner

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor
	stroke.Thickness = 2.5
	stroke.Parent = banner

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0.52, 0)
	titleLbl.Position = UDim2.fromOffset(10, 4)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = accentColor
	titleLbl.TextScaled = true
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -20, 0.4, 0)
	subLbl.Position = UDim2.new(0, 10, 0.54, 0)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subtitle
	subLbl.TextColor3 = Color3.fromRGB(235, 240, 245)
	subLbl.TextScaled = true
	subLbl.Font = Enum.Font.Gotham
	subLbl.Parent = banner

	TweenService:Create(
		banner,
		TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0.5, 0, 0, 96) }
	):Play()

	task.delay(3.5, function()
		if not banner.Parent then
			return
		end
		local out = TweenService:Create(
			banner,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(0.5, 0, 0, -80) }
		)
		out:Play()
		out.Completed:Connect(function()
			banner:Destroy()
		end)
	end)
end

function FeedbackController.init(): ()
	_ensureFxGui()

	RunService:BindToRenderStep("ScrapTitanCameraShake", Enum.RenderPriority.Camera.Value + 1, function()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local now = os.clock()
		if now < _shakeEndTime and _shakeAmplitude > 0.01 then
			local remainingRatio = (_shakeEndTime - now) / _shakeDuration
			local mag = _shakeAmplitude * math.clamp(remainingRatio, 0, 1)
			local offset = Vector3.new(
				_rng:NextNumber(-mag, mag),
				_rng:NextNumber(-mag, mag),
				_rng:NextNumber(-mag * 0.5, mag * 0.5)
			)
			camera.CFrame = camera.CFrame * CFrame.new(offset)
		else
			_shakeAmplitude = 0
		end
	end)

	Remotes.get("CutFeedback").OnClientEvent:Connect(function(targetPart: unknown)
		FeedbackController.playSfx("CUT_TICK")
		FeedbackController.shake(0.16, 0.12)
		if typeof(targetPart) == "Instance" and targetPart:IsA("BasePart") then
			FeedbackController.flashPart(targetPart)
		end
	end)

	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		if payload.active and not _wasAlarmActive then
			_wasAlarmActive = true
			FeedbackController.shake(0.75, 0.9)
		elseif not payload.active then
			_wasAlarmActive = false
		end
	end)

	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		if _lastKnownCash ~= nil then
			local delta = payload.cash - _lastKnownCash
			if delta >= 15 then
				FeedbackController.spawnCashPopup(delta)
				FeedbackController.playSfx("CASH_SELL")
			end
		end
		_lastKnownCash = payload.cash
	end)

	Remotes.get("SpinResult").OnClientEvent:Connect(function(payload: Remotes.SpinResultPayload)
		if payload.tier == "Mythic" or payload.tier == "Epic" then
			FeedbackController.playSfx("MYTHIC_DROP")
			FeedbackController.shake(0.45, 0.45)
			local color = if payload.tier == "Mythic"
				then Color3.fromRGB(220, 90, 255)
				else Color3.fromRGB(0, 240, 255)
			FeedbackController.showGlobalBanner(
				string.format("%s FUND!", string.upper(payload.tier)),
				payload.displayName,
				color
			)
		end
	end)

	Remotes.get("ServerEventBanner").OnClientEvent:Connect(function(payload: Remotes.ServerEventBannerPayload)
		if payload.active then
			FeedbackController.playSfx("MYTHIC_DROP")
			FeedbackController.showGlobalBanner(
				"SERVER-WEITES 2× EVENT!",
				string.format("Gezündet von %s — 2× Luck & 2× Overcharge!", payload.triggeredBy),
				Color3.fromRGB(255, 215, 65)
			)
		end
	end)
end

return FeedbackController
