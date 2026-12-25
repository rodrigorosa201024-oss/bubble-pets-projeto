íscas
	local sparkles = {}
	for i = 1, fx.sparkles do
		local angle = (i / fx.sparkles) * math.pi * 2 + rng:NextNumber(0, 1)
		table.insert(sparkles, { frame = makeSparkle(holder, angle), phase = rng:NextNumber(0, math.pi * 2) })
	end

	states[pet.id] = states[pet.id] or { phase = rng:NextNumber(0, math.pi * 2) }

	holder.MouseButton1Click:Connect(function()
		if selectedId == pet.id then
			setSelected(nil)
		else
			setSelected(pet.id)
		end
	end)

	return {
		id = pet.id,
		holder = holder,
		ring = ring,
		badge = badge,
		glow = glow,
		glowBase = fx.glow,
		rimGradient = rimGradient,
		rimSpeed = fx.rimSpeed,
		rimPhase = rng:NextNumber(0, 360),
		sparkles = sparkles,
		view = view,
		state = states[pet.id],
	}
end

-- ===== Abas =====
local function updateTabs(counts)
	for i, t in ipairs(tabButtons) do
		local r = RARITIES[i]
		local n = counts[r.name] or 0
		t.label.Text = r.name .. "\n" .. n .. "/" .. PER_TAB
		local active = (i == currentTab)
		UIStyle.recolor(t.button, active and r.color or UIStyle.darken(r.color, 0.55))
		t.stroke.Thickness = active and 4 or 2
		t.stroke.Transparency = active and 0 or 0.35
		t.button.Position = UDim2.new((i - 1) / #RARITIES, 2, 0, active and -2 or 3)
	end
end

local function render()
	for _, b in ipairs(bubbles) do
		b.holder:Destroy()
	end
	table.clear(bubbles)

	local owned = getOwnedPets()
	local counts = {}
	local currentRarity = RARITIES[currentTab].name
	local ownedIds = {}

	for _, pet in ipairs(owned) do
		ownedIds[pet.id] = true
		local rarityName = PetConfig.getRarity(pet.name)
		counts[rarityName] = (counts[rarityName] or 0) + 1

		if rarityName == currentRarity then
			local template = petModelsFolder:FindFirstChild(pet.name)
			if template then
				local b = createBubble(pet, template, rarityName)
				if b then table.insert(bubbles, b) end
			end
		end
	end

	for id in pairs(states) do
		if not ownedIds[id] then states[id] = nil end
	end

	title.Text = string.format("My Bubble Pets  (%d)", #owned)
	emptyLabel.Text = (#bubbles == 0) and ("No " .. currentRarity .. " pets yet!\nBlow bubbles to find some!") or ""

	updateTabs(counts)
	updateBubbleStates()
	refreshCard()
end

for i, r in ipairs(RARITIES) do
	local btn = UIStyle.button(tabBar, {
		color = r.color, text = r.name, textSize = 13,
		position = UDim2.new((i - 1) / #RARITIES, 2, 0, 3),
		size = UDim2.new(1 / #RARITIES, -4, 1, -2),
	})
	local label = btn:FindFirstChild("Label")
	label.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 8
	limit.MaxTextSize = 14
	limit.Parent = label

	table.insert(tabButtons, { button = btn, label = label, stroke = btn:FindFirstChildOfClass("UIStroke") })

	btn.MouseButton1Click:Connect(function()
		if currentTab == i then return end
		if pending then
			showToast("Finish your swap first!", C.Coral)
			return
		end
		currentTab = i
		selectedId = nil
		render()
	end)
end

-- ===== Abrir / fechar =====
local function openPanel()
	if panel.Visible then return end
	panel.Visible = true
	panelScale.Scale = 0.85
	TweenService:Create(panelScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function closePanel()
	selectedId = nil
	updateBubbleStates()
	refreshCard()
	panel.Visible = false
end

openButton.MouseButton1Click:Connect(function()
	if panel.Visible then
		closePanel()
	else
		openPanel()
	end
end)
closeButton.MouseButton1Click:Connect(closePanel)

-- ===== Pet pendente (aba cheia) =====
local function applyPending()
	pending = readPending()
	openBadge.Visible = (pending ~= nil)
	swapHint.Visible = (pending ~= nil)

	if pending then
		for i, r in ipairs(RARITIES) do
			if r.name == pending.rarity then
				currentTab = i
			end
		end
		selectedId = nil
		swapHintLabel.Text = pending.rarity .. " tab is full! Swap a pet or sell the new one."
		openPanel()
		render()
		showToast(pending.rarity .. " tab is full! Pick a pet to swap.", C.Coral)
	else
		hideSwapCard()
		render()
	end
end

-- ===== Liga