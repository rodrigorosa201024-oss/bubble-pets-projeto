ão de troca (aba cheia): pet novo <-> pet que sai
local swapCard = UIStyle.panel(panel, {
	top = WHITE, bottom = Color3.fromRGB(205, 238, 255), radius = 22, border = 4,
	anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -16), size = UDim2.new(1, -40, 0, 176),
})
swapCard.Visible = false
swapCard.ZIndex = 22
swapCard.Active = true
local swapStroke = swapCard:FindFirstChildOfClass("UIStroke")
local swapScale = Instance.new("UIScale")
swapScale.Parent = swapCard

local slotsFrame = Instance.new("Frame")
slotsFrame.AnchorPoint = Vector2.new(0.5, 0)
slotsFrame.Position = UDim2.new(0.5, 0, 0, 12)
slotsFrame.Size = UDim2.fromOffset(238, 84)
slotsFrame.BackgroundTransparency = 1
slotsFrame.Parent = swapCard

local function makeSlot(position, tagText, tagTop, tagBottom)
	local frame = Instance.new("Frame")
	frame.Position = position
	frame.Size = UDim2.fromOffset(84, 84)
	frame.BackgroundColor3 = WHITE
	frame.BorderSizePixel = 0
	frame.Parent = slotsFrame
	UIStyle.corner(frame, UDim.new(0.5, 0))
	UIStyle.gradient(frame, Color3.fromRGB(235, 248, 255), Color3.fromRGB(150, 205, 255), 90)
	UIStyle.stroke(frame, WHITE, 3)

	local question = UIStyle.label(frame, { Size = UDim2.fromScale(1, 1), TextSize = 40, Text = "?", ZIndex = 2 })

	local tag = UIStyle.panel(frame, {
		top = tagTop, bottom = tagBottom, radius = 10, border = 2,
		anchor = Vector2.new(0.5, 0.5), position = UDim2.fromScale(0.5, 0.02), size = UDim2.fromOffset(52, 20),
	})
	tag.ZIndex = 6
	UIStyle.label(tag, { Size = UDim2.fromScale(1, 1), TextSize = 13, Text = tagText, ZIndex = 7 })

	return { frame = frame, question = question, view = nil, petName = nil }
end

local slotNew = makeSlot(UDim2.fromOffset(0, 0), "NEW!", C.Pink, C.Violet)
local slotOld = makeSlot(UDim2.fromOffset(154, 0), "SELL", C.Orange, UIStyle.darken(C.Orange, 0.15))

UIStyle.label(slotsFrame, {
	Position = UDim2.fromOffset(94, 0), Size = UDim2.fromOffset(50, 84), TextSize = 34, Text = "