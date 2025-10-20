-- HUD.client.lua
-- Vida: corações vermelhos | Mana: bolha azul (nível de água) | Stamina: barra vertical amarela

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.Parent = PlayerGui

local colors = {
	text = Color3.fromRGB(255, 255, 255),
	emptyHeart = Color3.fromRGB(80, 80, 80),
	heart = Color3.fromRGB(220, 70, 70),
	magicWaterTop = Color3.fromRGB(120, 190, 255),
	magicWaterBottom = Color3.fromRGB(60, 160, 240),
	magicBubble = Color3.fromRGB(230, 240, 255),
	stamina = Color3.fromRGB(255, 210, 60),
	frame = Color3.fromRGB(32, 32, 32),
}

-- Layout superior esquerdo
local topLeft = Instance.new("Frame")
topLeft.Name = "TopLeft"
topLeft.BackgroundTransparency = 1
topLeft.Size = UDim2.new(0, 280, 0, 120)
topLeft.Position = UDim2.new(0, 20, 0, 20)
topLeft.Parent = screenGui
local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingTop = UDim.new(0, 4)
uiPadding.PaddingLeft = UDim.new(0, 4)
uiPadding.Parent = topLeft

local uiScale = Instance.new("UIScale")
uiScale.Parent = screenGui

local function applyScale()
	local camera = workspace.CurrentCamera or workspace:WaitForChild("CurrentCamera")
	local height = camera.ViewportSize.Y
	local scale = math.clamp(height / 1080, 0.85, 1.15)
	uiScale.Scale = scale
end

applyScale()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyScale)
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
end

-- Corações (vida)
local heartsContainer = Instance.new("Frame")
heartsContainer.Name = "Hearts"
heartsContainer.BackgroundTransparency = 1
heartsContainer.Size = UDim2.new(0, 220, 0, 28)
heartsContainer.Position = UDim2.new(0, 0, 0, 0)
heartsContainer.Parent = topLeft

local hearts = {}
local HEART_SIZE = 24

local function createHeart()
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(0, HEART_SIZE, 0, HEART_SIZE)
	holder.ClipsDescendants = true

	local empty = Instance.new("TextLabel")
	empty.BackgroundTransparency = 1
	empty.Size = UDim2.new(1, 0, 1, 0)
	empty.Text = "♥"
	empty.TextColor3 = colors.emptyHeart
	empty.TextScaled = true
	empty.Font = Enum.Font.SourceSansBold
	empty.TextStrokeTransparency = 0
	empty.TextStrokeColor3 = Color3.fromRGB(40, 40, 40)
	empty.Parent = holder
	-- sombra discreta para efeito de "gema"
	local shadow = empty:Clone()
	shadow.TextColor3 = Color3.fromRGB(30, 30, 30)
	shadow.TextTransparency = 0.4
	shadow.Position = UDim2.new(0, 1, 0, 1)
	shadow.ZIndex = 0
	shadow.Parent = holder
	empty.ZIndex = 1

	local mask = Instance.new("Frame")
	mask.Name = "FillMask"
	mask.BackgroundTransparency = 1
	mask.Size = UDim2.new(0, 0, 1, 0)
	mask.ZIndex = 2
	mask.Parent = holder

	local full = Instance.new("TextLabel")
	full.BackgroundTransparency = 1
	full.Size = UDim2.new(1, 0, 1, 0)
	full.Text = "♥"
	full.TextColor3 = colors.heart
	full.TextScaled = true
	full.Font = Enum.Font.SourceSansBold
	full.TextStrokeTransparency = 0
	full.TextStrokeColor3 = Color3.fromRGB(40, 40, 40)
	full.ZIndex = 3
	local fullGrad = Instance.new("UIGradient")
	fullGrad.Color = ColorSequence.new(Color3.fromRGB(255, 120, 120), Color3.fromRGB(200, 40, 40))
	fullGrad.Rotation = 90
	fullGrad.Parent = full
	full.Parent = mask
	local shine = Instance.new("Frame")
	shine.Name = "Shine"
	shine.BackgroundTransparency = 1
	shine.Size = UDim2.new(0, HEART_SIZE/2, 1, 0)
	shine.Position = UDim2.new(0, -HEART_SIZE, 0, 0)
	shine.Rotation = -25
	shine.ZIndex = 4
	shine.Parent = holder
	local sg = Instance.new("UIGradient")
	sg.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
	sg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.5, 0.95),
		NumberSequenceKeypoint.new(1, 1)
	})
	sg.Parent = shine

	return holder
