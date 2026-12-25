ão tem modelos, desce; se nenhuma abaixo tem, sobe.
local function rollPet(bonus)
	local index = pickRarityIndex(bonus)
	local count = #PetConfig.Rarities

	local order = {}
	for i = index, 1, -1 do table.insert(order, i) end
	for i = index + 1, count do table.insert(order, i) end

	for _, i in ipairs(order) do
		local rarityName = PetConfig.Rarities[i].name
		local list = petsOfRarity(rarityName)
		if #list > 0 then
			return list[rng:NextInteger(1, #list)], rarityName
		end
	end
	return nil
end

-- ===== Streak (sopros de precis