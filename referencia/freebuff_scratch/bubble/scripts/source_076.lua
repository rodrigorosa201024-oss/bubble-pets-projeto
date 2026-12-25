ó para o dono)
	local insiders = {}
	local insideCount = isViewer and 0 or style.inside
	for i = 1, insideCount do
		local color = style.rainbow and hueColor(0.7, i / insideCount) or style.color:Lerp(Color3.new(1, 1, 1), 0.5)
		local p = newBall(0.05, color, 0.3, Enum.Material.Glass)
		p.Parent = container
		insiders[i] = {
			part = p,
			phase = rng:NextNumber(0, math.pi * 2),
			speed = rng:NextNumber(0.9, 1.8),
			orbit = rng:NextNumber(0.12, 0.4),
			size = rng:NextNumber(0.08, 0.17),
		}
	end

	-- luz que acompanha a bolha (s