ês)
	screenFlash(style.screenFlash, style.color:Lerp(Color3.new(1, 1, 1), 0.5))
	fovPunch(style.fov)

	-- onda de choque (Epic ou acima)
	if style.flash >= 2.5 then
		local ring = newBall(0.5, style.rainbow and hueColor(1) or style.color, 0.5, Enum.Material.Neon)
		ring.Position = position
		ring.Parent = workspace
		TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(9, 9, 9),
			Transparency = 1,
		}):Play()
		Debris:AddItem(ring, 0.6)
	end

	-- bolhinhas: metade explode para fora, metade sobe devagar como sab