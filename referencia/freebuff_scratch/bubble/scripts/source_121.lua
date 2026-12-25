ão que o Roblox cria ao equipar
	local grip
	for _ = 1, 20 do
		grip = character:FindFirstChild("RightGrip", true)
		if grip then break end
		task.wait(0.05)
	end
	if myToken ~= equipToken or tool.Parent ~= character then return end

	-- troca: a pega da m