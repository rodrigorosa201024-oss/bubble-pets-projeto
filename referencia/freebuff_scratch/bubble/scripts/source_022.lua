água)
local swapHint = UIStyle.panel(arena, {
	top = C.Pink, bottom = C.Violet, radius = 16, border = 3,
	anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 8), size = UDim2.new(0.92, 0, 0, 32),
})
swapHint.ZIndex = 6
swapHint.Visible = false
local swapHintLabel = UIStyle.label(swapHint, { Size = UDim2.fromScale(1, 1), TextScaled = true, ZIndex = 7 })
local swapHintLimit = Instance.new("UITextSizeConstraint")
swapHintLimit.MaxTextSize = 16
swapHintLimit.MinTextSize = 9
swapHintLimit.Parent = swapHintLabel

-- bolhinhas decorativas a subir
local decor = {}
for _ = 1, 12 do
	local size = rng:NextInteger(8, 22)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(size, size)
	f.BackgroundColor3 = WHITE
	f.BackgroundTransparency = 0.82
	f.BorderSizePixel = 0
	f.ZIndex = 2
	f.Parent = arena
	UIStyle.corner(f, UDim.new(0.5, 0))
	UIStyle.stroke(f, WHITE, 1.5, 0.45)
	table.insert(decor, {
		frame = f,
		x = rng:NextNumber(0.05, 0.95),
		y = rng:NextNumber(0, 1),
		speed = rng:NextNumber(0.03, 0.08),
		phase = rng:NextNumber(0, math.pi * 2),
		sway = rng:NextNumber(4, 12),
	})
end

-- cart