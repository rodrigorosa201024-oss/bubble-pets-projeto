🪙" .. swapNewPrice end,
	function() return C.Orange end,
	function()
		resolveSwapEvent:FireServer("sell")
	end
)

local function getSelectedPet(owned)
	if not selectedId then return nil end
	for _, pet in ipairs(owned) do
		if pet.id == selectedId then return pet end
	end
	return nil
end

local function updateBubbleStates()
	local equippedId = player:GetAttribute("EquippedPetId")
	for _, b in ipairs(bubbles) do
		b.ring.Visible = (b.id == selectedId)
		b.badge.Visible = (b.id == equippedId)
	end
end

-- ===== Cart