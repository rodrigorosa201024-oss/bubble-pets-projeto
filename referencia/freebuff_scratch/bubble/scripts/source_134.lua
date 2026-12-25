émio de uma bolha (pet, moedas, bolhinhas douradas)
local function grantReward(player, prize)
	if prize.petName then
		local ok, result, rarity = PlayerData.addPet(player, prize.petName)
		if ok then
			rewardEvent:FireClient(player, true, prize.petName, prize.rarityName)
		elseif result == "inventory full" then
			-- aba cheia: o pet fica pendente e o jogador escolhe o que fazer
			openSwap(player, prize.petName, rarity or prize.rarityName)
		else
			rewardEvent:FireClient(player, false, result, rarity)
		end
	else
		local coins = prize.coins or BlowConfig.BASE_COINS
		PlayerData.addCoins(player, coins)
		coinEvent:FireClient(player, coins)
	end

	if prize.tier > 0 then
		grantCoinBubbles(player, prize.tier)
	end
end

-- 1) premir: sorteio antecipado + sess