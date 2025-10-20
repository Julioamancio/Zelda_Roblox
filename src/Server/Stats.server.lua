-- Stats.server.lua
-- Inicializa atributos e simula mudanças para validar HUD (corações, mana, stamina)

local Players = game:GetService("Players")

local DEFAULTS = {
	MaxHeartUnits = 10, -- 5 corações (2 unidades por coração)
	HeartUnits = 10,
	MaxMagic = 100,
	Magic = 80,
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

Players.PlayerAdded:Connect(function(player)
	initPlayerAttributes(player)

	-- Demonstração: simular mudanças periódicas (remover em produção)
	spawn(function()
		while player.Parent do
			-- Rupees sobe
			player:SetAttribute("Rupees", (player:GetAttribute("Rupees") or DEFAULTS.Rupees) + 1)

			-- Mana desce
			local magic = (player:GetAttribute("Magic") or DEFAULTS.Magic) - 1
			player:SetAttribute("Magic", math.max(0, magic))

			-- Vida desce devagar
			local hp = (player:GetAttribute("HeartUnits") or DEFAULTS.HeartUnits) - 1
			player:SetAttribute("HeartUnits", math.max(0, hp))

			-- Stamina oscila: gasta e regenera
			local sta = (player:GetAttribute("Stamina") or DEFAULTS.Stamina) - 2
			if sta <= 0 then
				sta = 100 -- recarrega para demonstrar a barra
			end
			player:SetAttribute("Stamina", math.clamp(sta, 0, player:GetAttribute("MaxStamina") or DEFAULTS.MaxStamina))

			wait(1)
		end
	end)
end)

-- Inicializa jogadores presentes
for _, player in ipairs(Players:GetPlayers()) do
	initPlayerAttributes(player)
end