local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("CustomScriptMenu") then
	playerGui.CustomScriptMenu:Destroy()
end
if playerGui:FindFirstChild("FroyEspFolder") then
	playerGui.FroyEspFolder:Destroy()
end

local LOGO_ID = "rbxassetid://128098705836030"
local HEADER_LOGO_ID = "rbxassetid://107341752635035"
local BG_LOGO_ID = "rbxassetid://138602350751885"
local CLOSE_LOGO_ID = "rbxassetid://92896613664210"
local JUMP_LOGO_ID = "rbxassetid://104248091008837"
local BOUNCE_LOGO_ID = "rbxassetid://104049768205514"

local JUMP_THUMB_ID = "rbxthumb://type=Asset&id=104248091008837&w=420&h=420"
local BOUNCE_THUMB_ID = "rbxthumb://type=Asset&id=104049768205514&w=420&h=420"

local SLIDER_PURPLE_ACCENT = Color3.fromRGB(195, 85, 255)
local SLIDER_PURPLE_LIGHT = Color3.fromRGB(235, 130, 255)
local SLIDER_TRACK_PURPLE = Color3.fromRGB(36, 20, 56)

local PURPLE_COCKTAIL_SEQUENCE = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(115, 42, 220)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(185, 65, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(238, 95, 210))
})

local BLUE_COCKTAIL_SWEEP_SEQUENCE = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(190, 248, 255)),
	ColorSequenceKeypoint.new(0.14, Color3.fromRGB(65, 185, 255)),
	ColorSequenceKeypoint.new(0.32, Color3.fromRGB(35, 115, 235)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(175, 245, 255)),
	ColorSequenceKeypoint.new(0.68, Color3.fromRGB(55, 175, 255)),
	ColorSequenceKeypoint.new(0.86, Color3.fromRGB(35, 115, 235)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(190, 248, 255))
})

local UI_COLOR_PRESETS = {
	{ name = "Blue Cocktail Slow Sweep", primary = Color3.fromRGB(45, 165, 255), secondary = Color3.fromRGB(95, 230, 255) },
	{ name = "Violet & Rose", primary = Color3.fromRGB(145, 85, 255), secondary = Color3.fromRGB(245, 95, 155) },
	{ name = "Emerald & Teal", primary = Color3.fromRGB(45, 185, 125), secondary = Color3.fromRGB(35, 155, 175) },
	{ name = "Blue Cocktail & Aura", primary = Color3.fromRGB(55, 185, 255), secondary = Color3.fromRGB(120, 235, 255) },
	{ name = "Crimson & Gold", primary = Color3.fromRGB(220, 60, 80), secondary = Color3.fromRGB(235, 180, 60) }
}

local state = {
	runEnabled = false,
	runSpeedVal = 50,
	infJumpEnabled = false,
	jumpBtnSize = 58,
	infJumpHeight = 65,
	jumpBtnLocked = false,
	bouncePanelShown = false,
	bounceActive = false,
	bounceHeight = 95,
	bounceLogoSize = 64,
	bounceAccuracy = 150,
	espPlayersEnabled = false,
	espDangerEnabled = false,
	fullbrightEnabled = false,
	selectedThemeIndex = 1,
	colorCycleEnabled = false,
	windowFadeValue = 25
}

local themeTargets = {
	primaryStrokes = {},
	secondaryStrokes = {},
	primaryFills = {},
	secondaryButtons = {},
	blueCocktailRings = {}
}

local function registerPrimaryStroke(obj) table.insert(themeTargets.primaryStrokes, obj) end
local function registerSecondaryStroke(obj) table.insert(themeTargets.secondaryStrokes, obj) end
local function registerPrimaryFill(obj) table.insert(themeTargets.primaryFills, obj) end
local function registerSecondaryButton(obj) table.insert(themeTargets.secondaryButtons, obj) end

local function attachBlueCocktailSweep(strokeObj, baseAngle, isOverrideGetter)
	strokeObj.Color = Color3.fromRGB(255, 255, 255)
	strokeObj.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeObj.LineJoinMode = Enum.LineJoinMode.Round

	local grad = strokeObj:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	grad.Color = BLUE_COCKTAIL_SWEEP_SEQUENCE
	grad.Rotation = baseAngle or 0
	grad.Enabled = true
	grad.Parent = strokeObj

	table.insert(themeTargets.blueCocktailRings, {
		stroke = strokeObj,
		grad = grad,
		baseAngle = baseAngle or 0,
		isOverrideGetter = isOverrideGetter
	})
	return grad
end

local function applyRoundedCocktailFrame(parent, radiusPx, strokeThickness, angleOffset, isOverrideGetter)
	local corner = parent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = parent

	local stroke = parent:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Thickness = strokeThickness or 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = parent

	attachBlueCocktailSweep(stroke, angleOffset or 0, isOverrideGetter)
	return corner, stroke
end

RunService.Heartbeat:Connect(function(dt)
	if not state.runEnabled then return end
	pcall(function()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 and hum.MoveDirection.Magnitude > 0 then
			local spd = math.clamp(state.runSpeedVal, 1, 500)
			root.CFrame = root.CFrame + (hum.MoveDirection * (spd * dt))
		end
	end)
end)

local function triggerInfiniteJump()
	if not state.infJumpEnabled then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	local upwardVel = math.clamp(state.infJumpHeight * 0.85, 8, 425)
	root.AssemblyLinearVelocity = Vector3.new(
		root.AssemblyLinearVelocity.X,
		upwardVel,
		root.AssemblyLinearVelocity.Z
	)
end

local lastBounceTime = 0
local bounceConnections = {}

local function clearBounceConnections()
	for _, conn in ipairs(bounceConnections) do
		conn:Disconnect()
	end
	table.clear(bounceConnections)
end

local function applyBounceBoost(root, hum)
	if not state.bounceActive or not root or not hum or hum.Health <= 0 then return end
	local now = os.clock()
	local accAlpha = math.clamp((state.bounceAccuracy - 1) / 249, 0, 1)
	if now - lastBounceTime < (0.14 - accAlpha * 0.09) then return end

	lastBounceTime = now
	local heightRatio = math.clamp(state.bounceHeight / 200, 0.01, 1)
	local accuracyBoost = 0.75 + accAlpha * 0.25
	local bounceVel = math.clamp(heightRatio * 185 * accuracyBoost, 10, 230)

	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	root.AssemblyLinearVelocity = Vector3.new(
		root.AssemblyLinearVelocity.X,
		bounceVel,
		root.AssemblyLinearVelocity.Z
	)

	task.delay(0.03, function()
		if state.bounceActive and root and root.Parent and hum and hum.Health > 0 then
			if root.AssemblyLinearVelocity.Y < bounceVel * 0.65 then
				root.AssemblyLinearVelocity = Vector3.new(
					root.AssemblyLinearVelocity.X,
					bounceVel,
					root.AssemblyLinearVelocity.Z
				)
			end
		end
	end)
end

local function hookBounceCharacter(char)
	clearBounceConnections()
	if not char then return end

	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if not hum or not root then return end

	local wasAirborne = false
	table.insert(bounceConnections, hum.StateChanged:Connect(function(_, newState)
		if not state.bounceActive then return end
		if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping then
			wasAirborne = true
		elseif newState == Enum.HumanoidStateType.Landed and wasAirborne then
			wasAirborne = false
			applyBounceBoost(root, hum)
		end
	end))

	local function bindTouch(part)
		if part:IsA("BasePart") then
			table.insert(bounceConnections, part.Touched:Connect(function(hit)
				if not state.bounceActive or not hit or not hit:IsA("BasePart") then return end
				if hit:IsDescendantOf(char) or not hit.CanCollide then return end
				if hit.Position.Y <= root.Position.Y - 1.2 then
					applyBounceBoost(root, hum)
				end
			end))
		end
	end

	for _, desc in ipairs(char:GetDescendants()) do
		bindTouch(desc)
	end
	table.insert(bounceConnections, char.DescendantAdded:Connect(bindTouch))
