--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local MinimapHud = {}

local RADAR_SIZE = 132
local WORLD_HALF_EXTENT = 260
local MAX_RADAR_RADIUS_SCALE = 0.44
local UPDATE_INTERVAL_SEC = 0.1

local function _worldToRadar(pos: Vector3): UDim2
	local nx = pos.X / WORLD_HALF_EXTENT
	local nz = pos.Z / WORLD_HALF_EXTENT
	local dist = math.sqrt(nx * nx + nz * nz)
	if dist > 1 then
		nx /= dist
		nz /= dist
	end
	local u = 0.5 + nx * MAX_RADAR_RADIUS_SCALE
	local v = 0.5 + nz * MAX_RADAR_RADIUS_SCALE
	return UDim2.fromScale(u, v)
end

local function _createDot(
	parent: Instance,
	name: string,
	sizePx: number,
	color: Color3,
	zIndex: number
): Frame
	local dot = Instance.new("Frame")
	dot.Name = name
	dot.Size = UDim2.fromOffset(sizePx, sizePx)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.BackgroundColor3 = color
	dot.BorderSizePixel = 0
	dot.ZIndex = zIndex
	dot.Visible = false
	dot.Parent = parent
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	return dot
end

local function _findTitanPos(): Vector3?
	local direct = Workspace:FindFirstChild("ActiveTitan")
	if direct and direct:IsA("Model") then
		return direct:GetPivot().Position
	elseif direct and direct:IsA("BasePart") then
		return direct.Position
	end

	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if arena then
		local arenaTitan = arena:FindFirstChild("ActiveTitan")
		if arenaTitan and arenaTitan:IsA("Model") then
			return arenaTitan:GetPivot().Position
		end
		for _, child in ipairs(arena:GetChildren()) do
			if child:IsA("Model") and string.find(child.Name, "Titan", 1, true) then
				return child:GetPivot().Position
			end
		end
	end
	return nil
end

local function _findDockPos(dockIndex: number): Vector3?
	if dockIndex <= 0 then
		return nil
	end
	local dockName = "Dock_" .. tostring(dockIndex)
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	local dockObj = if arena
		then arena:FindFirstChild(dockName)
		else Workspace:FindFirstChild(dockName)
	if dockObj then
		if dockObj:IsA("Model") then
			return dockObj:GetPivot().Position
		elseif dockObj:IsA("BasePart") then
			return dockObj.Position
		end
	end
	local ang = ((dockIndex - 1) / TitanConfig.DOCK_COUNT) * math.pi * 2
	return Vector3.new(
		math.cos(ang) * TitanConfig.DOCK_RADIUS,
		TitanConfig.DOCK_HEIGHT,
		math.sin(ang) * TitanConfig.DOCK_RADIUS
	)
end

local function _createZoneMarker(
	parent: Instance,
	name: string,
	labelText: string,
	worldPos: Vector3,
	color: Color3
): TextLabel
	local marker = Instance.new("TextLabel")
	marker.Name = "ZoneMarker_" .. name
	marker.Size = UDim2.fromOffset(24, 12)
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Position = _worldToRadar(worldPos)
	marker.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	marker.BackgroundTransparency = 0.25
	marker.Text = labelText
	marker.TextColor3 = color
	marker.Font = Enum.Font.GothamBlack
	marker.TextSize = 8
	marker.TextScaled = false
	marker.ZIndex = 12
	marker.Parent = parent
	Instance.new("UICorner", marker).CornerRadius = UDim.new(0, 3)

	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 1
	stroke.Transparency = 0.45
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = marker

	return marker
end

