ões =====
render()
player:GetAttributeChangedSignal("OwnedPets"):Connect(render)
player:GetAttributeChangedSignal("PendingPet"):Connect(applyPending)
player:GetAttributeChangedSignal("EquippedPetId"):Connect(function()
	updateBubbleStates()
	refreshCard()
end)
if readPending() then
	applyPending()
end

local function refreshCoins()
	coinLabel.Text = "