ão encontrado: " .. petName)
		return
	end

	local model = PetUtil.clonePet(template)
	if not model then
		warn("[PetClient] clonePet falhou para: " .. petName)
		return
	end

	model.Name = "PetBubble_" .. player.Name
	addAura(model, PetConfig.getRarity(petName), player == localPlayer)
	model.Parent = container
	active[player] = model
end

local function track(player)
	refreshPet(player)
	player:GetAttributeChangedSignal("EquippedPet"):Connect(function()
		refreshPet(player)
	end)
end

Players.PlayerAdded:Connect(track)
for _, p in ipairs(Players:GetPlayers()) do
	track(p)
end

Players.PlayerRemoving:Connect(removePet)

RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	local alpha = 1 - math.exp(-FOLLOW_SPEED * dt)

	for player, model in pairs(active) do
		local character = player.Character
		local root = character and (
			character:FindFirstChild("HumanoidRootPart")
				or character:FindFirstChild("UpperTorso")
				or character:FindFirstChild("Torso")
		)
		if root then
			-- alvo: atr