end

if player.Character then task.spawn(hookBounceCharacter, player.Character) end
player.CharacterAdded:Connect(hookBounceCharacter)

UserInputService.JumpRequest:Connect(function()
	if state.infJumpEnabled then
		triggerInfiniteJump()
	end
end)
local savedLightingProps = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient
}

local function setFullbrightEnabled(enabled)
	state.fullbrightEnabled = enabled
	if enabled then
		savedLightingProps = {
			Brightness = Lighting.Brightness,
			ClockTime = Lighting.ClockTime,
			FogEnd = Lighting.FogEnd,
			GlobalShadows = Lighting.GlobalShadows,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient
		}
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(190, 190, 195)
		Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 195)
	else
		Lighting.Brightness = savedLightingProps.Brightness
		Lighting.ClockTime = savedLightingProps.ClockTime
		Lighting.FogEnd = savedLightingProps.FogEnd
		Lighting.GlobalShadows = savedLightingProps.GlobalShadows
		Lighting.Ambient = savedLightingProps.Ambient
		Lighting.OutdoorAmbient = savedLightingProps.OutdoorAmbient
	end
end

local espFolder = Instance.new("Folder")
espFolder.Name = "FroyEspFolder"
espFolder.Parent = playerGui

local playerEspCache = {}
local dangerEspCache = {}

local function createEspBadge(adornPart, titleText, fillColor, outlineColor)
	if not adornPart then return nil, nil end

	local hl = Instance.new("Highlight")
	hl.Name = "FroyEspHighlight"
	hl.Adornee = adornPart.Parent:IsA("Model") and adornPart.Parent or adornPart
	hl.FillColor = fillColor
	hl.OutlineColor = outlineColor
	hl.FillTransparency = 0.55
	hl.OutlineTransparency = 0.05
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = espFolder

	local bb = Instance.new("BillboardGui")
	bb.Name = "FroyEspTag"
	bb.Adornee = adornPart
	bb.Size = UDim2.new(0, 140, 0, 32)
	bb.StudsOffset = Vector3.new(0, 2.8, 0)
	bb.AlwaysOnTop = true
	bb.Parent = espFolder

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, 0, 1, 0)
	txt.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
	txt.BackgroundTransparency = 0.3
	txt.TextColor3 = outlineColor
	txt.Font = Enum.Font.GothamBold
	txt.TextSize = 11
	txt.TextStrokeTransparency = 0.35
	txt.Text = titleText
	txt.Parent = bb
	Instance.new("UICorner", txt).CornerRadius = UDim.new(0, 6)

	return hl, { gui = bb, label = txt, baseTitle = titleText }
end

local function clearPlayerEsp()
	for _, entry in pairs(playerEspCache) do
		if entry.hl then entry.hl:Destroy() end
		if entry.tag and entry.tag.gui then entry.tag.gui:Destroy() end
	end
	table.clear(playerEspCache)
end

local function clearDangerEsp()
	for _, entry in pairs(dangerEspCache) do
		if entry.hl then entry.hl:Destroy() end
		if entry.tag and entry.tag.gui then entry.tag.gui:Destroy() end
	end
	table.clear(dangerEspCache)
end

local function isDangerCandidate(model)
	if not model:IsA("Model") then return false end
	if Players:GetPlayerFromCharacter(model) then return false end
	if player.Character and model == player.Character then return false end

	local hum = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then return false end

	local lowerName = string.lower(model.Name)
	local dangerKeywords = { "nextbot", "bot", "monster", "killer", "entity", "enemy", "chaser", "hunter", "evil", "npc" }
	for _, kw in ipairs(dangerKeywords) do
		if string.find(lowerName, kw, 1, true) then
			return true, root
		end
	end

	if hum and hum.Health > 0 then
		return true, root
	end

	return false, nil
end

local function refreshDangerEsp()
	clearDangerEsp()
	if not state.espDangerEnabled then return end

	for _, desc in ipairs(workspace:GetDescendants()) do
		local ok, root = isDangerCandidate(desc)
		if ok and root then
			local hl, tag = createEspBadge(
				root,
				"⚠️ " .. desc.Name,
				Color3.fromRGB(255, 55, 85),
				Color3.fromRGB(255, 115, 135)
			)
			dangerEspCache[desc] = { root = root, hl = hl, tag = tag }
		end
	end
end

local function setPlayerEspEnabled(enabled)
	state.espPlayersEnabled = enabled
	if not enabled then
		clearPlayerEsp()
	end
end

local function setDangerEspEnabled(enabled)
	state.espDangerEnabled = enabled
	refreshDangerEsp()
end

local espScanAccum = 0
RunService.Heartbeat:Connect(function(dt)
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

	if state.espPlayersEnabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				local root = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Head")
				if root then
					local entry = playerEspCache[plr]
					if not entry or not entry.hl or not entry.hl.Parent or entry.root ~= root then
						if entry then
							if entry.hl then entry.hl:Destroy() end
							if entry.tag and entry.tag.gui then entry.tag.gui:Destroy() end
						end
						local hl, tag = createEspBadge(
							root,
							plr.DisplayName,
							Color3.fromRGB(65, 200, 255),
							Color3.fromRGB(165, 240, 255)
						)
						entry = { root = root, hl = hl, tag = tag }
						playerEspCache[plr] = entry
					end
					if entry.tag and entry.tag.label then
						local distText = myRoot and (" [" .. math.round((root.Position - myRoot.Position).Magnitude) .. "m]") or ""
						entry.tag.label.Text = entry.tag.baseTitle .. distText
					end
				end
			elseif playerEspCache[plr] then
				local old = playerEspCache[plr]
				if old.hl then old.hl:Destroy() end
				if old.tag and old.tag.gui then old.tag.gui:Destroy() end
				playerEspCache[plr] = nil
			end
		end
	end

	if state.espDangerEnabled then
		espScanAccum += dt
		if espScanAccum >= 2.0 then
			espScanAccum = 0
			refreshDangerEsp()
		end
		for model, entry in pairs(dangerEspCache) do
			if not model or not model.Parent or not entry.root or not entry.root.Parent then
				if entry.hl then entry.hl:Destroy() end
				if entry.tag and entry.tag.gui then entry.tag.gui:Destroy() end
				dangerEspCache[model] = nil
			elseif entry.tag and entry.tag.label then
				local distText = myRoot and (" [" .. math.round((entry.root.Position - myRoot.Position).Magnitude) .. "m]") or ""
				entry.tag.label.Text = entry.tag.baseTitle .. distText
			end
		end
	end
end)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomScriptMenu"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 1000000
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local jumpFloatBtn = Instance.new("ImageButton")
jumpFloatBtn.Name = "InfinityJumpButton"
jumpFloatBtn.AnchorPoint = Vector2.new(1, 0.5)
jumpFloatBtn.Position = UDim2.new(1, -24, 0.65, 0)
jumpFloatBtn.Size = UDim2.new(0, state.jumpBtnSize, 0, state.jumpBtnSize)
jumpFloatBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
jumpFloatBtn.BackgroundTransparency = 0.1
jumpFloatBtn.Image = JUMP_LOGO_ID
jumpFloatBtn.ScaleType = Enum.ScaleType.Fit
jumpFloatBtn.ClipsDescendants = true
jumpFloatBtn.Visible = false
jumpFloatBtn.Active = true
jumpFloatBtn.Draggable = true
jumpFloatBtn.ZIndex = 9500
jumpFloatBtn.Parent = screenGui
Instance.new("UICorner", jumpFloatBtn).CornerRadius = UDim.new(1, 0)
local jumpBtnStroke = Instance.new("UIStroke", jumpFloatBtn)
jumpBtnStroke.Thickness = 2.2
attachBlueCocktailSweep(jumpBtnStroke, 72, function() return state.jumpBtnLocked end)
jumpFloatBtn.MouseButton1Click:Connect(triggerInfiniteJump)

