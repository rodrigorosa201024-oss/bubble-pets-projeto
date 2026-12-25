ó a primeira e mais baixinho
	local notes = isOwner and style.arp or { style.arp[1] }
	for i, speed in ipairs(notes) do
		task.delay((i - 1) * 0.09, function()
			if anchor.Parent then
				playSound(anchor, POP_SOUND, speed, isOwner and 1 or 0.5)
			end
		end)
	end

	if not isOwner then return end

	local extra = EXTRA_SOUNDS[rarityName]
	if extra and extra ~= "" then
		playSound(anchor, extra, 1, 1)
	end

	-- flash de luz
	if style.flash > 0 then
		local light = Instance.new("PointLight")
		light.Color = style.color
		light.Brightness = 0
		light.Range = 10 + style.flash * 3
		light.Shadows = false
		light.Parent = anchor
		TweenService:Create(light, TweenInfo.new(0.08), { Brightness = style.flash }):Play()
		task.delay(0.08, function()
			if light.Parent then
				TweenService:Create(light, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			end
		end)

		-- fa