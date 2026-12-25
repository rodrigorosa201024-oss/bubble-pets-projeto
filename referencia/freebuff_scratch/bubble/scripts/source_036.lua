á equipado
	local badge = UIStyle.panel(holder, {
		top = C.Mint, bottom = UIStyle.darken(C.Mint, 0.15), radius = 13, border = 2,
		anchor = Vector2.new(0.5, 0.5), position = UDim2.fromScale(0.84, 0.84), size = UDim2.fromOffset(26, 26),
	})
	badge.ZIndex = 8
	badge.Visible = false
	UIStyle.label(badge, { Size = UDim2.fromScale(1, 1), TextSize = 16, Text = "