task.delay(1.2, function()
	if jumpFloatBtn and jumpFloatBtn.Parent and not jumpFloatBtn.IsLoaded then
		jumpFloatBtn.Image = JUMP_THUMB_ID
	end
end)

local BOUNCE_GREEN_WHITE_SWEEP = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(55, 225, 130)),
	ColorSequenceKeypoint.new(0.18, Color3.fromRGB(145, 255, 195)),
	ColorSequenceKeypoint.new(0.32, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.46, Color3.fromRGB(145, 255, 195)),
	ColorSequenceKeypoint.new(0.70, Color3.fromRGB(45, 195, 110)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(55, 225, 130))
})

local BOUNCE_PURPLE_WHITE_SWEEP = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(155, 65, 255)),
	ColorSequenceKeypoint.new(0.18, Color3.fromRGB(215, 155, 255)),
	ColorSequenceKeypoint.new(0.32, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.46, Color3.fromRGB(215, 155, 255)),
	ColorSequenceKeypoint.new(0.70, Color3.fromRGB(125, 45, 225)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(155, 65, 255))
})

local bounceFloatBtn = Instance.new("ImageButton")
bounceFloatBtn.Name = "BounceSystemButton"
bounceFloatBtn.AnchorPoint = Vector2.new(0, 0.5)
bounceFloatBtn.Position = UDim2.new(0, 20, 0.68, 0)
bounceFloatBtn.Size = UDim2.new(0, state.bounceLogoSize, 0, state.bounceLogoSize)
bounceFloatBtn.BackgroundColor3 = Color3.fromRGB(26, 20, 38)
bounceFloatBtn.BackgroundTransparency = 0.1
bounceFloatBtn.Image = BOUNCE_LOGO_ID
bounceFloatBtn.ScaleType = Enum.ScaleType.Fit
bounceFloatBtn.ClipsDescendants = true
bounceFloatBtn.Visible = false
bounceFloatBtn.Active = true
bounceFloatBtn.Draggable = true
bounceFloatBtn.ZIndex = 9500
bounceFloatBtn.Parent = screenGui
Instance.new("UICorner", bounceFloatBtn).CornerRadius = UDim.new(1, 0)
local bounceBtnStroke = Instance.new("UIStroke", bounceFloatBtn)
bounceBtnStroke.Thickness = 2.5
bounceBtnStroke.Color = Color3.fromRGB(255, 255, 255)
bounceBtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
bounceBtnStroke.LineJoinMode = Enum.LineJoinMode.Round

local bounceSweepGrad = Instance.new("UIGradient")
bounceSweepGrad.Color = BOUNCE_PURPLE_WHITE_SWEEP
bounceSweepGrad.Rotation = 0
bounceSweepGrad.Enabled = true
bounceSweepGrad.Parent = bounceBtnStroke

task.delay(1.2, function()
	if bounceFloatBtn and bounceFloatBtn.Parent and not bounceFloatBtn.IsLoaded then
		bounceFloatBtn.Image = BOUNCE_THUMB_ID
	end
end)

local bounceActiveToggleRef = nil

local function setBounceActiveState(active, syncMenuToggle)
	state.bounceActive = active
	if active then
		bounceSweepGrad.Color = BOUNCE_GREEN_WHITE_SWEEP
		bounceFloatBtn.BackgroundColor3 = Color3.fromRGB(20, 44, 32)
	else
		bounceSweepGrad.Color = BOUNCE_PURPLE_WHITE_SWEEP
		bounceFloatBtn.BackgroundColor3 = Color3.fromRGB(26, 20, 38)
	end
	if syncMenuToggle and bounceActiveToggleRef then
		bounceActiveToggleRef.setState(active, false)
	end
end

local function updateBounceLogoSize(newSize)
	state.bounceLogoSize = math.clamp(math.round(newSize), 1, 200)
	bounceFloatBtn.Size = UDim2.new(0, state.bounceLogoSize, 0, state.bounceLogoSize)
end

bounceFloatBtn.MouseButton1Click:Connect(function()
	setBounceActiveState(not state.bounceActive, true)
end)

local function updateJumpButtonSize(newSize)
	state.jumpBtnSize = math.clamp(math.round(newSize), 1, 100)
	jumpFloatBtn.Size = UDim2.new(0, state.jumpBtnSize, 0, state.jumpBtnSize)
end

local function setJumpButtonLocked(locked)
	state.jumpBtnLocked = locked
	jumpFloatBtn.Draggable = not locked
	jumpBtnStroke.Color = locked and Color3.fromRGB(255, 185, 65) or Color3.fromRGB(255, 255, 255)
end
local LOGO_SIZE = UDim2.new(0, 62, 0, 36)
local LOGO_SHOWN_POS = UDim2.new(0.5, 0, 0, 10)
local LOGO_HIDDEN_POS = UDim2.new(0.5, 0, 0, -46)

local topLogoBtn = Instance.new("ImageButton")
topLogoBtn.Name = "TopCenterLogoButton"
topLogoBtn.AnchorPoint = Vector2.new(0.5, 0)
topLogoBtn.Position = LOGO_HIDDEN_POS
topLogoBtn.Size = LOGO_SIZE
topLogoBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
topLogoBtn.BackgroundTransparency = 0.05
topLogoBtn.Image = LOGO_ID
topLogoBtn.ImageTransparency = 1
topLogoBtn.ScaleType = Enum.ScaleType.Fit
topLogoBtn.ClipsDescendants = true
topLogoBtn.Active = true
topLogoBtn.Draggable = true
topLogoBtn.ZIndex = 9900
topLogoBtn.Parent = screenGui
Instance.new("UICorner", topLogoBtn).CornerRadius = UDim.new(0, 12)
local logoStroke = Instance.new("UIStroke", topLogoBtn)
logoStroke.Thickness = 2.2
attachBlueCocktailSweep(logoStroke, 0, function() return false end)
local logoScale = Instance.new("UIScale", topLogoBtn)

TweenService:Create(
	topLogoBtn,
	TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	{ Position = LOGO_SHOWN_POS, ImageTransparency = 0 }
):Play()

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 420, 0, 290)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
mainFrame.BackgroundTransparency = 0.35
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 9000
mainFrame.Parent = screenGui

local bgImage = Instance.new("ImageLabel", mainFrame)
bgImage.Name = "WindowBackgroundImage"
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.Position = UDim2.new(0, 0, 0, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image = BG_LOGO_ID
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ClipsDescendants = true
bgImage.ZIndex = 9005
Instance.new("UICorner", bgImage).CornerRadius = UDim.new(0, 16)

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 18)
local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 2.1
attachBlueCocktailSweep(mainStroke, 15, function() return false end)
local frameScale = Instance.new("UIScale", mainFrame)

local topBar = Instance.new("Frame", mainFrame)
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 42)
topBar.BackgroundColor3 = Color3.fromRGB(26, 26, 33)
topBar.BackgroundTransparency = 0.25
topBar.BorderSizePixel = 0
topBar.ClipsDescendants = true
topBar.ZIndex = 9020
applyRoundedCocktailFrame(topBar, 18, 1.4, 35, function() return false end)

