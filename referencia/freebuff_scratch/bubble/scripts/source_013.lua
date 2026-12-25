ás da bolha (0 = sem brilho) | rimSpeed = velocidade do aro
local RARITY_FX = {
	Common    = { glow = 0,    sparkles = 0, rimSpeed = 20 },
	Uncommon  = { glow = 0,    sparkles = 0, rimSpeed = 30 },
	Rare      = { glow = 0.88, sparkles = 0, rimSpeed = 40 },
	Epic      = { glow = 0.82, sparkles = 2, rimSpeed = 55 },
	Legendary = { glow = 0.75, sparkles = 4, rimSpeed = 75 },
	Mythic    = { glow = 0.7,  sparkles = 5, rimSpeed = 100, rainbow = true },
}

-- ===== Helpers =====
local function getOwnedPets()
	local raw = player:GetAttribute("OwnedPets")
	if typeof(raw) ~= "string" then return {} end
	local ok, list = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(list) == "table" then
		return list
	end
	return {}
end

-- pet novo que espera decis