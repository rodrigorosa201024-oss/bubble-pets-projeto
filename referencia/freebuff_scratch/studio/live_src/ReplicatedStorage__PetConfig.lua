local PetConfig = {}

-- chance = pesos (somam 100). sell = moedas que dá o quick sell.
PetConfig.Rarities = {
	{ name = "Common",    chance = 75, sell = 10,   color = Color3.fromRGB(245, 218, 166) },
	{ name = "Uncommon",  chance = 10, sell = 25,   color = Color3.fromRGB(62, 218, 126) },
	{ name = "Rare",      chance = 6,  sell = 75,   color = Color3.fromRGB(48, 132, 255) },
	{ name = "Epic",      chance = 5,  sell = 250,  color = Color3.fromRGB(190, 64, 255) },
	{ name = "Legendary", chance = 3,  sell = 1000, color = Color3.fromRGB(255, 145, 18) },
	{ name = "Mythic",    chance = 1,  sell = 5000, color = Color3.fromRGB(255, 42, 91) },
}

-- Nome do modelo em PetModels -> raridade. Uma linha por cada pet novo.
PetConfig.Pets = {
	["Bubble Cat"] = "Common",
	["Bubble Duck"] = "Common",
	["Bubble Bunny"] = "Common",
	["Bubble Fox"] = "Uncommon",
	["Bubble Owl"] = "Uncommon",
	["Bubble Panda"] = "Rare",
	["Bubble Bear"] = "Rare",
	["Bubble Wolf"] = "Rare",
	["Bubble Tiger"] = "Epic",
	["Bubble Griffin"] = "Epic",
	["Bubble Dragon"] = "Legendary",
	["Bubble Phoenix"] = "Legendary",
	["Bubble Unicorn"] = "Legendary",
	["Bubble Cosmic Dragon"] = "Mythic",
	["Bubble Golden Dragon"] = "Mythic",
	["Bubble Hydra"] = "Mythic",
}

function PetConfig.getRarity(petName)
	return PetConfig.Pets[petName]
end

function PetConfig.getRarityInfo(rarityName)
	for _, r in ipairs(PetConfig.Rarities) do
		if r.name == rarityName then
			return r
		end
	end
	return nil
end

function PetConfig.getSellPrice(petName)
	local info = PetConfig.getRarityInfo(PetConfig.getRarity(petName))
	return info and info.sell or nil
end

return PetConfig