end

local function ensureHeartCount(count)
	local current = #hearts
	if current < count then
		for _ = current + 1, count do
			local heart = createHeart()
			heart.Position = UDim2.new(0, (#hearts) * (HEART_SIZE + 4), 0, 0)
			heart.Parent = heartsContainer
			table.insert(hearts, heart)
		end
	elseif current > count then
		for i = current, count + 1, -1 do
			hearts[i]:Destroy()
			hearts[i] = nil
		end
	end
end

local function setHeartFill(heart, frac)
	frac = math.clamp(frac, 0, 1)
	local width = math.floor(HEART_SIZE * frac)
	local mask = heart:FindFirstChild("FillMask")
	if mask then
		mask.Size = UDim2.new(0, width, 1, 0)
	end
end

local function updateHearts()
	local maxUnits = LocalPlayer:GetAttribute("MaxHeartUnits") or 0 -- 2 unidades por coração
	local units = LocalPlayer:GetAttribute("HeartUnits") or 0
	local totalHearts = math.ceil(maxUnits / 2)
	ensureHeartCount(totalHearts)
	for i = 1, totalHearts do
		local startUnit = (i - 1) * 2
		local fillUnits = math.clamp(units - startUnit, 0, 2)
		local frac = fillUnits / 2
		setHeartFill(hearts[i], frac)
	end
end

-- Bolha de Mana (água)
local bubble = Instance.new("Frame")
bubble.Name = "ManaBubble"
bubble.Size = UDim2.new(0, 48, 0, 48)
bubble.Position = UDim2.new(0, 0, 0, 36)
bubble.BackgroundColor3 = colors.magicBubble
bubble.Parent = topLeft
bubble.ClipsDescendants = true
local bubbleCorner = Instance.new("UICorner")
bubbleCorner.CornerRadius = UDim.new(0, 24)
bubbleCorner.Parent = bubble
local bubbleStroke = Instance.new("UIStroke")
bubbleStroke.Thickness = 2
bubbleStroke.Color = Color3.fromRGB(200, 220, 255)
bubbleStroke.Parent = bubble

local water = Instance.new("Frame")
water.Name = "Water"
water.BackgroundColor3 = colors.magicWaterBottom
water.AnchorPoint = Vector2.new(0, 1)
water.Position = UDim2.new(0, 0, 1, 0)
water.Size = UDim2.new(1, 0, 0, 0)
water.Parent = bubble
local waterGrad = Instance.new("UIGradient")
waterGrad.Color = ColorSequence.new(colors.magicWaterTop, colors.magicWaterBottom)
waterGrad.Rotation = 90
waterGrad.Parent = water
local waterCorner = Instance.new("UICorner")
waterCorner.CornerRadius = UDim.new(0, 24)
waterCorner.Parent = water
local gloss = Instance.new("Frame")
gloss.BackgroundTransparency = 1
gloss.Size = UDim2.new(1, 0, 1, 0)
gloss.Parent = bubble
local glossGrad = Instance.new("UIGradient")
glossGrad.Color = ColorSequence.new(Color3.fromRGB(255,255,255), Color3.fromRGB(255,255,255))
glossGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.5),
    NumberSequenceKeypoint.new(0.3, 0.7),
    NumberSequenceKeypoint.new(0.6, 1),
    NumberSequenceKeypoint.new(1, 1)
})
glossGrad.Rotation = 90
glossGrad.Parent = gloss

local function updateMP()
	local maxMagic = LocalPlayer:GetAttribute("MaxMagic") or 0
	local magic = LocalPlayer:GetAttribute("Magic") or 0
	local percent = 0
	if maxMagic > 0 then
		percent = math.clamp(magic / maxMagic, 0, 1)
	end
	water.Size = UDim2.new(1, 0, percent, 0)
