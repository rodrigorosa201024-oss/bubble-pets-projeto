ão deixa o jogador sem nada
				local newPrice = sellPriceOf(sw.petName)
				if newPrice > 0 then
					PlayerData.addCoins(player, newPrice)
					coinEvent:FireClient(player, newPrice)
				end
			end
			closeSwap(player)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(5)
		local now = os.clock()
		for player, sw in pairs(pendingSwap) do
			if now - sw.createdAt > BlowConfig.SWAP_TIMEOUT then
				local price = sellPriceOf(sw.petName)
				closeSwap(player)
				if price > 0 then
					PlayerData.addCoins(player, price)
					coinEvent:FireClient(player, price)
				end
			end
		end
	end
end)

-- ===== Sorteio de pets =====

-- bonus > 0 soma chance extra (+0.2% por cada 10 de streak) a TODAS as
-- raridades acima de Common; a chance de Common desce o equivalente
-- (o total continua a somar 100%).
local function pickRarityIndex(bonus)
	local weights = {}
	local added = 0
	for i, r in ipairs(PetConfig.Rarities) do
		local w = r.chance
		if i > 1 and bonus > 0 then
			w += bonus
			added += bonus
		end
		weights[i] = w
	end
	-- Common perde o que as outras raridades ganharam
	weights[1] = math.max(weights[1] - added, 0)

	local total = 0
	for _, w in ipairs(weights) do
		total += w
	end

	local roll = rng:NextNumber() * total
	local acc = 0
	for i, w in ipairs(weights) do
		acc += w
		if roll < acc then
			return i
		end
	end
	return 1
end

local function petsOfRarity(rarityName)
	local list = {}
	for petName, rarity in pairs(PetConfig.Pets) do
		if rarity == rarityName and petModelsFolder:FindFirstChild(petName) then
			table.insert(list, petName)
		end
	end
	return list
end

-- Se a raridade sorteada ainda n