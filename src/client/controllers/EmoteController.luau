--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnimationController = require(script.Parent:WaitForChild("AnimationController"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local EmoteController = {}

type ActiveEmoteState = {
	emoteId: string,
	startedAt: number,
	prop: Part?,
}

local _localPlayer = Players.LocalPlayer
local _activeEmotes: { [Player]: ActiveEmoteState } = {}
local _baseC0: { [Motor6D]: CFrame } = {}
local _wheelGui: ScreenGui? = nil
local _wheelFrame: Frame? = nil
local _cleanClipMode = false
local _savedGuiStates: { [ScreenGui]: boolean } = {}
local _smoothedCamCF: CFrame? = nil

local function _getJoint(character: Model, names: { string }): Motor6D?
	for _, n in ipairs(names) do
		local found = character:FindFirstChild(n, true)
		if found and found:IsA("Motor6D") then
			if not _baseC0[found] then
				_baseC0[found] = found.C0
			end
			return found
		end
	end
	return nil
end

local function _resetPose(player: Player): ()
	local state = _activeEmotes[player]
	if state and state.prop and state.prop.Parent then
		state.prop:Destroy()
	end
	_activeEmotes[player] = nil

	if player == _localPlayer then
		AnimationController.setEmoteOverride(false)
	end

	local char = player.Character
	if char then
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("Motor6D") and _baseC0[desc] then
				desc.C0 = _baseC0[desc]
			end
		end
	end
end

local function _spawnFlexProp(player: Player, coreName: string, coreColor: Color3): Part?
	local char = player.Character
	local head = if char then char:FindFirstChild("Head") else nil
	if not char or not head or not head:IsA("BasePart") then
		return nil
	end

	local orb = Instance.new("Part")
	orb.Name = "FlexCoreProp"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(2.2, 2.2, 2.2)
	orb.Material = Enum.Material.Neon
	orb.Color = coreColor
	orb.CanCollide = false
	orb.Anchored = true
	orb.CFrame = head.CFrame * CFrame.new(0, 3.0, 0)
	orb.Parent = char

	local light = Instance.new("PointLight")
	light.Color = coreColor
	light.Range = 14
	light.Brightness = 2
	light.Parent = orb

	local bbg = Instance.new("BillboardGui")
	bbg.Size = UDim2.fromOffset(180, 34)
	bbg.StudsOffset = Vector3.new(0, 2.0, 0)
	bbg.AlwaysOnTop = true
	bbg.LightInfluence = 0
	bbg.Parent = orb

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextColor3 = coreColor
	lbl.TextStrokeTransparency = 0.2
	lbl.Text = coreName
	lbl.Parent = bbg

	return orb
end

local function _toggleCleanClip(): ()
	_cleanClipMode = not _cleanClipMode
	local playerGui = _localPlayer:FindFirstChildOfClass("PlayerGui")

	if _cleanClipMode then
		if _wheelFrame then
			_wheelFrame.Visible = false
		end
		table.clear(_savedGuiStates)
		if playerGui then
			for _, child in ipairs(playerGui:GetChildren()) do
				if child:IsA("ScreenGui") then
					_savedGuiStates[child] = child.Enabled
					child.Enabled = false
				end
			end
		end
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
		end)
		local cam = Workspace.CurrentCamera
		_smoothedCamCF = if cam then cam.CFrame else nil
		RunService:BindToRenderStep(
			"ScrapTitanCleanClipCam",
			Enum.RenderPriority.Camera.Value + 1,
			function(dt: number)
				local c = Workspace.CurrentCamera
				if not c then
					return
				end
				if not _smoothedCamCF then
					_smoothedCamCF = c.CFrame
				else
					local alpha = 1 - math.exp(-dt * 8)
					_smoothedCamCF = (_smoothedCamCF :: CFrame):Lerp(c.CFrame, alpha)
					c.CFrame = _smoothedCamCF :: CFrame
				end
			end
		)
	else
		RunService:UnbindFromRenderStep("ScrapTitanCleanClipCam")
		_smoothedCamCF = nil
		if playerGui then
			for gui, wasEnabled in pairs(_savedGuiStates) do
				if gui.Parent then
					gui.Enabled = wasEnabled
				end
			end
		end
		table.clear(_savedGuiStates)
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		end)
	end
