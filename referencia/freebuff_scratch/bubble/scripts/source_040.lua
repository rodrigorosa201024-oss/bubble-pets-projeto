ões)
	local reserve = 0
	if pending then
		reserve = SWAP_RESERVE
	elseif card.Visible then
		reserve = CARD_RESERVE
	end
	local topLimit = r + (pending and 40 or 0)
	local bottomLimit = math.max(size.Y - r - reserve, topLimit + 1)

	-- bolhinhas decorativas
	for _, d in ipairs(decor) do
		d.y -= d.speed * dt
		if d.y < -0.05 then
			d.y = 1.05
			d.x = rng:NextNumber(0.05, 0.95)
		end
		d.frame.Position = UDim2.new(d.x, math.sin(t * 1.2 + d.phase) * d.sway, d.y, 0)
	end

	-- posi