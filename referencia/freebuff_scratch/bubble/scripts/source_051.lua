çam a voar para ti
	})
end

coinBubblesEvent.OnClientEvent:Connect(function(count, value)
	if typeof(count) ~= "number" or typeof(value) ~= "number" then return end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	-- nascem onde a bolha grande rebentou
	local origin = root.Position + Vector3.new(0, 2, 0)
	local lp = BubbleFX.lastPop
	if lp and os.clock() - lp.time < 2 then
		origin = lp.position
	end

	for _ = 1, count do
		if #active >= MAX_ACTIVE then
			-- demasiadas no ecr