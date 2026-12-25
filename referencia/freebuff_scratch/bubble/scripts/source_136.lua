ão se sopra
	if pendingSwap[player] then return nil end

	local character = player.Character
	if not character or not character:FindFirstChildWhichIsA("Tool") then return nil end

	-- streak expirado por inatividade volta a 0 antes de criar a sess