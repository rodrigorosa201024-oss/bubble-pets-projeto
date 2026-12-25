ão/velocidade iniciais
	for _, b in ipairs(bubbles) do
		local s = b.state
		if not s.pos then
			s.pos = Vector2.new(
				rng:NextNumber(r, math.max(r, size.X - r)),
				rng:NextNumber(topLimit, bottomLimit)
			)
			local a = rng:NextNumber(0, math.pi * 2)
			s.vel = Vector2.new(math.cos(a), math.sin(a)) * rng:NextNumber(SPEED_MIN, SPEED_MAX)
		end
	end

	-- movimento + paredes (a bolha selecionada p