end

-- Stamina (barra vertical)
local staminaFrame = Instance.new("Frame")
staminaFrame.Name = "Stamina"
staminaFrame.Size = UDim2.new(0, 16, 0, 70)
staminaFrame.Position = UDim2.new(0, 60, 0, 32)
staminaFrame.BackgroundColor3 = colors.frame
staminaFrame.Parent = topLeft
local staminaStroke = Instance.new("UIStroke")
staminaStroke.Thickness = 2
staminaStroke.Color = Color3.fromRGB(255, 225, 100)
staminaStroke.Parent = staminaFrame

local staminaFill = Instance.new("Frame")
staminaFill.Name = "Fill"
staminaFill.BackgroundColor3 = colors.stamina
staminaFill.AnchorPoint = Vector2.new(0, 1)
staminaFill.Position = UDim2.new(0, 0, 1, 0)
staminaFill.Size = UDim2.new(1, 0, 0, 0)
staminaFill.Parent = staminaFrame

local function updateStamina()
	local maxSta = LocalPlayer:GetAttribute("MaxStamina") or 0
	local sta = LocalPlayer:GetAttribute("Stamina") or 0
	local percent = 0
	if maxSta > 0 then
		percent = math.clamp(sta / maxSta, 0, 1)
	end
	staminaFill.Size = UDim2.new(1, 0, percent, 0)
end

-- Conexões
LocalPlayer:GetAttributeChangedSignal("HeartUnits"):Connect(updateHearts)
LocalPlayer:GetAttributeChangedSignal("MaxHeartUnits"):Connect(updateHearts)
LocalPlayer:GetAttributeChangedSignal("Magic"):Connect(updateMP)
LocalPlayer:GetAttributeChangedSignal("MaxMagic"):Connect(updateMP)
LocalPlayer:GetAttributeChangedSignal("Stamina"):Connect(updateStamina)
LocalPlayer:GetAttributeChangedSignal("MaxStamina"):Connect(updateStamina)

-- Inicializar
updateHearts()
updateMP()
updateStamina()
local bubbleAspect = Instance.new("UIAspectRatioConstraint")
bubbleAspect.AspectRatio = 1
bubbleAspect.Parent = bubble
staminaCorner = Instance.new("UICorner")
staminaCorner.CornerRadius = UDim.new(0, 3)
staminaCorner.Parent = staminaFrame
staminaFillCorner = Instance.new("UICorner")
staminaFillCorner.CornerRadius = UDim.new(0, 3)
staminaFillCorner.Parent = staminaFill
sfGrad = Instance.new("UIGradient")
sfGrad.Color = ColorSequence.new(Color3.fromRGB(255, 230, 90), colors.stamina)
sfGrad.Rotation = 90
sfGrad.Parent = staminaFill

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local function pulseHearts()
    for _, heart in ipairs(hearts) do
        local s = heart:FindFirstChild("Shine")
        if s then
            s.Position = UDim2.new(0, -HEART_SIZE, 0, 0)
            local tween = TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = UDim2.new(0, HEART_SIZE, 0, 0)})
            tween:Play()
        end
    end
end

task.spawn(function()
    while true do
        pulseHearts()
        task.wait(3)
    end
end)
local wave = Instance.new("Frame")
wave.Name = "WaveTop"
wave.BackgroundTransparency = 1
wave.Size = UDim2.new(1, 0, 0, 12)
wave.AnchorPoint = Vector2.new(0, 1)
wave.Position = UDim2.new(0, 0, 1, 0)
wave.Parent = water
local waveCorner = Instance.new("UICorner")
waveCorner.CornerRadius = UDim.new(0, 24)
waveCorner.Parent = wave
local waveGrad = Instance.new("UIGradient")
waveGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
waveGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.6),
    NumberSequenceKeypoint.new(1, 1)
})
waveGrad.Parent = wave
local sloshT = 0
RunService.RenderStepped:Connect(function(dt)
    sloshT += dt
    if wave then
        wave.Position = UDim2.new(0, math.floor(math.sin(sloshT * 3) * 4), 1, 0)
    end
end)