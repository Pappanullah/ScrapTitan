--!strict
-- Lebensleiste fuer Bosse der Zonen: liest nur die Attribute der Modelle in Workspace.ZoneBosses.
-- Eigenes ScreenGui, damit MainHud unberuehrt bleibt.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AsphaltAudioAssets = require(Shared:WaitForChild("config"):WaitForChild("AsphaltAudioAssets"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local BossBarController = {}

-- so nah muss man an der Arenamitte sein
local SHOW_DISTANCE = 45

local function _label(parent: Instance, size: UDim2, position: UDim2, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = UiTheme.COLORS.OUTLINE
	label.Parent = parent
	return label
end

function BossBarController.init(): ()
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "BossBarGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 30
	gui.Parent = player:WaitForChild("PlayerGui")

	local phone = UiTheme.isSmallScreen()
	local holder = Instance.new("Frame")
	holder.Name = "BossBar"
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.new(0.5, 0, 0, if phone then 2 else 6)
	holder.Size = UDim2.fromOffset(if phone then 250 else 420, if phone then 46 else 60)
	holder.BackgroundTransparency = 1
	holder.Visible = false
	holder.Parent = gui

	local title =
		_label(holder, UDim2.fromScale(1, 0.55), UDim2.fromScale(0, 0), UiTheme.COLORS.TEXT_MAIN)
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 0.4)
	back.Position = UDim2.fromScale(0, 0.6)
	back.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	back.Parent = holder
	Instance.new("UICorner", back).CornerRadius = UDim.new(0.5, 0)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.Parent = back
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = UiTheme.COLORS.ACCENT_DANGER
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	fill.Parent = back
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0.5, 0)
	-- Marken bei zwei und einem Drittel: da wechselt die Phase
	for _, mark in { 0.33, 0.66 } do
		local line = Instance.new("Frame")
		line.Size = UDim2.new(0, 3, 1, 0)
		line.Position = UDim2.fromScale(mark, 0)
		line.BackgroundColor3 = UiTheme.COLORS.OUTLINE
		line.BorderSizePixel = 0
		line.ZIndex = 3
		line.Parent = back
	end

	local callout = _label(
		gui,
		UDim2.fromOffset(360, if phone then 40 else 56),
		UDim2.fromScale(0.5, 0.3),
		UiTheme.COLORS.ACCENT_GOLD
	)
	callout.AnchorPoint = Vector2.new(0.5, 0.5)
	callout.Visible = false

	local lastHitSeen = 0
	local lastPhaseSeen = 0
	local lastTeleSeen = 0
	local lastDefeatSeen = (Workspace:GetAttribute("BossDefeatedAt") :: number?) or 0
	local hitFlash = Instance.new("Highlight")
	hitFlash.Name = "BossHitFlash"
	hitFlash.FillColor = Color3.new(1, 1, 1)
	hitFlash.FillTransparency = 1
	hitFlash.OutlineTransparency = 1
	hitFlash.DepthMode = Enum.HighlightDepthMode.Occluded
	hitFlash.Parent = Workspace

	local function playBossSfx(key: AsphaltAudioAssets.AudioKey, pitch: number, vol: number): ()
		if player:GetAttribute("MuteAudio") == true then
			return
		end
		local s = Instance.new("Sound")
		s.SoundId =
			AsphaltAudioAssets.resolveSoundId(key, "rbxasset://sounds/electronicpingshort.wav")
		s.PlaybackSpeed = pitch
		s.Volume = vol
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 3.0)
	end

	local function spawnVictoryBurst(pos: Vector3, color: Color3): ()
		if player:GetAttribute("LowVfxMode") == true then
			return
		end
		local rng = Random.new()
		for i = 1, 14 do
			local p = Instance.new("Part")
			p.Name = "BossVictorySpark"
			p.Shape = Enum.PartType.Ball
			p.Size = Vector3.new(1.2, 1.2, 1.2)
			p.Color = if i % 2 == 0 then Color3.fromRGB(255, 220, 70) else color
			p.Material = Enum.Material.Neon
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CFrame = CFrame.new(pos + Vector3.new(0, 6, 0))
			p.Parent = Workspace
			local ang = i / 14 * math.pi * 2
			local target = pos
				+ Vector3.new(
					math.cos(ang) * rng:NextNumber(10, 22),
					rng:NextNumber(8, 20),
					math.sin(ang) * rng:NextNumber(10, 22)
				)
			TweenService
				:Create(p, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = target,
					Size = Vector3.new(0.2, 0.2, 0.2),
					Transparency = 1,
				})
				:Play()
			Debris:AddItem(p, 0.95)
		end
	end

	task.spawn(function()
		while gui.Parent do
			task.wait(0.1)
			local defeatAt = (Workspace:GetAttribute("BossDefeatedAt") :: number?) or 0
			if defeatAt > lastDefeatSeen then
				lastDefeatSeen = defeatAt
				playBossSfx("VictorySting", 1.0, 0.55)
				local dPos = Workspace:GetAttribute("BossDefeatedPos")
				local dCol = Workspace:GetAttribute("BossDefeatedColor")
				if typeof(dPos) == "Vector3" then
					spawnVictoryBurst(
						dPos,
						if typeof(dCol) == "Color3" then dCol else Color3.fromRGB(255, 208, 60)
					)
				end
			end
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local folder = Workspace:FindFirstChild("ZoneBosses")
			local found: Model? = nil
			if root and root:IsA("BasePart") and folder then
				for _, model in folder:GetChildren() do
					local arena = model:GetAttribute("Arena")
					if
						model:IsA("Model")
						and typeof(arena) == "Vector3"
						and (root.Position - arena).Magnitude < SHOW_DISTANCE
					then
						found = model
					end
				end
			end
			holder.Visible = found ~= nil
			if not found then
				callout.Visible = false
				continue
			end
			local hp = (found:GetAttribute("Hp") :: number?) or 0
			local maxHp = math.max(1, (found:GetAttribute("MaxHp") :: number?) or 1)
			fill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
			local name = tostring(found:GetAttribute("BossName"))
			local phaseName = tostring(found:GetAttribute("PhaseName"))
			title.Text = string.format("%s - %s", name, phaseName)
			local hitAt = (found:GetAttribute("LastHitAt") :: number?) or 0
			if hitAt > lastHitSeen and player:GetAttribute("LowVfxMode") ~= true then
				lastHitSeen = hitAt
				hitFlash.Adornee = found
				hitFlash.FillTransparency = 0.3
				TweenService:Create(hitFlash, TweenInfo.new(0.12), { FillTransparency = 1 }):Play()
			end
			local phaseAt = (found:GetAttribute("PhaseChangedAt") :: number?) or 0
			if phaseAt > lastPhaseSeen then
				lastPhaseSeen = phaseAt
				playBossSfx("BossTelegraph", 0.9, 0.5)
				if player:GetAttribute("DisableCameraShake") ~= true then
					local cam = Workspace.CurrentCamera
					if cam then
						TweenService:Create(cam, TweenInfo.new(0.12), { FieldOfView = 76 }):Play()
						task.delay(0.13, function()
							if cam then
								TweenService:Create(cam, TweenInfo.new(0.28), { FieldOfView = 70 })
									:Play()
							end
						end)
					end
				end
			end
			local teleAt = (found:GetAttribute("TelegraphAt") :: number?) or 0
			if teleAt > lastTeleSeen then
				lastTeleSeen = teleAt
				playBossSfx("BossTelegraph", 0.95 + math.random() * 0.1, 0.32)
			end
			local at = (found:GetAttribute("CalloutAt") :: number?) or 0
			local length = (found:GetAttribute("CalloutFor") :: number?) or 0
			local showing = Workspace:GetServerTimeNow() - at < length
			callout.Visible = showing
			if showing then
				callout.Text = tostring(found:GetAttribute("Callout"))
			end
		end
	end)
end

return BossBarController
