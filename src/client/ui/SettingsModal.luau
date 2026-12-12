--!strict

local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")

local controllersFolder = script.Parent.Parent:WaitForChild("controllers")
local FeedbackController = require(controllersFolder:WaitForChild("FeedbackController"))
local LightingController = require(controllersFolder:WaitForChild("LightingController"))
local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local SettingsWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("SettingsWindow"))

local SettingsModal = {}

local SFX_LEVELS: { { label: string, mult: number } } = {
	{ label = "⚡ 100%", mult = 1.0 },
	{ label = "⚡ 50%", mult = 0.5 },
	{ label = "■ 0%", mult = 0.0 },
}

local function _setButtonVisual(
	btn: TextButton,
	text: string,
	bgColor: Color3,
	textColor: Color3,
	borderColor: Color3
): ()
	btn.Text = text
	btn.BackgroundColor3 = bgColor
	btn.TextColor3 = textColor
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = borderColor
		stroke.Thickness = UiTheme.STROKES.HAIRLINE
		stroke.Transparency = 0.2
	end
end

function SettingsModal.create(parent: Instance)
	if FeatureFlags.NEW_HUD then
		return SettingsWindow.create(parent) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"⚙ SYSTEM-EINSTELLUNGEN",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(460, 426)
	)
	local body = shell.body

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = body

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.Parent = body

	local function createSettingRow(
		order: number,
		labelText: string,
		description: string
	): TextButton
		local row = UiTheme.createRarityCard(
			body,
			"SettingRow_" .. tostring(order),
			UiTheme.COLORS.ACCENT_CYAN,
			UDim2.new(1, 0, 0, 50)
		)
		row.LayoutOrder = order
		row.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		row.BackgroundTransparency = 0.04
		row.ZIndex = 33

		local rowPad = Instance.new("UIPadding")
		rowPad.PaddingLeft = UDim.new(0, 14)
		rowPad.PaddingRight = UDim.new(0, 12)
		rowPad.Parent = row

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -138, 0, 20)
		titleLbl.Position = UDim2.fromOffset(6, 6)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextSize = 14
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		titleLbl.Text = labelText
		titleLbl.ZIndex = 34
		titleLbl.Parent = row

		local descLbl = Instance.new("TextLabel")
		descLbl.Size = UDim2.new(1, -138, 0, 16)
		descLbl.Position = UDim2.fromOffset(6, 27)
		descLbl.BackgroundTransparency = 1
		descLbl.Font = Enum.Font.Gotham
		descLbl.TextSize = 11
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.TextTruncate = Enum.TextTruncate.AtEnd
		descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		descLbl.Text = description
		descLbl.ZIndex = 34
		descLbl.Parent = row

		local btn = UiTheme.createTacticalButton(
			row,
			"ToggleBtn",
			"",
			UiTheme.COLORS.BG_VOID,
			UiTheme.COLORS.TEXT_MAIN,
			UDim2.fromOffset(118, 36),
			UiTheme.COLORS.ACCENT_CYAN
		)
		btn.Position = UDim2.new(1, -118, 0.5, -18)
		btn.TextSize = 13
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.ZIndex = 34

		return btn
	end

	-- 1. SFX-Lautstärke (100% -> 50% -> 0%)
	local sfxIndex = 1
	local sfxBtn = createSettingRow(1, "SFX-Lautstärke", "Effekt- & UI-Soundlautstärke")
	local function applySfx(): ()
		local entry = SFX_LEVELS[sfxIndex]
		FeedbackController.setVolumeMultiplier(entry.mult)
		if entry.mult > 0 then
			_setButtonVisual(
				sfxBtn,
				entry.label,
				UiTheme.COLORS.ACCENT_CYAN,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_CYAN
			)
		else
			_setButtonVisual(
				sfxBtn,
				entry.label,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.TEXT_DIM,
				UiTheme.COLORS.BG_ELEVATED
			)
		end
	end
	applySfx()
	sfxBtn.Activated:Connect(function()
		sfxIndex = (sfxIndex % #SFX_LEVELS) + 1
		applySfx()
	end)

	-- 2. Low-GFX-Modus (AUS / AN)
	local lowGfxEnabled = false
	local lowGfxBtn =
		createSettingRow(2, "Low-GFX-Modus", "Reduziert Schatten & Partikel für mehr FPS")
	local function applyLowGfx(): ()
		local setLowGfx = (LightingController :: any).setLowGfx
		if type(setLowGfx) == "function" then
			setLowGfx(lowGfxEnabled)
		else
			UiTheme.setLowGraphics(lowGfxEnabled)
		end
		if lowGfxEnabled then
			_setButtonVisual(
				lowGfxBtn,
				"✓ AN",
				UiTheme.COLORS.ACCENT_SUCCESS,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_SUCCESS
			)
		else
			_setButtonVisual(
				lowGfxBtn,
				"■ AUS",
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.TEXT_DIM,
				UiTheme.COLORS.BG_ELEVATED
			)
		end
	end
	applyLowGfx()
	lowGfxBtn.Activated:Connect(function()
		lowGfxEnabled = not lowGfxEnabled
		applyLowGfx()
	end)

	-- 3. Schadenszahlen (AN / AUS -> HideDamageNumbers)
	local localPlayer = Players.LocalPlayer
	local showDamageNumbers = localPlayer:GetAttribute("HideDamageNumbers") ~= true
	local dmgBtn = createSettingRow(3, "Schadenszahlen", "Schwebende Trefferzahlen im Kampf")
	local function applyDamageNumbers(): ()
		localPlayer:SetAttribute("HideDamageNumbers", not showDamageNumbers)
		if showDamageNumbers then
			_setButtonVisual(
				dmgBtn,
				"✓ AN",
				UiTheme.COLORS.ACCENT_SUCCESS,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_SUCCESS
			)
		else
			_setButtonVisual(
				dmgBtn,
				"■ AUS",
				UiTheme.COLORS.ACCENT_DANGER,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_DANGER
			)
		end
	end
	applyDamageNumbers()
	dmgBtn.Activated:Connect(function()
		showDamageNumbers = not showDamageNumbers
		applyDamageNumbers()
	end)

	-- 4. Kamera-Shake (AN / AUS -> DisableCameraShake)
	local cameraShakeEnabled = localPlayer:GetAttribute("DisableCameraShake") ~= true
	local shakeBtn = createSettingRow(4, "Kamera-Shake", "Erschütterungen bei Treffern & Alarmen")
	local function applyCameraShake(): ()
		localPlayer:SetAttribute("DisableCameraShake", not cameraShakeEnabled)
		if cameraShakeEnabled then
			_setButtonVisual(
				shakeBtn,
				"✓ AN",
				UiTheme.COLORS.ACCENT_SUCCESS,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_SUCCESS
			)
		else
			_setButtonVisual(
				shakeBtn,
				"■ AUS",
				UiTheme.COLORS.ACCENT_DANGER,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_DANGER
			)
		end
	end
	applyCameraShake()
	shakeBtn.Activated:Connect(function()
		cameraShakeEnabled = not cameraShakeEnabled
		applyCameraShake()
	end)

	-- 5. AAA PBR Materials Status (kompakt, nicht-interaktiv)
	local pbrCard = UiTheme.createRarityCard(
		body,
		"PbrMaterialsStatusCard",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.new(1, 0, 0, 40)
	)
	pbrCard.LayoutOrder = 5
	pbrCard.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	pbrCard.BackgroundTransparency = 0.04
	pbrCard.ZIndex = 33

	local pbrPad = Instance.new("UIPadding")
	pbrPad.PaddingLeft = UDim.new(0, 14)
	pbrPad.PaddingRight = UDim.new(0, 12)
	pbrPad.Parent = pbrCard

	local pbrTitleLbl = Instance.new("TextLabel")
	pbrTitleLbl.Size = UDim2.new(1, -96, 1, 0)
	pbrTitleLbl.Position = UDim2.fromOffset(6, 0)
	pbrTitleLbl.BackgroundTransparency = 1
	pbrTitleLbl.Font = Enum.Font.GothamBold
	pbrTitleLbl.TextSize = 13
	pbrTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	pbrTitleLbl.TextYAlignment = Enum.TextYAlignment.Center
	pbrTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	pbrTitleLbl.ZIndex = 34
	pbrTitleLbl.Parent = pbrCard

	local pbrSetsBadge = Instance.new("TextLabel")
	pbrSetsBadge.Name = "PbrSetsBadge"
	pbrSetsBadge.Size = UDim2.fromOffset(82, 24)
	pbrSetsBadge.Position = UDim2.new(1, -82, 0.5, -12)
	pbrSetsBadge.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	pbrSetsBadge.Font = Enum.Font.GothamBlack
	pbrSetsBadge.TextSize = 11
	pbrSetsBadge.TextTruncate = Enum.TextTruncate.AtEnd
	pbrSetsBadge.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	pbrSetsBadge.Text = "6 SETS"
	pbrSetsBadge.ZIndex = 34
	pbrSetsBadge.Parent = pbrCard
	Instance.new("UICorner", pbrSetsBadge).CornerRadius = UiTheme.RADII.SM

	local pbrBadgeStroke = Instance.new("UIStroke")
	pbrBadgeStroke.Color = UiTheme.COLORS.ACCENT_SUCCESS
	pbrBadgeStroke.Thickness = 1.2
	pbrBadgeStroke.Transparency = 0.15
	pbrBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pbrBadgeStroke.Parent = pbrSetsBadge

	local pbrStroke = pbrCard:FindFirstChildOfClass("UIStroke")
	local pbrStrip = pbrCard:FindFirstChild("RarityStrip")

	local PBR_MATERIAL_NAMES: { string } = {
		"ScrapGunmetal",
		"ScrapRustedPlate",
		"ScrapHazardStripes",
		"ScrapIndustrialGrate",
		"ScrapCarbonAlloy",
		"ScrapMoltenSlag",
	}

	local function updatePbrStatus(): ()
		local activeCount = 0
		for _, matName in ipairs(PBR_MATERIAL_NAMES) do
			local variant = MaterialService:FindFirstChild(matName)
			if variant and variant:IsA("MaterialVariant") then
				activeCount += 1
			end
		end
		local isPbrActive = activeCount > 0
		local accentColor = if isPbrActive
			then UiTheme.COLORS.ACCENT_SUCCESS
			else UiTheme.COLORS.ACCENT_CYAN
		pbrTitleLbl.Text = if isPbrActive
			then string.format("◈ AAA PBR MATERIALS: AKTIV (%d/6)", activeCount)
			else "◈ AAA PBR MATERIALS: STANDARD"
		pbrTitleLbl.TextColor3 = accentColor
		pbrSetsBadge.Text = if isPbrActive then "✓ 6 SETS" else "6 SETS"
		pbrSetsBadge.TextColor3 = accentColor
		pbrBadgeStroke.Color = accentColor
		if pbrStroke then
			pbrStroke.Color = accentColor
		end
		if pbrStrip and pbrStrip:IsA("GuiObject") then
			pbrStrip.BackgroundColor3 = accentColor
		end
	end
	updatePbrStatus()

	-- 6. Reduced Motion (O74): schaltet Hover-Lean, Icon-Jump, Gleam und FOV-Kick ab (Attribut ReducedMotion)
	local reducedMotion = localPlayer:GetAttribute("ReducedMotion") == true
	local motionBtn = createSettingRow(6, "Reduzierte Bewegung", "Weniger UI-Animation & FOV-Kick")
	local function applyReducedMotion(): ()
		localPlayer:SetAttribute("ReducedMotion", reducedMotion)
		if reducedMotion then
			_setButtonVisual(
				motionBtn,
				"✓ AN",
				UiTheme.COLORS.ACCENT_SUCCESS,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_SUCCESS
			)
		else
			_setButtonVisual(
				motionBtn,
				"■ AUS",
				UiTheme.COLORS.ACCENT_DANGER,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_DANGER
			)
		end
	end
	applyReducedMotion()
	motionBtn.Activated:Connect(function()
		reducedMotion = not reducedMotion
		applyReducedMotion()
	end)

	return {
		shell = shell,
		open = function(): ()
			updatePbrStatus()
			shell.setVisible(true)
		end,
	}
end

return SettingsModal
