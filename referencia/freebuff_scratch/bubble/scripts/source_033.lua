🪙" .. getSellPrice(pet.name) .. " and keep " .. pending.name
	else
		swapInfo.Text = "Your " .. pending.rarity .. " tab is full! Tap a pet above to replace it."
	end

	resetReplace()
	resetSellNew()
	showSwapCard()
end

local function refreshCard()
	local pet = getSelectedPet(getOwnedPets())
	if selectedId and not pet then
		selectedId = nil
		updateBubbleStates()
	end

	if pending then
		-- modo troca: o cart