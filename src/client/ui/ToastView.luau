--!strict

-- Bild-Huelle fuer die Toast-Meldung: haengt Rahmenbilder hinter den Text des vorhandenen Labels.
-- Fehlt ein Bild (oder ist UI_BILDER aus), bleibt das Label gezeichnet wie bisher.

local UiKit = require(script.Parent:WaitForChild("UiKit"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local ToastView = {}

local KINDS = { "Info", "Erfolg", "Fehler", "Warnung" }

local MIRROR = {
	"Text",
	"TextSize",
	"TextColor3",
	"TextStrokeTransparency",
	"TextStrokeColor3",
	"Font",
	"TextScaled",
}

local SKIN_Z = 46
local TEXT_Z = 47

function ToastView.skin(label: TextLabel): ()
	if label:FindFirstChild("ToastSkins") then
		return
	end
	local any = false
	for _, kind in KINDS do
		local probe = Instance.new("Frame")
		if UiKit.skinFrame(probe, "Rahmen_Toast" .. kind) then
			local image = probe:FindFirstChild("Skin")
			if image and image:IsA("ImageLabel") then
				image.Name = "Skin_" .. kind
				image.Position = UDim2.fromScale(0, 0)
				image.Size = UDim2.fromScale(1, 1)
				image.ZIndex = SKIN_Z
				image.Visible = kind == "Info"
				image.Parent = label
				any = true
			end
		end
		probe:Destroy()
	end
	if not any then
		return
	end
	local marker = Instance.new("BoolValue")
	marker.Name = "ToastSkins"
	marker.Parent = label

	local text = Instance.new("TextLabel")
	text.Name = "Label"
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.ZIndex = TEXT_Z
	text.TextWrapped = true
	text.Parent = label
	local function sync(property: string): ()
		(text :: any)[property] = (label :: any)[property]
	end
	for _, property in MIRROR do
		sync(property)
		label:GetPropertyChangedSignal(property):Connect(function()
			sync(property)
		end)
	end
	label.TextTransparency = 1
	local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
	if limit then
		limit:Clone().Parent = text
	end
	-- das Bild ist die Flaeche: gezeichneter Hintergrund und Rand weichen
	label.BackgroundTransparency = 1
	label:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
		if label.BackgroundTransparency ~= 1 then
			label.BackgroundTransparency = 1
		end
	end)
	local stroke = label:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Enabled = false
	end
end

-- Rahmenart nach Randfarbe: gruen = Erfolg, rot = Fehler, Amber = Warnung, sonst Info
function ToastView.setKind(label: TextLabel, strokeColor: Color3?): ()
	if not label:FindFirstChild("ToastSkins") then
		return
	end
	local C = UiTheme.COLORS
	local kind = "Info"
	if strokeColor == C.ACCENT_SUCCESS then
		kind = "Erfolg"
	elseif strokeColor == C.ACCENT_DANGER then
		kind = "Fehler"
	elseif strokeColor == C.ACCENT_AMBER then
		kind = "Warnung"
	end
	if not label:FindFirstChild("Skin_" .. kind) then
		kind = "Info"
	end
	for _, name in KINDS do
		local image = label:FindFirstChild("Skin_" .. name)
		if image and image:IsA("ImageLabel") then
			image.Visible = name == kind
		end
	end
end

return ToastView
