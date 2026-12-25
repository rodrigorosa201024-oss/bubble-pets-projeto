ó paga se o pet foi mesmo removido (evita pagar duas vezes)
	if PlayerData.removePet(player, petId) then
		PlayerData.addCoins(player, price)
	end
end)

-- ===== Troca de pet (aba cheia) =====

local function openSwap(player, petName, rarityName)
	pendingSwap[player] = { petName = petName, rarityName = rarityName, createdAt = os.clock() }
	player:SetAttribute("PendingPet", HttpService:JSONEncode({ name = petName, rarity = rarityName }))
end

local function closeSwap(player)
	pendingSwap[player] = nil
	player:SetAttribute("PendingPet", nil)
end

resolveSwapEvent.OnServerEvent:Connect(function(player, action, oldPetId)
	local sw = pendingSwap[player]
	if not sw then return end
	if not allowRequest(player) then return end

	if action == "sell" then
		-- vende o pet novo e fica tudo como estava
		local price = sellPriceOf(sw.petName)
		closeSwap(player)
		if price > 0 then
			PlayerData.addCoins(player, price)
			coinEvent:FireClient(player, price)
		end

	elseif action == "replace" then
		if typeof(oldPetId) ~= "string" then return end
		local old = PlayerData.getPet(player, oldPetId)
		if not old then return end
		if PetConfig.getRarity(old.name) ~= sw.rarityName then return end

		local oldPrice = sellPriceOf(old.name)
		if player:GetAttribute("EquippedPetId") == oldPetId then
			clearEquipped(player)
		end

		if PlayerData.removePet(player, oldPetId) then
			if oldPrice > 0 then
				PlayerData.addCoins(player, oldPrice)
				coinEvent:FireClient(player, oldPrice)
			end
			local ok = PlayerData.addPet(player, sw.petName)
			if ok then
				rewardEvent:FireClient(player, true, sw.petName, sw.rarityName)
			else
				-- n