end

local function _buildEmoteWheel(): ()
	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("ScrapTitanEmoteGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanEmoteGui"
	gui.ResetOnSpawn = false
	gui.Parent = playerGui
	_wheelGui = gui

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(310, 220)
	panel.Position = UDim2.new(0.5, -155, 0.5, -110)
	panel.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	panel.BackgroundTransparency = 0.08
	panel.Visible = false
	panel.Parent = gui
	UiTheme.stylePanel(panel, UiTheme.COLORS.CYAN, 14)
	_wheelFrame = panel

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 28)
	title.Position = UDim2.fromOffset(0, 6)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 14
	title.TextColor3 = UiTheme.COLORS.CYAN
	title.Text = "FLEX-EMOTES [G] | CLEAN-CLIP [P]"
	title.Parent = panel

	local emotes = {
		{
			id = "CoreFlex",
			label = "Kern-Flex",
			pos = UDim2.fromOffset(14, 42),
			col = UiTheme.COLORS.CYAN,
		},
		{
			id = "CutterSalute",
			label = "Cutter-Salute",
			pos = UDim2.fromOffset(160, 42),
			col = UiTheme.COLORS.OCHRE,
		},
		{
			id = "AlarmTaunt",
			label = "Alarm-Spott",
			pos = UDim2.fromOffset(14, 102),
			col = UiTheme.COLORS.RED,
		},
		{
			id = "VictoryCheer",
			label = "Sieges-Jubel",
			pos = UDim2.fromOffset(160, 102),
			col = UiTheme.COLORS.GREEN,
		},
	}

	for _, e in ipairs(emotes) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(136, 48)
		btn.Position = e.pos
		btn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.TextColor3 = e.col
		btn.Text = e.label
		btn.Parent = panel
		UiTheme.stylePanel(btn, e.col, 8)
		UiTheme.addButtonJuice(btn)
		btn.Activated:Connect(function()
			panel.Visible = false
			Remotes.get("PlayEmote"):FireServer(e.id)
		end)
	end

	local stopBtn = Instance.new("TextButton")
	stopBtn.Size = UDim2.fromOffset(282, 34)
	stopBtn.Position = UDim2.fromOffset(14, 168)
	stopBtn.BackgroundColor3 = Color3.fromRGB(60, 64, 74)
	stopBtn.Font = Enum.Font.GothamBold
	stopBtn.TextSize = 12
	stopBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	stopBtn.Text = "Emote beenden / Schließen"
	stopBtn.Parent = panel
	UiTheme.stylePanel(stopBtn, UiTheme.COLORS.TEXT_DIM, 8)
	UiTheme.addButtonJuice(stopBtn)
	stopBtn.Activated:Connect(function()
		panel.Visible = false
		Remotes.get("PlayEmote"):FireServer("Stop")
	end)
end