function MinimapHud.init(parent: Instance): ()
	local localPlayer = Players.LocalPlayer

	local radar = Instance.new("Frame")
	radar.Name = "TacticalRadar"
	radar.Size = UDim2.fromOffset(RADAR_SIZE, RADAR_SIZE)
	radar.Position = UDim2.new(1, -146, 1, -264)
	radar.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	radar.BackgroundTransparency = 0.12
	radar.ClipsDescendants = true
	radar.ZIndex = 10
	radar.Parent = parent
	Instance.new("UICorner", radar).CornerRadius = UiTheme.RADII.PILL

	local radarStroke = Instance.new("UIStroke")
	radarStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	radarStroke.Thickness = UiTheme.STROKES.HAIRLINE
	radarStroke.Transparency = 0.25
	radarStroke.Parent = radar

	-- Subtle inner range ring
	local innerRing = Instance.new("Frame")
	innerRing.Name = "InnerRangeRing"
	innerRing.Size = UDim2.fromScale(0.58, 0.58)
	innerRing.Position = UDim2.fromScale(0.5, 0.5)
	innerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	innerRing.BackgroundTransparency = 1
	innerRing.ZIndex = 11
	innerRing.Parent = radar
	Instance.new("UICorner", innerRing).CornerRadius = UiTheme.RADII.PILL
	local innerStroke = Instance.new("UIStroke")
	innerStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	innerStroke.Thickness = UiTheme.STROKES.HAIRLINE
	innerStroke.Transparency = 0.78
	innerStroke.Parent = innerRing

	-- Crosshair lines
	local hLine = Instance.new("Frame")
	hLine.Size = UDim2.new(0.86, 0, 0, 1)
	hLine.Position = UDim2.fromScale(0.5, 0.5)
	hLine.AnchorPoint = Vector2.new(0.5, 0.5)
	hLine.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	hLine.BackgroundTransparency = 0.84
	hLine.BorderSizePixel = 0
	hLine.ZIndex = 11
	hLine.Parent = radar

	local vLine = Instance.new("Frame")
	vLine.Size = UDim2.new(0, 1, 0.86, 0)
	vLine.Position = UDim2.fromScale(0.5, 0.5)
	vLine.AnchorPoint = Vector2.new(0.5, 0.5)
	vLine.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	vLine.BackgroundTransparency = 0.84
	vLine.BorderSizePixel = 0
	vLine.ZIndex = 11
	vLine.Parent = radar

	-- Pit ring
	local pitDiameterScale = (TitanConfig.PIT_RADIUS / WORLD_HALF_EXTENT)
		* (MAX_RADAR_RADIUS_SCALE * 2)
	local pitRing = Instance.new("Frame")
	pitRing.Name = "PitRing"
	pitRing.Size = UDim2.fromScale(pitDiameterScale, pitDiameterScale)
	pitRing.Position = _worldToRadar(TitanConfig.PIT_CENTER)
	pitRing.AnchorPoint = Vector2.new(0.5, 0.5)
	pitRing.BackgroundTransparency = 1
	pitRing.ZIndex = 11
	pitRing.Parent = radar
	Instance.new("UICorner", pitRing).CornerRadius = UDim.new(1, 0)
	local pitStroke = Instance.new("UIStroke")
	pitStroke.Color = UiTheme.COLORS.TEXT_DIM
	pitStroke.Thickness = 1
	pitStroke.Transparency = 0.55
	pitStroke.Parent = pitRing

	-- 5-Zone tactical radar markers
	_createZoneMarker(
		radar,
		"HUB",
		"HUB",
		Vector3.new(0, 0, TitanConfig.HUB_Z),
		UiTheme.COLORS.ACCENT_CYAN
	)
	_createZoneMarker(radar, "Z1", "Z1", Vector3.new(-200, 0, 0), UiTheme.COLORS.ACCENT_AMBER)
	_createZoneMarker(radar, "Z2", "Z2", Vector3.new(200, 0, 0), Color3.fromRGB(255, 110, 48))
	_createZoneMarker(radar, "Z3", "Z3", Vector3.new(-110, 0, 195), Color3.fromRGB(64, 224, 255))
	_createZoneMarker(radar, "Z4", "Z4", Vector3.new(110, 0, 195), UiTheme.COLORS.ACCENT_MAGENTA)

	-- Core markers
	local dockDot = _createDot(radar, "DockDot", 8, UiTheme.COLORS.CYAN, 13)
	local titanDot = _createDot(radar, "TitanDot", 10, UiTheme.COLORS.OCHRE, 14)
	local titanStroke = Instance.new("UIStroke")
	titanStroke.Color = UiTheme.COLORS.PURPLE
	titanStroke.Thickness = 1.5
	titanStroke.Transparency = 0.2
	titanStroke.Parent = titanDot

	local playerDot = _createDot(radar, "LocalPlayerDot", 7, Color3.fromRGB(255, 255, 255), 16)
	local bountyDots: { [number]: Frame } = {}

	local currentDockIndex = 0
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		currentDockIndex = payload.dockIndex or 0
	end)

	Players.PlayerRemoving:Connect(function(plr: Player)
		local existing = bountyDots[plr.UserId]
		if existing then
			existing:Destroy()
			bountyDots[plr.UserId] = nil
		end
	end)

	task.spawn(function()
		while radar.Parent do
			-- 1. LocalPlayer
			local char = localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				playerDot.Position = _worldToRadar(hrp.Position)
				playerDot.Visible = true
			else
				playerDot.Visible = false
			end

			-- 2. Own Dock
			local dockPos = _findDockPos(currentDockIndex)
			if dockPos then
				dockDot.Position = _worldToRadar(dockPos)
				dockDot.Visible = true
			else
				dockDot.Visible = false
			end

			-- 3. ActiveTitan (pulsing orange/purple)
			local titanPos = _findTitanPos()
			if titanPos then
				titanDot.Position = _worldToRadar(titanPos)
				titanDot.Visible = true
				local pulse = 0.5 + 0.5 * math.sin(os.clock() * 6)
				local sz = math.round(9 + pulse * 4)
				titanDot.Size = UDim2.fromOffset(sz, sz)
				titanDot.BackgroundColor3 =
					UiTheme.COLORS.OCHRE:Lerp(UiTheme.COLORS.PURPLE, pulse * 0.65)
				titanStroke.Transparency = 0.15 + (1 - pulse) * 0.5
			else
				titanDot.Visible = false
			end

			-- 4. Bounty players
			local activeIds: { [number]: boolean } = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= localPlayer then
					local bounty = plr:GetAttribute("BountyAmount")
					if type(bounty) == "number" and bounty > 0 then
						local pChar = plr.Character
						local pRoot = if pChar
							then pChar:FindFirstChild("HumanoidRootPart")
							else nil
						if pRoot and pRoot:IsA("BasePart") then
							activeIds[plr.UserId] = true
							local bDot = bountyDots[plr.UserId]
							if not bDot then
								bDot = _createDot(
									radar,
									"Bounty_" .. tostring(plr.UserId),
									7,
									Color3.fromRGB(255, 215, 65),
									15
								)
								bountyDots[plr.UserId] = bDot
							end
							bDot.Position = _worldToRadar(pRoot.Position)
							bDot.Visible = true
						end
					end
				end
			end

			for uid, bDot in pairs(bountyDots) do
				if not activeIds[uid] then
					bDot.Visible = false
				end
			end

			task.wait(UPDATE_INTERVAL_SEC)
		end
	end)
end

return MinimapHud
