ço sobe
	local delay = num("MouthDelay", DEFAULT_DELAY)
	if delay > 0 then
		task.wait(delay)
	end
	if myToken ~= equipToken or tool.Parent ~= character then return end

	-- espera pela pega da m