local headerLogo = Instance.new("ImageLabel", topBar)
headerLogo.Size = UDim2.new(0, 28, 0, 28)
headerLogo.AnchorPoint = Vector2.new(0, 0.5)
headerLogo.Position = UDim2.new(0, 10, 0.5, 0)
headerLogo.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
headerLogo.BackgroundTransparency = 0.15
headerLogo.Image = HEADER_LOGO_ID
headerLogo.ScaleType = Enum.ScaleType.Fit
headerLogo.ClipsDescendants = true
headerLogo.ZIndex = 9030
Instance.new("UICorner", headerLogo).CornerRadius = UDim.new(1, 0)
local headerLogoStroke = Instance.new("UIStroke", headerLogo)
headerLogoStroke.Thickness = 1.7
attachBlueCocktailSweep(headerLogoStroke, 50, function() return false end)

local titleLabel = Instance.new("TextLabel", topBar)
titleLabel.Size = UDim2.new(1, -90, 1, 0)
titleLabel.Position = UDim2.new(0, 46, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "RVX 4258FROY Hub 💟"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 9030

local closeBtn = Instance.new("ImageButton", topBar)
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.AnchorPoint = Vector2.new(1, 0.5)
closeBtn.Position = UDim2.new(1, -8, 0.5, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
closeBtn.BackgroundTransparency = 0.15
closeBtn.Image = CLOSE_LOGO_ID
closeBtn.ScaleType = Enum.ScaleType.Fit
closeBtn.ClipsDescendants = true
closeBtn.ZIndex = 9030
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 10)
local closeStroke = Instance.new("UIStroke", closeBtn)
closeStroke.Color = Color3.fromRGB(220, 75, 95)
closeStroke.Thickness = 1.5
closeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
closeStroke.LineJoinMode = Enum.LineJoinMode.Round

local function applyWindowFade(val)
	local clamped = math.clamp(math.round(val), 1, 300)
	state.windowFadeValue = clamped
	local alpha = (clamped - 1) / 299
	mainFrame.BackgroundTransparency = 0.25 + alpha * 0.65
	topBar.BackgroundTransparency = 0.2 + alpha * 0.65
	bgImage.ImageTransparency = math.clamp(0.05 + alpha * 0.90, 0, 1)
end

local tabBar = Instance.new("Frame", mainFrame)
tabBar.Size = UDim2.new(1, -24, 0, 36)
tabBar.Position = UDim2.new(0, 12, 0, 48)
tabBar.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
tabBar.BackgroundTransparency = 0.28
tabBar.BorderSizePixel = 0
tabBar.ClipsDescendants = true
tabBar.ZIndex = 9020
applyRoundedCocktailFrame(tabBar, 12, 1.4, 70, function() return false end)
local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 5)

local function createTabButton(name, text, angleOffset)
	local btn = Instance.new("TextButton", tabBar)
	btn.Name = name
	btn.Size = UDim2.new(1 / 3, -4, 1, -6)
	btn.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(170, 175, 190)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.AutoButtonColor = false
	btn.ClipsDescendants = true
	btn.ZIndex = 9030
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 1.45
	attachBlueCocktailSweep(stroke, angleOffset or 0, function() return false end)
	return btn, stroke
end

local playerTabBtn, playerStroke = createTabButton("PlayerTab", "player", 90)
local espTabBtn, espStroke = createTabButton("EspTab", "🧿ESP", 110)
local settingsTabBtn, settingsStroke = createTabButton("SettingsTab", "⚙️ Settings", 130)

local function createPage(name, visible)
	local scroll = Instance.new("ScrollingFrame", mainFrame)
	scroll.Name = name
	scroll.Size = UDim2.new(1, -24, 1, -96)
	scroll.Position = UDim2.new(0, 12, 0, 90)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 4
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Visible = visible
	scroll.ZIndex = 9020
	local layout = Instance.new("UIListLayout", scroll)
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	Instance.new("UIPadding", scroll).PaddingBottom = UDim.new(0, 8)
	return scroll
end

local playerPage = createPage("PlayerPage", true)
local espPage = createPage("EspPage", false)
local settingsPage = createPage("SettingsPage", false)

local currentTab = "player"
local currentPrimaryColor = UI_COLOR_PRESETS[1].primary
local currentSecondaryColor = UI_COLOR_PRESETS[1].secondary

local function applyColorsDirectly(primaryCol, secondaryCol)
	currentPrimaryColor = primaryCol
	currentSecondaryColor = secondaryCol
	mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)

	for _, s in ipairs(themeTargets.primaryStrokes) do s.Color = primaryCol end
	for _, s in ipairs(themeTargets.secondaryStrokes) do s.Color = secondaryCol end
	for _, f in ipairs(themeTargets.primaryFills) do f.BackgroundColor3 = primaryCol end
	for _, b in ipairs(themeTargets.secondaryButtons) do b.BackgroundColor3 = secondaryCol end

	local tabMap = {
		{ btn = playerTabBtn, active = (currentTab == "player") },
		{ btn = espTabBtn, active = (currentTab == "ESP") },
		{ btn = settingsTabBtn, active = (currentTab == "Settings") }
	}
	for _, item in ipairs(tabMap) do
		item.btn.BackgroundColor3 = item.active and primaryCol or Color3.fromRGB(32, 32, 40)
		item.btn.TextColor3 = item.active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 175, 190)
	end
end

local function createToggleRow(parent, order, labelText, initialState, onToggled)
	local card = Instance.new("Frame", parent)
	card.LayoutOrder = order
	card.Size = UDim2.new(1, -6, 0, 44)
	card.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
	card.BackgroundTransparency = 0.28
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 9030
	applyRoundedCocktailFrame(card, 12, 1.35, order * 24, function() return false end)

	local label = Instance.new("TextLabel", card)
	label.Size = UDim2.new(1, -110, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(245, 248, 255)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 9040

	local btn = Instance.new("TextButton", card)
	btn.Size = UDim2.new(0, 84, 0, 28)
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, -8, 0.5, 0)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.AutoButtonColor = false
	btn.ClipsDescendants = true
	btn.ZIndex = 9040
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
	local btnStroke = Instance.new("UIStroke", btn)
	btnStroke.Thickness = 1.4
	attachBlueCocktailSweep(btnStroke, order * 36, function() return false end)

	local active = initialState or false
	local function applyVisual(val)
		active = val
		btn.Text = active and "ON" or "OFF"
		btn.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	btn.MouseButton1Click:Connect(function()
		applyVisual(not active)
		if onToggled then
			onToggled(active)
		end
	end)

	applyVisual(active)
	return {
		setState = function(val, triggerCallback)
			applyVisual(val)
			if triggerCallback and onToggled then
				onToggled(active)
			end
		end
	}
end

