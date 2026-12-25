º sopro
	local since = blowsSincePet[player]
	if since == nil then since = BlowConfig.PET_PITY - 3 end

	local wantsPet = (since + 1 >= BlowConfig.PET_PITY) or (rng:NextNumber() < BlowConfig.PET_CHANCE)
	local petName, rarityName
	if wantsPet then
		petName, rarityName = rollPet(BlowConfig.rarityBonus(s.count))
	end
	blowsSincePet[player] = petName and 0 or (since + 1)

	-- aspeto da bolha: a cor da raridade se for pet; branca se for s