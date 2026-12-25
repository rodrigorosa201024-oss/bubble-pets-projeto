ás (raridades altas)
	local glow
	if fx.glow > 0 then
		glow = Instance.new("Frame")
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(0.5, 0.5)
		glow.Size = UDim2.fromScale(1.35, 1.35)
		glow.BackgroundColor3 = color
		glow.BackgroundTransparency = fx.glow
		glow.BorderSizePixel = 0
		glow.ZIndex = 1
		glow.Parent = holder
		UIStyle.corner(glow, UDim.new(0.5, 0))
	end

	-- corpo de vidro
	local body = Instance.new("Frame")
	body.Size = UDim2.fromScale(1, 1)
	body.BackgroundColor3 = WHITE
	body.BorderSizePixel = 0
	body.ZIndex = 2
	body.Parent = holder
	UIStyle.corner(body, UDim.new(0.5, 0))

	local bodyGradient = Instance.new("UIGradient")
	bodyGradient.Color = ColorSequence.new(UIStyle.lighten(color, 0.85), UIStyle.lighten(color, 0.4))
	bodyGradient.Transparency = NumberSequence.new(0.35, 0.72)
	bodyGradient.Rotation = 55
	bodyGradient.Parent = body

	-- aro brilhante que gira
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Thickness = 3
	rim.Color = WHITE
	rim.Parent = body

	local rimGradient = Instance.new("UIGradient")
	if fx.rainbow then
		rimGradient.Color = RAINBOW_SEQ
	else
		rimGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, UIStyle.lighten(color, 0.8)),
			ColorSequenceKeypoint.new(1, color),
		})
	end
	rimGradient.Parent = rim

	-- selecionada
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(1.16, 1.16)
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	ring.ZIndex = 4
	ring.Visible = false
	ring.Parent = holder
	UIStyle.corner(ring, UDim.new(0.5, 0))
	UIStyle.stroke(ring, WHITE, 4)

	-- o pet
	local view = buildViewport(holder, template, 0.82, 3)
	if not view then
		holder:Destroy()
		return nil
	end

	-- reflexos de bolha
	local shine = Instance.new("Frame")
	shine.AnchorPoint = Vector2.new(0.5, 0.5)
	shine.Position = UDim2.fromScale(0.3, 0.2)
	shine.Size = UDim2.fromScale(0.3, 0.16)
	shine.Rotation = -35
	shine.BackgroundColor3 = WHITE
	shine.BackgroundTransparency = 0.3
	shine.BorderSizePixel = 0
	shine.ZIndex = 6
	shine.Parent = holder
	UIStyle.corner(shine, UDim.new(0.5, 0))

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.72, 0.8)
	dot.Size = UDim2.fromScale(0.1, 0.1)
	dot.BackgroundColor3 = WHITE
	dot.BackgroundTransparency = 0.45
	dot.BorderSizePixel = 0
	dot.ZIndex = 6
	dot.Parent = holder
	UIStyle.corner(dot, UDim.new(0.5, 0))

	-- visto verde quando est