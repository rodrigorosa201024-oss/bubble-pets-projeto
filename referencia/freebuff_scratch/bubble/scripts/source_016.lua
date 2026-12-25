ões (ZIndex 1)
gui.Parent = playerGui

-- moedas
local coinPill = UIStyle.panel(gui, {
	top = C.Sun, bottom = C.Orange, radius = 21, border = 3,
	anchor = Vector2.new(0, 0.5), position = UDim2.new(0, 14, 0.46, 0), size = UDim2.fromOffset(150, 42),
})
UIStyle.gloss(coinPill)
local coinLabel = UIStyle.label(coinPill, { Size = UDim2.fromScale(1, 1), TextSize = 22, Text = "