function EmoteController.init(): ()
	_buildEmoteWheel()

	Remotes.get("PlayEmote").OnClientEvent:Connect(function(payload: Remotes.EmotePlayPayload)
		if payload.emoteId == "Stop" then
			_resetPose(payload.player)
			return
		end

		_resetPose(payload.player)
		local prop: Part? = nil
		if payload.emoteId == "CoreFlex" then
			prop = _spawnFlexProp(
				payload.player,
				payload.bestCoreName or "[TITAN] Flex-Kern",
				payload.bestCoreColor or Color3.fromRGB(0, 240, 255)
			)
		end

		_activeEmotes[payload.player] = {
			emoteId = payload.emoteId,
			startedAt = os.clock(),
			prop = prop,
		}
		if payload.player == _localPlayer then
			AnimationController.setEmoteOverride(true)
		end
	end)

	_localPlayer.CharacterRemoving:Connect(function()
		_resetPose(_localPlayer)
		table.clear(_baseC0)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_resetPose(player)
		for joint in pairs(_baseC0) do
			if not joint.Parent then
				_baseC0[joint] = nil
			end
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.G then
			if _wheelFrame and not _cleanClipMode then
				_wheelFrame.Visible = not _wheelFrame.Visible
			end
		elseif input.KeyCode == Enum.KeyCode.P then
			_toggleCleanClip()
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local localChar = _localPlayer.Character
		if localChar and _activeEmotes[_localPlayer] then
			local hum = localChar:FindFirstChildOfClass("Humanoid")
			if hum and hum.MoveDirection.Magnitude > 0.25 then
				_resetPose(_localPlayer)
				Remotes.get("PlayEmote"):FireServer("Stop")
			end
		end

		local alpha = math.clamp(dt * 12, 0, 1)
		local now = os.clock()
		for player, state in pairs(_activeEmotes) do
			local char = player.Character
			if not char or not char.Parent then
				_resetPose(player)
				continue
			end

			local t = now - state.startedAt
			local rShoulder = _getJoint(char, { "RightShoulder", "Right Shoulder" })
			local lShoulder = _getJoint(char, { "LeftShoulder", "Left Shoulder" })
			local waist = _getJoint(char, { "Waist", "RootJoint" })
			local neck = _getJoint(char, { "Neck" })

			if state.emoteId == "CoreFlex" then
				if rShoulder then
					rShoulder.C0 = rShoulder.C0:Lerp(
						_baseC0[rShoulder] * CFrame.Angles(math.rad(155), 0, math.rad(-14)),
						alpha
					)
				end
				if lShoulder then
					lShoulder.C0 = lShoulder.C0:Lerp(
						_baseC0[lShoulder] * CFrame.Angles(math.rad(155), 0, math.rad(14)),
						alpha
					)
				end
				if state.prop and state.prop.Parent then
					local head = char:FindFirstChild("Head")
					if head and head:IsA("BasePart") then
						state.prop.CFrame = head.CFrame
							* CFrame.new(0, 3.0 + math.sin(t * 3) * 0.25, 0)
							* CFrame.Angles(0, t * 2.2, 0)
					end
				end
			elseif state.emoteId == "CutterSalute" then
				if rShoulder then
					rShoulder.C0 = rShoulder.C0:Lerp(
						_baseC0[rShoulder]
							* CFrame.Angles(math.rad(115), math.rad(18), math.rad(-16)),
						alpha
					)
				end
				if waist then
					waist.C0 = waist.C0:Lerp(
						_baseC0[waist] * CFrame.Angles(math.rad(-8), math.rad(12), 0),
						alpha
					)
				end
			elseif state.emoteId == "AlarmTaunt" then
				local wave = math.sin(t * 9) * 0.35
				if rShoulder then
					rShoulder.C0 = rShoulder.C0:Lerp(
						_baseC0[rShoulder] * CFrame.Angles(math.rad(85) + wave, 0, math.rad(-25)),
						alpha
					)
				end
				if lShoulder then
					lShoulder.C0 = lShoulder.C0:Lerp(
						_baseC0[lShoulder] * CFrame.Angles(math.rad(85) - wave, 0, math.rad(25)),
						alpha
					)
				end
				if waist then
					waist.C0 = waist.C0:Lerp(
						_baseC0[waist] * CFrame.Angles(0, math.sin(t * 4) * 0.2, 0),
						alpha
					)
				end
			elseif state.emoteId == "VictoryCheer" then
				local pump = math.sin(t * 10) * 0.28
				if rShoulder then
					rShoulder.C0 = rShoulder.C0:Lerp(
						_baseC0[rShoulder] * CFrame.Angles(math.rad(145) + pump, 0, math.rad(-18)),
						alpha
					)
				end
				if lShoulder then
					lShoulder.C0 = lShoulder.C0:Lerp(
						_baseC0[lShoulder] * CFrame.Angles(math.rad(145) - pump, 0, math.rad(18)),
						alpha
					)
				end
				if neck then
					neck.C0 = neck.C0:Lerp(_baseC0[neck] * CFrame.Angles(math.rad(12), 0, 0), alpha)
				end
			end
		end
	end)
end

return EmoteController
