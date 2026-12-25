ário)
local streakPill = UIStyle.panel(card, {
	top = C.Sun, bottom = C.Orange, radius = 16, border = 2,
	anchor = Vector2.new(1, 0), position = UDim2.new(1, -12, 0, 4), size = UDim2.fromOffset(100, 26),
})
local streakLabel = UIStyle.label(streakPill, {
	Size = UDim2.fromScale(1, 1), TextSize = 16, Text = "