local function createSliderInputRow(parent, order, labelText, minVal, maxVal, defaultVal, onChanged)
	local card = Instance.new("Frame", parent)
	card.LayoutOrder = order
	card.Size = UDim2.new(1, -6, 0, 64)
	card.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
	card.BackgroundTransparency = 0.28
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 9030
	applyRoundedCocktailFrame(card, 12, 1.35, order * 28, function() return false end)

	local title = Instance.new("TextLabel", card)
	title.Size = UDim2.new(1, -96, 0, 22)
	title.Position = UDim2.new(0, 10, 0, 5)
	title.BackgroundTransparency = 1
	title.Text = labelText
	title.TextColor3 = Color3.fromRGB(245, 248, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 9040

	local inputBox = Instance.new("TextBox", card)
	inputBox.Size = UDim2.new(0, 72, 0, 24)
	inputBox.AnchorPoint = Vector2.new(1, 0)
	inputBox.Position = UDim2.new(1, -10, 0, 5)
	inputBox.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
	inputBox.Text = tostring(defaultVal)
	inputBox.TextColor3 = SLIDER_PURPLE_LIGHT
	inputBox.Font = Enum.Font.GothamBold
	inputBox.TextSize = 12
	inputBox.ClearTextOnFocus = false
	inputBox.ClipsDescendants = true
	inputBox.ZIndex = 9040
	Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 8)
	local boxStroke = Instance.new("UIStroke", inputBox)
	boxStroke.Color = SLIDER_PURPLE_ACCENT
	boxStroke.Thickness = 1.3
	boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxStroke.LineJoinMode = Enum.LineJoinMode.Round

	local track = Instance.new("Frame", card)
	track.Size = UDim2.new(1, -20, 0, 10)
	track.Position = UDim2.new(0, 10, 0, 40)
	track.BackgroundColor3 = SLIDER_TRACK_PURPLE
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.ZIndex = 9040
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local trackStroke = Instance.new("UIStroke", track)
	trackStroke.Color = Color3.fromRGB(145, 75, 225)
	trackStroke.Thickness = 1.2
	trackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trackStroke.LineJoinMode = Enum.LineJoinMode.Round

	local fill = Instance.new("Frame", track)
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	fill.BorderSizePixel = 0
	fill.ClipsDescendants = true
	fill.ZIndex = 9050
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local purpleCocktailGrad = Instance.new("UIGradient")
	purpleCocktailGrad.Color = PURPLE_COCKTAIL_SEQUENCE
	purpleCocktailGrad.Rotation = 0
	purpleCocktailGrad.Enabled = true
	purpleCocktailGrad.Parent = fill

	local knob = Instance.new("TextButton", card)
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundColor3 = Color3.fromRGB(248, 220, 255)
	knob.Text = ""
	knob.ZIndex = 9060
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local knobStroke = Instance.new("UIStroke", knob)
	knobStroke.Color = SLIDER_PURPLE_ACCENT
	knobStroke.Thickness = 1.6
	knobStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	knobStroke.LineJoinMode = Enum.LineJoinMode.Round

	local currentVal = defaultVal
	local dragging = false

	local function setValue(rawVal, fromInput)
		local num = tonumber(rawVal)
		if not num then
			inputBox.Text = tostring(currentVal)
			return
		end
		num = math.clamp(math.round(num), minVal, maxVal)
		currentVal = num
		local ratio = (num - minVal) / math.max(1, (maxVal - minVal))
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(0, 10 + ratio * math.max(1, (card.AbsoluteSize.X - 20)), 0, 45)
		if not fromInput then inputBox.Text = tostring(num) end
		if onChanged then onChanged(num) end
	end

	card:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		setValue(currentVal, true)
	end)

	local function updateFromPointer(posX)
		local alpha = math.clamp((posX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		setValue(minVal + alpha * (maxVal - minVal), false)
	end

	track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			mainFrame.Draggable = false
			updateFromPointer(inp.Position.X)
		end
	end)

	knob.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			mainFrame.Draggable = false
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			updateFromPointer(inp.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			mainFrame.Draggable = true
		end
	end)

	inputBox.FocusLost:Connect(function()
		setValue(inputBox.Text, false)
	end)

	setValue(defaultVal, false)
	return { setValue = function(v) setValue(v, false) end }
end
local espPlayersToggle = createToggleRow(espPage, 1, "👤 ESP ผู้เล่น (กรอบ + ชื่อ/ระยะ)", state.espPlayersEnabled, setPlayerEspEnabled)
local espDangerToggle = createToggleRow(espPage, 2, "⚠️ ESP ตัวอันตราย / Bot / Nextbot", state.espDangerEnabled, setDangerEspEnabled)
local fullbrightToggle = createToggleRow(espPage, 3, "☀️ Fullbright ปรับแสงด่านมืด", state.fullbrightEnabled, setFullbrightEnabled)

local colorCard = Instance.new("Frame", settingsPage)
colorCard.LayoutOrder = 1
colorCard.Size = UDim2.new(1, -6, 0, 118)
colorCard.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
colorCard.BackgroundTransparency = 0.28
colorCard.BorderSizePixel = 0
colorCard.ClipsDescendants = true
colorCard.ZIndex = 9030
applyRoundedCocktailFrame(colorCard, 12, 1.35, 15, function() return false end)

local colorTitle = Instance.new("TextLabel", colorCard)
colorTitle.Size = UDim2.new(1, -20, 0, 22)
colorTitle.Position = UDim2.new(0, 10, 0, 6)
colorTitle.BackgroundTransparency = 1
colorTitle.Text = "🎨 สี UI (ขอบฟ้าค็อกเทลแสงวิ่งช้าๆ สมูท)"
colorTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
colorTitle.Font = Enum.Font.GothamBold
colorTitle.TextSize = 13
colorTitle.TextXAlignment = Enum.TextXAlignment.Left
colorTitle.ZIndex = 9040

local activeThemeLabel = Instance.new("TextLabel", colorCard)
activeThemeLabel.Size = UDim2.new(1, -20, 0, 18)
activeThemeLabel.Position = UDim2.new(0, 10, 0, 26)
activeThemeLabel.BackgroundTransparency = 1
activeThemeLabel.Text = "ธีมปัจจุบัน: หมู่ 1 • " .. UI_COLOR_PRESETS[1].name
activeThemeLabel.TextColor3 = Color3.fromRGB(175, 182, 200)
activeThemeLabel.Font = Enum.Font.Gotham
activeThemeLabel.TextSize = 11
activeThemeLabel.TextXAlignment = Enum.TextXAlignment.Left
activeThemeLabel.ZIndex = 9040

local paletteContainer = Instance.new("Frame", colorCard)
paletteContainer.Size = UDim2.new(1, -20, 0, 62)
paletteContainer.Position = UDim2.new(0, 10, 0, 48)
paletteContainer.BackgroundTransparency = 1
paletteContainer.ZIndex = 9040

local paletteGrid = Instance.new("UIGridLayout", paletteContainer)
paletteGrid.CellSize = UDim2.new(0.2, -5, 1, -4)
paletteGrid.CellPadding = UDim2.new(0, 6, 0, 0)
paletteGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
paletteGrid.VerticalAlignment = Enum.VerticalAlignment.Center

local presetButtons = {}
local cycleToggleRef = nil

local function highlightSwatch(index)
	for i, item in ipairs(presetButtons) do
		local selected = (i == index)
		item.stroke.Color = selected and Color3.fromRGB(215, 250, 255) or Color3.fromRGB(255, 255, 255)
		item.stroke.Thickness = selected and 2.2 or 1.3
	end
end

local function selectColorPreset(index, stopCycle)
	local preset = UI_COLOR_PRESETS[index]
	if not preset then return end
	if stopCycle and state.colorCycleEnabled then
		state.colorCycleEnabled = false
		if cycleToggleRef then cycleToggleRef.setState(false, false) end
	end
	state.selectedThemeIndex = index
	activeThemeLabel.Text = "ธีมปัจจุบัน: หมู่ " .. index .. " • " .. preset.name
	highlightSwatch(index)
	applyColorsDirectly(preset.primary, preset.secondary)
end

for i, preset in ipairs(UI_COLOR_PRESETS) do
	local swatchBtn = Instance.new("TextButton", paletteContainer)
	swatchBtn.LayoutOrder = i
	swatchBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	swatchBtn.Text = ""
	swatchBtn.AutoButtonColor = false
	swatchBtn.ClipsDescendants = true
	swatchBtn.ZIndex = 9050
	Instance.new("UICorner", swatchBtn).CornerRadius = UDim.new(0, 10)
	local swatchStroke = Instance.new("UIStroke", swatchBtn)
	swatchStroke.Thickness = 1.3
	attachBlueCocktailSweep(swatchStroke, i * 45, function() return false end)

	local l = Instance.new("Frame", swatchBtn)
	l.Size = UDim2.new(0.5, 0, 1, 0)
	l.BackgroundColor3 = preset.primary
	l.BorderSizePixel = 0
	l.ZIndex = 9055

	local r = Instance.new("Frame", swatchBtn)
	r.Size = UDim2.new(0.5, 0, 1, 0)
	r.Position = UDim2.new(0.5, 0, 0, 0)
	r.BackgroundColor3 = preset.secondary
	r.BorderSizePixel = 0
	r.ZIndex = 9055

	swatchBtn.MouseButton1Click:Connect(function() selectColorPreset(i, true) end)
	table.insert(presetButtons, { button = swatchBtn, stroke = swatchStroke })
end

local cycleAccumulator = 0
local CYCLE_STEP_DURATION = 1.8
local cocktailSweepAngle = 0
local uiAnimThrottle = 0

RunService.Heartbeat:Connect(function(dt)
	if not screenGui or not screenGui.Parent then return end
	uiAnimThrottle += dt
	if uiAnimThrottle < 0.02 then return end
	local stepDt = uiAnimThrottle
	uiAnimThrottle = 0

	cocktailSweepAngle = (cocktailSweepAngle + stepDt * 38) % 360
	for _, ring in ipairs(themeTargets.blueCocktailRings) do
		local hasOverride = ring.isOverrideGetter and ring.isOverrideGetter()
		ring.grad.Enabled = not hasOverride
		if not hasOverride then
			ring.stroke.Color = Color3.fromRGB(255, 255, 255)
			ring.grad.Rotation = (ring.baseAngle + cocktailSweepAngle) % 360
		end
	end

	if bounceSweepGrad and bounceSweepGrad.Parent then
		bounceSweepGrad.Rotation = (bounceSweepGrad.Rotation + stepDt * 135) % 360
	end

	if not state.colorCycleEnabled then return end
	cycleAccumulator += stepDt
	local idxA = state.selectedThemeIndex
	local idxB = (idxA % #UI_COLOR_PRESETS) + 1
	local pA = UI_COLOR_PRESETS[idxA]
	local pB = UI_COLOR_PRESETS[idxB]
	local alpha = math.clamp(cycleAccumulator / CYCLE_STEP_DURATION, 0, 1)
	applyColorsDirectly(
		pA.primary:Lerp(pB.primary, alpha),
		pA.secondary:Lerp(pB.secondary, alpha)
	)
	activeThemeLabel.Text = "กำลังวนสี: หมู่ " .. idxA .. " ➔ หมู่ " .. idxB
	if cycleAccumulator >= CYCLE_STEP_DURATION then
		cycleAccumulator = 0
		state.selectedThemeIndex = idxB
		highlightSwatch(idxB)
	end
end)

cycleToggleRef = createToggleRow(settingsPage, 2, "🔁 วนสี UI อัตโนมัติ (5 คู่สี)", state.colorCycleEnabled, function(e)
	state.colorCycleEnabled = e
	cycleAccumulator = 0
	if not e then selectColorPreset(state.selectedThemeIndex, false) end
end)

local windowFadeControl = createSliderInputRow(settingsPage, 3, "🌫️ ความจางพื้นหลังหน้าต่าง (1 - 300)", 1, 300, state.windowFadeValue, applyWindowFade)

local saveActionRow = Instance.new("Frame", settingsPage)
saveActionRow.LayoutOrder = 4
saveActionRow.Size = UDim2.new(1, -6, 0, 42)
saveActionRow.BackgroundTransparency = 1
saveActionRow.ZIndex = 9030

local saveConfigBtn = Instance.new("TextButton", saveActionRow)
saveConfigBtn.Size = UDim2.new(0.5, -4, 1, 0)
saveConfigBtn.Position = UDim2.new(0, 0, 0, 0)
saveConfigBtn.BackgroundColor3 = Color3.fromRGB(28, 36, 52)
saveConfigBtn.Text = "📓บันทึกค่า"
saveConfigBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveConfigBtn.Font = Enum.Font.GothamBold
saveConfigBtn.TextSize = 13
saveConfigBtn.ClipsDescendants = true
saveConfigBtn.ZIndex = 9040
registerSecondaryButton(saveConfigBtn)
applyRoundedCocktailFrame(saveConfigBtn, 12, 1.4, 25, function() return false end)

local viewSavedBtn = Instance.new("TextButton", saveActionRow)
viewSavedBtn.Size = UDim2.new(0.5, -4, 1, 0)
viewSavedBtn.Position = UDim2.new(0.5, 4, 0, 0)
viewSavedBtn.BackgroundColor3 = Color3.fromRGB(28, 36, 52)
viewSavedBtn.Text = "📓ดูบันทึกค่า"
viewSavedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
viewSavedBtn.Font = Enum.Font.GothamBold
viewSavedBtn.TextSize = 13
viewSavedBtn.ClipsDescendants = true
viewSavedBtn.ZIndex = 9040
registerSecondaryButton(viewSavedBtn)
applyRoundedCocktailFrame(viewSavedBtn, 12, 1.4, 55, function() return false end)

local resetBtn = Instance.new("TextButton", settingsPage)
resetBtn.LayoutOrder = 5
resetBtn.Size = UDim2.new(1, -6, 0, 40)
resetBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 66)
resetBtn.Text = "🔄 รีเซ็ตค่าทั้งหมดและธีมสี"
resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetBtn.Font = Enum.Font.GothamBold
resetBtn.TextSize = 13
resetBtn.ClipsDescendants = true
resetBtn.ZIndex = 9030
registerSecondaryButton(resetBtn)
applyRoundedCocktailFrame(resetBtn, 12, 1.45, 160, function() return false end)

local runToggle = createToggleRow(playerPage, 1, "🏃 ระบบวิ่ง (Heartbeat CFrame)", state.runEnabled, function(e)
	state.runEnabled = e
end)

local runSpeedControl = createSliderInputRow(playerPage, 2, "⚡ ความเร็ววิ่ง (1 - 500)", 1, 500, state.runSpeedVal, function(v)
	state.runSpeedVal = v
end)

local infJumpToggle = createToggleRow(playerPage, 3, "🦘 Infinity กระโดด + ปุ่มแยก", state.infJumpEnabled, function(e)
	state.infJumpEnabled = e
	jumpFloatBtn.Visible = e
end)

local lockJumpToggle = createToggleRow(playerPage, 4, "🔒 ล็อกตำแหน่งปุ่มกระโดด", state.jumpBtnLocked, setJumpButtonLocked)
local jumpSizeControl = createSliderInputRow(playerPage, 5, "📐 ขนาดโลโก้ปุ่มกระโดด (1 - 100)", 1, 100, state.jumpBtnSize, updateJumpButtonSize)
local jumpHeightControl = createSliderInputRow(playerPage, 6, "⬆️ ความสูง Infinity กระโดด (1 - 500)", 1, 500, state.infJumpHeight, function(v)
	state.infJumpHeight = v
end)

local bounceShowToggle = createToggleRow(playerPage, 7, "💥 แยกโลโก้ระบบเด้ง (กดที่โลโก้เพื่อเปิด/ปิด)", state.bouncePanelShown, function(s)
	state.bouncePanelShown = s
	bounceFloatBtn.Visible = s
	if not s then setBounceActiveState(false, true) end
end)

bounceActiveToggleRef = createToggleRow(playerPage, 8, "⚡ สถานะระบบเด้งเมื่อเท้าแตะวัตถุ (ค้าง/หยุด)", state.bounceActive, function(a)
	setBounceActiveState(a, false)
end)

local bounceHeightControl = createSliderInputRow(playerPage, 9, "🚀 ความสูงระบบเด้ง (1 - 200)", 1, 200, state.bounceHeight, function(v)
	state.bounceHeight = v
end)

local bounceSizeControl = createSliderInputRow(playerPage, 10, "📏 ขนาดโลโก้ระบบเด้ง (1 - 200)", 1, 200, state.bounceLogoSize, updateBounceLogoSize)
local bounceAccuracyControl = createSliderInputRow(playerPage, 11, "🎯 ความแม่นยำระบบเด้ง (1 - 250)", 1, 250, state.bounceAccuracy, function(v)
	state.bounceAccuracy = v
end)
local savedSnapshot = nil

local function captureCurrentSnapshot()
	return {
		savedAt = os.date("%H:%M:%S"),
		runEnabled = state.runEnabled,
		runSpeedVal = state.runSpeedVal,
		infJumpEnabled = state.infJumpEnabled,
		jumpBtnSize = state.jumpBtnSize,
		infJumpHeight = state.infJumpHeight,
		jumpBtnLocked = state.jumpBtnLocked,
		jumpPos = { jumpFloatBtn.Position.X.Scale, jumpFloatBtn.Position.X.Offset, jumpFloatBtn.Position.Y.Scale, jumpFloatBtn.Position.Y.Offset },
		bouncePanelShown = state.bouncePanelShown,
		bounceActive = state.bounceActive,
		bounceHeight = state.bounceHeight,
		bounceLogoSize = state.bounceLogoSize,
		bounceAccuracy = state.bounceAccuracy,
		bouncePos = { bounceFloatBtn.Position.X.Scale, bounceFloatBtn.Position.X.Offset, bounceFloatBtn.Position.Y.Scale, bounceFloatBtn.Position.Y.Offset },
		espPlayersEnabled = state.espPlayersEnabled,
		espDangerEnabled = state.espDangerEnabled,
		fullbrightEnabled = state.fullbrightEnabled,
		selectedThemeIndex = state.selectedThemeIndex,
		colorCycleEnabled = state.colorCycleEnabled,
		windowFadeValue = state.windowFadeValue
	}
end

local function formatSnapshotText(snap)
	if not snap then
		return "ยังไม่มีข้อมูลที่บันทึกไว้\nกดปุ่ม [📓บันทึกค่า] เพื่อจำค่าฟีเจอร์และตำแหน่งโลโก้ได้เลย"
	end
	local jx = math.round(jumpFloatBtn.AbsolutePosition.X)
	local jy = math.round(jumpFloatBtn.AbsolutePosition.Y)
	local bx = math.round(bounceFloatBtn.AbsolutePosition.X)
	local by = math.round(bounceFloatBtn.AbsolutePosition.Y)
	if snap.jumpPos then
		jx = math.round(snap.jumpPos[2] or jx)
		jy = math.round(snap.jumpPos[4] or jy)
	end
	if snap.bouncePos then
		bx = math.round(snap.bouncePos[2] or bx)
		by = math.round(snap.bouncePos[4] or by)
	end
	return table.concat({
		"🕒 บันทึกเมื่อ: " .. tostring(snap.savedAt),
		"🏃 วิ่ง: " .. (snap.runEnabled and "ON" or "OFF") .. " | ความเร็ว: " .. tostring(snap.runSpeedVal),
		"🦘 กระโดด: " .. (snap.infJumpEnabled and "ON" or "OFF") .. " | สูง: " .. tostring(snap.infJumpHeight) .. " | ขนาด: " .. tostring(snap.jumpBtnSize) .. " | ล็อก: " .. (snap.jumpBtnLocked and "ON" or "OFF"),
		"💥 เด้ง: โชว์=" .. (snap.bouncePanelShown and "ON" or "OFF") .. " | สถานะ=" .. (snap.bounceActive and "ON" or "OFF") .. " | สูง: " .. tostring(snap.bounceHeight) .. " | ขนาด: " .. tostring(snap.bounceLogoSize) .. " | แม่นยำ: " .. tostring(snap.bounceAccuracy),
		"📍 ตำแหน่งโลโก้: กระโดด(" .. tostring(jx) .. ", " .. tostring(jy) .. ") | เด้ง(" .. tostring(bx) .. ", " .. tostring(by) .. ")",
		"🧿 ESP ผู้เล่น: " .. (snap.espPlayersEnabled and "ON" or "OFF") .. " | บอท: " .. (snap.espDangerEnabled and "ON" or "OFF") .. " | แสง: " .. (snap.fullbrightEnabled and "ON" or "OFF"),
		"🎨 ธีมหมู่: " .. tostring(snap.selectedThemeIndex) .. " | วนสี: " .. (snap.colorCycleEnabled and "ON" or "OFF") .. " | จาง: " .. tostring(snap.windowFadeValue)
	}, "\n")
end

local savedModal = Instance.new("Frame", screenGui)
savedModal.Name = "SavedConfigModal"
savedModal.Size = UDim2.new(0, 360, 0, 236)
savedModal.AnchorPoint = Vector2.new(0.5, 0.5)
savedModal.Position = UDim2.new(0.5, 0, 0.5, 0)
savedModal.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
savedModal.BackgroundTransparency = 0.06
savedModal.Visible = false
savedModal.Active = true
savedModal.Draggable = true
savedModal.ClipsDescendants = true
savedModal.ZIndex = 9940
applyRoundedCocktailFrame(savedModal, 16, 1.8, 30, function() return false end)

local savedModalTitle = Instance.new("TextLabel", savedModal)
savedModalTitle.Size = UDim2.new(1, -24, 0, 28)
savedModalTitle.Position = UDim2.new(0, 12, 0, 8)
savedModalTitle.BackgroundTransparency = 1
savedModalTitle.Text = "📓 รายการค่าที่บันทึกไว้"
savedModalTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
savedModalTitle.Font = Enum.Font.GothamBold
savedModalTitle.TextSize = 14
savedModalTitle.TextXAlignment = Enum.TextXAlignment.Left
savedModalTitle.ZIndex = 9950

local savedDetailBox = Instance.new("TextLabel", savedModal)
savedDetailBox.Size = UDim2.new(1, -24, 1, -86)
savedDetailBox.Position = UDim2.new(0, 12, 0, 38)
savedDetailBox.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
savedDetailBox.BackgroundTransparency = 0.2
savedDetailBox.Text = formatSnapshotText(nil)
savedDetailBox.TextColor3 = Color3.fromRGB(225, 238, 255)
savedDetailBox.Font = Enum.Font.Gotham
savedDetailBox.TextSize = 11
savedDetailBox.TextWrapped = true
savedDetailBox.TextXAlignment = Enum.TextXAlignment.Left
savedDetailBox.TextYAlignment = Enum.TextYAlignment.Top
savedDetailBox.ZIndex = 9950
Instance.new("UICorner", savedDetailBox).CornerRadius = UDim.new(0, 10)

local applySavedBtn = Instance.new("TextButton", savedModal)
applySavedBtn.Size = UDim2.new(0.55, -14, 0, 34)
applySavedBtn.Position = UDim2.new(0, 12, 1, -42)
applySavedBtn.BackgroundColor3 = Color3.fromRGB(35, 155, 95)
applySavedBtn.Text = "✅ กดใช้ค่าที่บันทึกไว้"
applySavedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applySavedBtn.Font = Enum.Font.GothamBold
applySavedBtn.TextSize = 12
applySavedBtn.ZIndex = 9950
Instance.new("UICorner", applySavedBtn).CornerRadius = UDim.new(0, 10)

local closeSavedBtn = Instance.new("TextButton", savedModal)
closeSavedBtn.Size = UDim2.new(0.45, -14, 0, 34)
closeSavedBtn.Position = UDim2.new(0.55, 2, 1, -42)
closeSavedBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 72)
closeSavedBtn.Text = "ปิดหน้าต่าง"
closeSavedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeSavedBtn.Font = Enum.Font.GothamBold
closeSavedBtn.TextSize = 12
closeSavedBtn.ZIndex = 9950
Instance.new("UICorner", closeSavedBtn).CornerRadius = UDim.new(0, 10)

