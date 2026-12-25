ão normal fica escondido
		card.Visible = false
		refreshSwapCard(pet)
		return
	end

	if swapCard.Visible then
		hideSwapCard()
	end

	if not pet then
		hideCard()
		return
	end

	local rarityName = PetConfig.getRarity(pet.name)
	local ri = PetConfig.getRarityInfo(rarityName)
	local color = ri and ri.color or C.Aqua

	cardName.Text = pet.name
	cardStroke.Color = color
	UIStyle.recolor(chip, color)
	chipLabel.Text = rarityName or ""

	local equipped = player:GetAttribute("EquippedPetId") == pet.id
	UIStyle.setText(equipButton, equipped and "Unequip" or "Equip")
	UIStyle.recolor(equipButton, equipped and C.Coral or C.Mint)

	currentSellPrice = getSellPrice(pet.name)
	resetSell()

	showCard()
end

local function setSelected(id)
	selectedId = id
	updateBubbleStates()
	refreshCard()
end

arenaClick.MouseButton1Click:Connect(function()
	setSelected(nil)
end)
cardClose.MouseButton1Click:Connect(function()
	setSelected(nil)
end)

equipButton.MouseButton1Click:Connect(function()
	if not selectedId then return end
	if player:GetAttribute("EquippedPetId") == selectedId then
		unequipEvent:FireServer()
	else
		equipEvent:FireServer(selectedId)
	end
end)

-- ===== Bolhas =====
local function makeSparkle(parent, angle)
	local s = Instance.new("Frame")
	s.BackgroundTransparency = 1
	s.Size = UDim2.fromOffset(16, 16)
	s.AnchorPoint = Vector2.new(0.5, 0.5)
	s.Position = UDim2.fromScale(0.5 + 0.48 * math.cos(angle), 0.5 + 0.48 * math.sin(angle))
	s.ZIndex = 9
	s.Parent = parent
	for _, size in ipairs({ UDim2.new(1, 0, 0, 3), UDim2.new(0, 3, 1, 0) }) do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = size
		bar.BackgroundColor3 = WHITE
		bar.BorderSizePixel = 0
		bar.ZIndex = 9
		bar.Parent = s
		UIStyle.corner(bar, 2)
	end
	return s
end

local function createBubble(pet, template, rarityName)
	local ri = PetConfig.getRarityInfo(rarityName)
	local color = ri and ri.color or WHITE
	local fx = RARITY_FX[rarityName] or RARITY_FX.Common

	local holder = Instance.new("TextButton")
	holder.Name = "Bubble_" .. pet.id
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(BUBBLE, BUBBLE)
	holder.BackgroundTransparency = 1
	holder.Text = ""
	holder.AutoButtonColor = false
	holder.ZIndex = 5
	holder.Parent = arena

	-- brilho atr