-- HUD.client.lua
-- Vida: corações vermelhos | Mana: bolha azul (nível de água) | Stamina: barra vertical amarela

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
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
	empty.Parent = holder

	local mask = Instance.new("Frame")
	mask.Name = "FillMask"
	mask.BackgroundTransparency = 1
	mask.Size = UDim2.new(0, 0, 1, 0)
	mask.Parent = holder

	local full = Instance.new("TextLabel")
	full.BackgroundTransparency = 1
	full.Size = UDim2.new(1, 0, 1, 0)
	full.Text = "♥"
	full.TextColor3 = colors.heart
	full.TextScaled = true
	full.Font = Enum.Font.SourceSansBold
	full.Parent = mask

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
staminaFrame.Size = UDim2.new(0, 12, 0, 60)
staminaFrame.Position = UDim2.new(0, 60, 0, 36)
staminaFrame.BackgroundColor3 = colors.frame
staminaFrame.Parent = topLeft
local staminaStroke = Instance.new("UIStroke")
staminaStroke.Thickness = 2
staminaStroke.Color = Color3.fromRGB(240, 200, 40)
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