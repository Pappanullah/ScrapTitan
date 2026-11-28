--!strict

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local FeedbackController = require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))

export type ModalHandle = {
	backdrop: Frame,
	root: Frame,
	body: Frame,
	setVisible: (visible: boolean) -> (),
	isVisible: () -> boolean,
}

local UiTheme = {}

UiTheme.COLORS = table.freeze({
	BG_DARK = Color3.fromRGB(16, 19, 25),
	BG_PANEL = Color3.fromRGB(24, 29, 38),
	BG_CARD = Color3.fromRGB(34, 40, 52),
	OCHRE = Color3.fromRGB(235, 170, 58),
	CYAN = Color3.fromRGB(0, 228, 255),
	RED = Color3.fromRGB(245, 68, 78),
	GREEN = Color3.fromRGB(85, 235, 130),
	PURPLE = Color3.fromRGB(195, 75, 255),
	TEXT_MAIN = Color3.fromRGB(242, 245, 250),
	TEXT_DIM = Color3.fromRGB(168, 178, 195),
})

local _lowGraphics = false

function UiTheme.setSfxVolume(mult: number): ()
	FeedbackController.setVolumeMultiplier(mult)
end

function UiTheme.getSfxVolume(): number
	return FeedbackController.getVolumeMultiplier()
end

function UiTheme.setLowGraphics(enabled: boolean): ()
	_lowGraphics = enabled
	Lighting.GlobalShadows = not enabled
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			desc.Enabled = not enabled
		end
	end
end

function UiTheme.isLowGraphics(): boolean
	return _lowGraphics
end

function UiTheme.stylePanel(frame: GuiObject, accentColor: Color3?, radius: number?): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor or Color3.fromRGB(62, 72, 90)
	stroke.Thickness = 1.6
	stroke.Transparency = 0.2
	stroke.Parent = frame

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(210, 215, 225)),
	})
	grad.Parent = frame
end

function UiTheme.addButtonJuice(button: TextButton): ()
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 1
	uiScale.Parent = button

	button.MouseEnter:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)
	button.MouseButton1Down:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.95 }):Play()
	end)
	button.MouseButton1Up:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.08, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
	end)
	button.Activated:Connect(function()
		FeedbackController.playSfx("UI_CLICK")
	end)
end

function UiTheme.createModalShell(parent: Instance, title: string, accent: Color3, size: UDim2?): ModalHandle
	local backdrop = Instance.new("Frame")
	backdrop.Name = title .. "_Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(6, 8, 12)
	backdrop.BackgroundTransparency = 0.4
	backdrop.Visible = false
	backdrop.ZIndex = 30
	backdrop.Parent = parent

	local root = Instance.new("Frame")
	root.Size = size or UDim2.fromOffset(720, 470)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	root.ZIndex = 31
	root.Parent = backdrop
	UiTheme.stylePanel(root, accent, 14)

	local modalScale = Instance.new("UIScale")
	modalScale.Scale = 0.92
	modalScale.Parent = root

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 46)
	header.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	header.ZIndex = 32
	header.Parent = root
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -64, 1, 0)
	titleLbl.Position = UDim2.fromOffset(16, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Text = title
	titleLbl.TextColor3 = accent
	titleLbl.TextSize = 20
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.ZIndex = 33
	titleLbl.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(32, 32)
	closeBtn.Position = UDim2.new(1, -40, 0.5, -16)
	closeBtn.BackgroundColor3 = UiTheme.COLORS.RED
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextSize = 16
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.ZIndex = 33
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
	UiTheme.addButtonJuice(closeBtn)

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -24, 1, -60)
	body.Position = UDim2.fromOffset(12, 52)
	body.BackgroundTransparency = 1
	body.ZIndex = 32
	body.Parent = root

	local function setVisible(visible: boolean): ()
		backdrop.Visible = visible
		if visible then
			modalScale.Scale = 0.9
			TweenService:Create(modalScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
	end

	closeBtn.Activated:Connect(function()
		setVisible(false)
	end)

	return {
		backdrop = backdrop,
		root = root,
		body = body,
		setVisible = setVisible,
		isVisible = function(): boolean
			return backdrop.Visible
		end,
	}
end

function UiTheme.create3DPreview(parent: Instance, color: Color3, shapeKind: string): ViewportFrame
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromOffset(64, 64)
	vp.BackgroundColor3 = Color3.fromRGB(14, 17, 22)
	vp.Ambient = Color3.fromRGB(180, 190, 210)
	vp.LightColor = Color3.fromRGB(255, 245, 230)
	vp.LightDirection = Vector3.new(-1, -1, -1)
	vp.Parent = parent
	Instance.new("UICorner", vp).CornerRadius = UDim.new(0, 8)

	local world = Instance.new("WorldModel")
	world.Parent = vp

	local part = Instance.new("Part")
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Anchored = true
	if shapeKind == "Tool" then
		part.Size = Vector3.new(0.8, 0.9, 2.4)
		part.Material = Enum.Material.Metal
	elseif shapeKind == "Turret" then
		part.Size = Vector3.new(1.5, 1.5, 1.8)
		part.Material = Enum.Material.Metal
	elseif shapeKind == "Core" then
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1.8, 1.8, 1.8)
	else
		part.Size = Vector3.new(1.7, 1.3, 1.7)
	end
	part.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0.3, 0.6, 0)
	part.Parent = world

	local cam = Instance.new("Camera")
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 1.3, 3.6), Vector3.new(0, 0, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam

	local angle = 0
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt: number)
		if not vp.Parent then
			conn:Disconnect()
			return
		end
		if vp.Visible then
			angle += dt * 1.3
			part.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0.25, angle, 0)
		end
	end)

	return vp
end

return UiTheme
