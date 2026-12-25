ão deixa os toques passarem para o fundo
local cardStroke = card:FindFirstChildOfClass("UIStroke")
local cardScale = Instance.new("UIScale")
cardScale.Parent = card

local cardName = UIStyle.label(card, {
	Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -60, 0, 30),
	TextSize = 24, TextColor3 = C.Deep, TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, false)

local cardClose = UIStyle.button(card, {
	color = C.Coral, text = "X", textSize = 16,
	anchor = Vector2.new(1, 0), position = UDim2.new(1, -10, 0, 8), size = UDim2.fromOffset(30, 30),
})

local chip = UIStyle.panel(card, {
	top = C.Aqua, bottom = C.Blue, radius = 12, border = 2,
	position = UDim2.fromOffset(14, 40), size = UDim2.fromOffset(120, 24),
})
local chipLabel = UIStyle.label(chip, { Size = UDim2.fromScale(1, 1), TextSize = 14 })

local equipButton = UIStyle.button(card, {
	color = C.Mint, text = "Equip", textSize = 18,
	position = UDim2.new(0, 14, 0, 70), size = UDim2.new(0.5, -18, 0, 34),
})
local sellButton = UIStyle.button(card, {
	color = C.Orange, text = "Sell", textSize = 18,
	position = UDim2.new(0.5, 4, 0, 70), size = UDim2.new(0.5, -18, 0, 34),
})

-- cart