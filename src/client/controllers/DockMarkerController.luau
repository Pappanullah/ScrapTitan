--!strict
-- O76: wippendes Schild "DEIN DOCK" nur ueber dem eigenen Dock.
-- Der Server setzt am Dock-Model das Attribut "OwnerUserId" (0 = frei).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local DockMarkerController = {}

local _initialized = false
local _marker: BillboardGui? = nil
local _markedDock: Instance? = nil

local function _createMarker(playerGui: Instance): BillboardGui
	local marker = Instance.new("BillboardGui")
	marker.Name = "OwnDockMarker"
	marker.Size = UDim2.fromOffset(150, 34)
	-- hoeher als der Stern der hoechsten Dock-Stufe
	marker.StudsOffsetWorldSpace = Vector3.new(0, 17, 0)
	marker.AlwaysOnTop = true
	marker.LightInfluence = 0
	marker.MaxDistance = 500
	marker.ResetOnSpawn = false
	marker.Enabled = false

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
	label.Text = "DEIN DOCK"
	label.TextColor3 = Color3.fromRGB(255, 208, 60)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = marker

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = label

	marker.Parent = playerGui

	local bob = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(marker, bob, { StudsOffsetWorldSpace = Vector3.new(0, 19, 0) }):Play()

	return marker
end

local function _refresh(dock: Instance): ()
	local marker = _marker
	if not marker then
		return
	end
	if dock:GetAttribute("OwnerUserId") == Players.LocalPlayer.UserId then
		local platform = dock:FindFirstChild("Platform")
		if platform and platform:IsA("BasePart") then
			_markedDock = dock
			marker.Adornee = platform
			marker.Enabled = true
			return
		end
	end
	if _markedDock == dock then
		_markedDock = nil
		marker.Adornee = nil
		marker.Enabled = false
	end
end

local function _watch(dock: Instance): ()
	if not dock:IsA("Model") or not string.match(dock.Name, "^Dock_%d+$") then
		return
	end
	dock:GetAttributeChangedSignal("OwnerUserId"):Connect(function()
		_refresh(dock)
	end)
	-- Die Plattform kann durch Streaming erst spaeter ankommen
	dock.ChildAdded:Connect(function(child: Instance)
		if child.Name == "Platform" then
			_refresh(dock)
		end
	end)
	_refresh(dock)
end

function DockMarkerController.init(): ()
	if _initialized or not FeatureFlags.NEW_ISLAND then
		return
	end
	_initialized = true
	task.spawn(function()
		_marker = _createMarker(Players.LocalPlayer:WaitForChild("PlayerGui"))
		local function bindArena(arena: Instance): ()
			arena.ChildAdded:Connect(_watch)
			for _, child in arena:GetChildren() do
				_watch(child)
			end
		end
		local arena = Workspace:FindFirstChild("ScrapTitanArena")
		if arena then
			bindArena(arena)
		else
			local conn: RBXScriptConnection? = nil
			conn = Workspace.ChildAdded:Connect(function(child: Instance)
				if child.Name == "ScrapTitanArena" then
					if conn then
						conn:Disconnect()
						conn = nil
					end
					bindArena(child)
				end
			end)
		end
	end)
end

return DockMarkerController