local function applySavedSnapshot(snap)
	if not snap then return end
	runSpeedControl.setValue(snap.runSpeedVal)
	runToggle.setState(snap.runEnabled, true)

	jumpSizeControl.setValue(snap.jumpBtnSize)
	jumpHeightControl.setValue(snap.infJumpHeight)
	infJumpToggle.setState(snap.infJumpEnabled, true)
	lockJumpToggle.setState(snap.jumpBtnLocked, true)

	bounceHeightControl.setValue(snap.bounceHeight)
	bounceSizeControl.setValue(snap.bounceLogoSize)
	bounceAccuracyControl.setValue(snap.bounceAccuracy)
	bounceShowToggle.setState(snap.bouncePanelShown, false)
	bounceFloatBtn.Visible = snap.bouncePanelShown
	setBounceActiveState(snap.bounceActive, true)

	if snap.jumpPos then
		jumpFloatBtn.Position = UDim2.new(snap.jumpPos[1], snap.jumpPos[2], snap.jumpPos[3], snap.jumpPos[4])
	end
	if snap.bouncePos then
		bounceFloatBtn.Position = UDim2.new(snap.bouncePos[1], snap.bouncePos[2], snap.bouncePos[3], snap.bouncePos[4])
	end

	espPlayersToggle.setState(snap.espPlayersEnabled, true)
	espDangerToggle.setState(snap.espDangerEnabled, true)
	fullbrightToggle.setState(snap.fullbrightEnabled, true)

	windowFadeControl.setValue(snap.windowFadeValue)
	selectColorPreset(snap.selectedThemeIndex or 1, false)
	state.colorCycleEnabled = snap.colorCycleEnabled or false
	if cycleToggleRef then
		cycleToggleRef.setState(state.colorCycleEnabled, false)
	end
