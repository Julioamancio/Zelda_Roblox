-- Stats.server.lua
-- Inicializa atributos para HUD (corações, mana, stamina) sem simulação automática

local Players = game:GetService("Players")

local DEFAULTS = {
	MaxHeartUnits = 10, -- 5 corações (2 unidades por coração)
	HeartUnits = 10,
	MaxMagic = 100,
	Magic = 100,
	MaxStamina = 100,
	Stamina = 100,
	Rupees = 12,
}

local function initPlayerAttributes(player)
	for key, value in pairs(DEFAULTS) do
		if player:GetAttribute(key) == nil then
			player:SetAttribute(key, value)
		end
	end
end

local function startSim(player)
	spawn(function()
		local dir = -1
		local t = 0
		while player.Parent do
			t = t + 0.2
			local maxMagic = player:GetAttribute("MaxMagic") or 100
			local magic = math.floor(maxMagic * (0.5 + 0.5 * math.sin(t/2)))
			player:SetAttribute("Magic", magic)

			local maxHU = player:GetAttribute("MaxHeartUnits") or 10
			local hu = (player:GetAttribute("HeartUnits") or maxHU) + dir
			if hu <= 0 then dir = 1 elseif hu >= maxHU then dir = -1 end
			player:SetAttribute("HeartUnits", math.clamp(hu, 0, maxHU))

			local maxSta = player:GetAttribute("MaxStamina") or 100
			local sta = (player:GetAttribute("Stamina") or maxSta) - 3
			if sta <= 0 then sta = maxSta end
			player:SetAttribute("Stamina", math.clamp(sta, 0, maxSta))

			wait(0.2)
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	initPlayerAttributes(player)
	startSim(player)
end)

-- Inicializa jogadores presentes
for _, player in ipairs(Players:GetPlayers()) do
	initPlayerAttributes(player)
	startSim(player)
end