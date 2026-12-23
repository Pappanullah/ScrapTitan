--!strict
-- Lebensleiste fuer Bosse der Zonen: liest nur die Attribute der Modelle in Workspace.ZoneBosses.
-- Eigenes ScreenGui, damit MainHud unberuehrt bleibt.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local UiKit = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiKit"))

-- Boss-Modellname -> Kopfbild (Icon_18_BossKopf...)
local HEAD_ICON: { [string]: string } = {
	Boss_RustKraken = "BossKopfKrake",
	Boss_ClockworkSphinx = "BossKopfSphinx",
	Boss_BogMother = "BossKopfMoorMutter",
	Boss_FrostForeman = "BossKopfFrostVorarbeiter",
	Boss_MagmaSmith = "BossKopfMagmaSchmied",
	Boss_StormAdmiral = "BossKopfSturmAdmiral",
	Boss_LeviathanBell = "BossKopfGlocke",
	Boss_GridWarden = "BossKopfNetzWaechter",
	Boss_CoreSovereign = "BossKopfKernHerrscher",
	Boss_SkyWhale = "BossKopfHimmelswal",
	Boss_GoldColossus = "BossKopfGoldKoloss",
	Boss_SlagHeart = "BossKopfSchlackenHerz",
}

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
	-- Rahmenbild um den Balken; ohne Bild bleibt die gezeichnete Leiste
	if UiKit.skinBar(back, "Balken_Leer_02") then
		fill.ZIndex = 35
		stroke:Destroy()
	end
	-- Kopfbild links neben der Leiste; je Boss gesetzt
	local headSize = if phone then 44 else 58
	local headHolder = Instance.new("Frame")
	headHolder.Name = "Head"
	headHolder.AnchorPoint = Vector2.new(1, 0.5)
	headHolder.Position = UDim2.new(0, -6, 0.5, 0)
	headHolder.Size = UDim2.fromOffset(headSize, headSize)
	headHolder.BackgroundTransparency = 1
	headHolder.Parent = holder
	local headShown = ""
	local hiddenFor: string? = nil
	local hiddenSign: BillboardGui? = nil

	-- Marken bei zwei und einem Drittel: da wechselt die Phase
	for _, mark in { 0.33, 0.66 } do
		local line = Instance.new("Frame")
		line.Size = UDim2.new(0, 3, 1, 0)
		line.Position = UDim2.fromScale(mark, 0)
		line.BackgroundColor3 = UiTheme.COLORS.OUTLINE
		line.BorderSizePixel = 0
		line.ZIndex = 36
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

	task.spawn(function()
		while gui.Parent do
			task.wait(0.1)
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
			-- Das Arena-Schild in der Welt liegt sonst ueber dem Titel der Leiste (M-0489)
			local wantSign = if found then found.Name else nil
			if wantSign ~= hiddenFor then
				if hiddenSign and hiddenSign.Parent then
					hiddenSign:SetAttribute("HudHidden", nil)
					hiddenSign.Enabled = true
				end
				hiddenSign = nil
				hiddenFor = wantSign
				if wantSign then
					local arena = Workspace:FindFirstChild("Arena_" .. wantSign, true)
					local part = arena and arena:FindFirstChild("BossSign")
					local gui3d = part and part:FindFirstChildOfClass("BillboardGui")
					if gui3d then
						gui3d:SetAttribute("HudHidden", true)
						gui3d.Enabled = false
						hiddenSign = gui3d
					end
				end
			end
			if not found then
				callout.Visible = false
				continue
			end
			local hp = (found:GetAttribute("Hp") :: number?) or 0
			local maxHp = math.max(1, (found:GetAttribute("MaxHp") :: number?) or 1)
			fill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
			if headShown ~= found.Name then
				headShown = found.Name
				headHolder:ClearAllChildren()
				local iconName = HEAD_ICON[found.Name]
				if iconName and UiKit.image("Icon_" .. iconName) then
					UiKit.icon(headHolder, iconName, "Skull", headSize)
				end
			end
			local name = tostring(found:GetAttribute("BossName"))
			local phaseName = tostring(found:GetAttribute("PhaseName"))
			title.Text = string.format("%s - %s", name, phaseName)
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