end

saveConfigBtn.MouseButton1Click:Connect(function()
	savedSnapshot = captureCurrentSnapshot()
	savedDetailBox.Text = formatSnapshotText(savedSnapshot)
	saveConfigBtn.Text = "📓บันทึกแล้ว!"
	task.delay(1.1, function()
		if saveConfigBtn and saveConfigBtn.Parent then
			saveConfigBtn.Text = "📓บันทึกค่า"
		end
	end)
end)

viewSavedBtn.MouseButton1Click:Connect(function()
	savedDetailBox.Text = formatSnapshotText(savedSnapshot)
	savedModal.Visible = true
end)

applySavedBtn.MouseButton1Click:Connect(function()
	if savedSnapshot then
		applySavedSnapshot(savedSnapshot)
		savedModal.Visible = false
	end
end)

closeSavedBtn.MouseButton1Click:Connect(function()
	savedModal.Visible = false
end)

local function switchTab(tabName)
	currentTab = tabName
	playerPage.Visible = (tabName == "player")
	espPage.Visible = (tabName == "ESP")
	settingsPage.Visible = (tabName == "Settings")
	applyColorsDirectly(currentPrimaryColor, currentSecondaryColor)
end

playerTabBtn.MouseButton1Click:Connect(function() switchTab("player") end)
espTabBtn.MouseButton1Click:Connect(function() switchTab("ESP") end)
settingsTabBtn.MouseButton1Click:Connect(function() switchTab("Settings") end)

