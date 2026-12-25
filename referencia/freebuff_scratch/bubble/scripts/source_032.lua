ão de troca =====
local function setSlotPet(slot, template)
	if slot.view then
		slot.view.vf:Destroy()
		slot.view = nil
	end
	if template then
		slot.view = buildViewport(slot.frame, template, 0.8, 3)
	end
	slot.question.Visible = (slot.view == nil)
end

local function showSwapCard()
	if not swapCard.Visible then
		swapCard.Visible = true
		swapScale.Scale = 0.8
	end
	TweenService:Create(swapScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function hideSwapCard()
	swapCard.Visible = false
	setSlotPet(slotNew, nil)
	slotNew.petName = nil
	setSlotPet(slotOld, nil)
	slotOld.petName = nil
end

local function refreshSwapCard(pet)
	if not pending then return end

	local info = PetConfig.getRarityInfo(pending.rarity)
	swapStroke.Color = info and info.color or C.Aqua

	-- pet novo
	if slotNew.petName ~= pending.name then
		setSlotPet(slotNew, petModelsFolder:FindFirstChild(pending.name))
		slotNew.petName = pending.name
	end

	-- pet que sai
	if pet then
		if slotOld.petName ~= pet.name then
			setSlotPet(slotOld, petModelsFolder:FindFirstChild(pet.name))
			slotOld.petName = pet.name
		end
	elseif slotOld.petName ~= nil then
		setSlotPet(slotOld, nil)
		slotOld.petName = nil
	end

	swapNewPrice = getSellPrice(pending.name)
	swapHasSelection = (pet ~= nil)

	if pet then
		local equippedNote = (player:GetAttribute("EquippedPetId") == pet.id) and " (equipped!)" or ""
		swapInfo.Text = "Sell " .. pet.name .. equippedNote .. " for 