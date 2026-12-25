ítulo em forma de etiqueta
local banner = UIStyle.panel(panel, {
	top = C.Pink, bottom = C.Violet, radius = 22, border = 4,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(0.5, 0, 0, 4), size = UDim2.new(0.62, 0, 0, 44),
})
banner.ZIndex = 10
local title = UIStyle.label(banner, { Size = UDim2.fromScale(1, 1), Text = "My Bubble Pets", TextScaled = true, ZIndex = 11 })
local titleLimit = Instance.new("UITextSizeConstraint")
titleLimit.MaxTextSize = 22
titleLimit.MinTextSize = 10
titleLimit.Parent = title

local closeButton = UIStyle.button(panel, {
	color = C.Coral, text = "X", textSize = 20,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(1, -10, 0, 10), size = UDim2.fromOffset(38, 38),
})
closeButton.ZIndex = 12

local tabBar = Instance.new("Frame")
tabBar.Position = UDim2.fromOffset(10, 38)
tabBar.Size = UDim2.new(1, -20, 0, 40)
tabBar.BackgroundTransparency = 1
tabBar.Parent = panel

-- "