resetBtn.MouseButton1Click:Connect(function()
	runToggle.setState(false, true)
	runSpeedControl.setValue(50)
	jumpSizeControl.setValue(58)
	jumpHeightControl.setValue(65)
	bounceHeightControl.setValue(95)
	bounceSizeControl.setValue(64)
	bounceAccuracyControl.setValue(150)
	windowFadeControl.setValue(25)
	infJumpToggle.setState(false, true)
	lockJumpToggle.setState(false, true)
	bounceShowToggle.setState(false, true)
	setBounceActiveState(false, true)
	espPlayersToggle.setState(false, true)
	espDangerToggle.setState(false, true)
	fullbrightToggle.setState(false, true)
	cycleToggleRef.setState(false, false)
	jumpFloatBtn.Position = UDim2.new(1, -24, 0.65, 0)
	bounceFloatBtn.Position = UDim2.new(0, 20, 0.68, 0)
	selectColorPreset(1, false)
	switchTab(currentTab)
end)

selectColorPreset(1, false)
applyWindowFade(state.windowFadeValue)
switchTab("player")

local isOpen = true
local animToken = 0

local function pulseLogo()
	local shrink = TweenService:Create(
		logoScale,
		TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Scale = 0.88 }
	)
	shrink:Play()
	shrink.Completed:Once(function()
		TweenService:Create(
			logoScale,
			TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
	end)
end

local function setMenuOpen(openState)
	if isOpen == openState then return end
	isOpen = openState
	animToken += 1
	local cur = animToken
	pulseLogo()

	if isOpen then
		mainFrame.Visible = true
		mainFrame.Position = UDim2.new(0.5, 0, 0.36, 0)
		frameScale.Scale = 0.72
		TweenService:Create(frameScale, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
	else
		TweenService:Create(frameScale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.76 }):Play()
		local mv = TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0.38, 0) })
		mv:Play()
		mv.Completed:Once(function()
			if animToken == cur and not isOpen then
				mainFrame.Visible = false
				frameScale.Scale = 1
				mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			end
		end)
	end
end

topLogoBtn.MouseButton1Click:Connect(function() setMenuOpen(not isOpen) end)

local confirmModal = Instance.new("Frame", screenGui)
confirmModal.Size = UDim2.new(0, 260, 0, 126)
confirmModal.AnchorPoint = Vector2.new(0.5, 0.5)
confirmModal.Position = UDim2.new(0.5, 0, 0.5, 0)
confirmModal.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
confirmModal.BackgroundTransparency = 0.05
confirmModal.Visible = false
confirmModal.Active = true
confirmModal.ClipsDescendants = true
confirmModal.ZIndex = 9950
Instance.new("UICorner", confirmModal).CornerRadius = UDim.new(0, 16)
local confirmStroke = Instance.new("UIStroke", confirmModal)
confirmStroke.Color = Color3.fromRGB(220, 75, 95)
confirmStroke.Thickness = 1.6
confirmStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
confirmStroke.LineJoinMode = Enum.LineJoinMode.Round

local confirmTitle = Instance.new("TextLabel", confirmModal)
confirmTitle.Size = UDim2.new(1, -20, 0, 48)
confirmTitle.Position = UDim2.new(0, 10, 0, 12)
confirmTitle.BackgroundTransparency = 1
confirmTitle.Text = "นายจะปิดจริงหรอเพื่อน"
confirmTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
confirmTitle.Font = Enum.Font.GothamBold
confirmTitle.TextSize = 15
confirmTitle.TextWrapped = true
confirmTitle.ZIndex = 9960

local yesBtn = Instance.new("TextButton", confirmModal)
yesBtn.Size = UDim2.new(0.5, -16, 0, 36)
yesBtn.Position = UDim2.new(0, 12, 1, -48)
yesBtn.BackgroundColor3 = Color3.fromRGB(205, 60, 75)
yesBtn.Text = "ใช่"
yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
yesBtn.Font = Enum.Font.GothamBold
yesBtn.TextSize = 14
yesBtn.ZIndex = 9960
Instance.new("UICorner", yesBtn).CornerRadius = UDim.new(0, 10)

local noBtn = Instance.new("TextButton", confirmModal)
noBtn.Size = UDim2.new(0.5, -16, 0, 36)
noBtn.Position = UDim2.new(0.5, 4, 1, -48)
noBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 72)
noBtn.Text = "ไม่"
noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
noBtn.Font = Enum.Font.GothamBold
noBtn.TextSize = 14
noBtn.ZIndex = 9960
Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 10)

closeBtn.MouseButton1Click:Connect(function() confirmModal.Visible = true end)
yesBtn.MouseButton1Click:Connect(function()
	clearBounceConnections()
	clearPlayerEsp()
	clearDangerEsp()
	setFullbrightEnabled(false)
	if espFolder then espFolder:Destroy() end
	screenGui:Destroy()
end)
noBtn.MouseButton1Click:Connect(function() confirmModal.Visible = false end)
