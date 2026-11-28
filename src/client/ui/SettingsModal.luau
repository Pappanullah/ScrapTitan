--!strict

local Players = game:GetService("Players")

local controllersFolder = script.Parent.Parent:WaitForChild("controllers")
local FeedbackController = require(controllersFolder:WaitForChild("FeedbackController"))
local LightingController = require(controllersFolder:WaitForChild("LightingController"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local SettingsModal = {}

local SFX_LEVELS: { { label: string, mult: number } } = {
	{ label = "100%", mult = 1.0 },
	{ label = "50%", mult = 0.5 },
	{ label = "0%", mult = 0.0 },
}

function SettingsModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "EINSTELLUNGEN", UiTheme.COLORS.CYAN, UDim2.fromOffset(440, 340))
	local body = shell.body

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.Padding = UDim.new(0, 10)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = body

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 4)
	padding.Parent = body

	local function createSettingRow(order: number, labelText: string, description: string): TextButton
		local row = Instance.new("Frame")
		row.LayoutOrder = order
		row.Size = UDim2.new(1, 0, 0, 56)
		row.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		row.ZIndex = 33
		row.Parent = body
		UiTheme.stylePanel(row, Color3.fromRGB(58, 70, 92), 10)

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -138, 0, 22)
		titleLbl.Position = UDim2.fromOffset(14, 8)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextSize = 15
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		titleLbl.Text = labelText
		titleLbl.ZIndex = 34
		titleLbl.Parent = row

		local descLbl = Instance.new("TextLabel")
		descLbl.Size = UDim2.new(1, -138, 0, 16)
		descLbl.Position = UDim2.fromOffset(14, 31)
		descLbl.BackgroundTransparency = 1
		descLbl.Font = Enum.Font.Gotham
		descLbl.TextSize = 11
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		descLbl.Text = description
		descLbl.ZIndex = 34
		descLbl.Parent = row

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(106, 36)
		btn.Position = UDim2.new(1, -118, 0.5, -18)
		btn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 14
		btn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		btn.ZIndex = 34
		btn.Parent = row
		UiTheme.stylePanel(btn, UiTheme.COLORS.CYAN, 8)
		UiTheme.addButtonJuice(btn)

		return btn
	end

	-- 1. SFX-Lautstärke (100% -> 50% -> 0%)
	local sfxIndex = 1
	local sfxBtn = createSettingRow(1, "SFX-Lautstärke", "Effekt- & UI-Soundlautstärke")
	local function applySfx(): ()
		local entry = SFX_LEVELS[sfxIndex]
		FeedbackController.setVolumeMultiplier(entry.mult)
		sfxBtn.Text = entry.label
		sfxBtn.BackgroundColor3 = if entry.mult > 0 then UiTheme.COLORS.CYAN else UiTheme.COLORS.BG_PANEL
		sfxBtn.TextColor3 = if entry.mult > 0 then UiTheme.COLORS.BG_DARK else UiTheme.COLORS.TEXT_DIM
	end
	applySfx()
	sfxBtn.Activated:Connect(function()
		sfxIndex = (sfxIndex % #SFX_LEVELS) + 1
		applySfx()
	end)

	-- 2. Low-GFX-Modus (AUS / AN)
	local lowGfxEnabled = false
	local lowGfxBtn = createSettingRow(2, "Low-GFX-Modus", "Reduziert Schatten & Partikel für mehr FPS")
	local function applyLowGfx(): ()
		local setLowGfx = (LightingController :: any).setLowGfx
		if type(setLowGfx) == "function" then
			setLowGfx(lowGfxEnabled)
		else
			UiTheme.setLowGraphics(lowGfxEnabled)
		end
		lowGfxBtn.Text = if lowGfxEnabled then "AN" else "AUS"
		lowGfxBtn.BackgroundColor3 = if lowGfxEnabled then UiTheme.COLORS.GREEN else UiTheme.COLORS.BG_PANEL
		lowGfxBtn.TextColor3 = if lowGfxEnabled then UiTheme.COLORS.BG_DARK else UiTheme.COLORS.TEXT_MAIN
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
		dmgBtn.Text = if showDamageNumbers then "AN" else "AUS"
		dmgBtn.BackgroundColor3 = if showDamageNumbers then UiTheme.COLORS.GREEN else UiTheme.COLORS.RED
		dmgBtn.TextColor3 = UiTheme.COLORS.BG_DARK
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
		shakeBtn.Text = if cameraShakeEnabled then "AN" else "AUS"
		shakeBtn.BackgroundColor3 = if cameraShakeEnabled then UiTheme.COLORS.GREEN else UiTheme.COLORS.RED
		shakeBtn.TextColor3 = UiTheme.COLORS.BG_DARK
	end
	applyCameraShake()
	shakeBtn.Activated:Connect(function()
		cameraShakeEnabled = not cameraShakeEnabled
		applyCameraShake()
	end)

	return {
		shell = shell,
		open = function(): ()
			shell.setVisible(true)
		end,
	}
end

return SettingsModal
