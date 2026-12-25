ão do pet selecionado (Equip / Sell)
local card = UIStyle.panel(panel, {
	top = WHITE, bottom = Color3.fromRGB(205, 238, 255), radius = 22, border = 4,
	anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -16), size = UDim2.new(1, -40, 0, 112),
})
card.Visible = false
card.ZIndex = 20
card.Active = true -- n