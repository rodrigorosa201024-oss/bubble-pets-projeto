ão
	for i = 1, style.burst do
		local size = rng:NextNumber(0.15, 0.4)
		local color = style.rainbow and Color3.fromHSV(rng:NextNumber(), 0.5, 1) or style.color
		local b = newBall(size, color, 0.35, Enum.Material.Glass)
		b.Position = position
		b.Parent = workspace

		if i % 2 == 0 then
			local t = rng:NextNumber(1.1, 1.7)
			local endPos = position + Vector3.new(rng:NextNumber(-2, 2), rng:NextNumber(3, 6), rng:NextNumber(-2, 2))
			TweenService:Create(b, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Position = endPos,
				Transparency = 1,
			}):Play()
			Debris:AddItem(b, t + 0.1)
		else
			local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(0.1, 1.2), rng:NextNumber(-1, 1))
			if dir.Magnitude < 0.05 then dir = Vector3.new(0, 1, 0) end
			local t = rng:NextNumber(0.5, 0.9)
			TweenService:Create(b, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = position + dir.Unit * rng:NextNumber(2, 5),
				Transparency = 1,
				Size = b.Size * 0.3,
			}):Play()
			Debris:AddItem(b, t + 0.1)
		end
	end
end

return BubbleFX+