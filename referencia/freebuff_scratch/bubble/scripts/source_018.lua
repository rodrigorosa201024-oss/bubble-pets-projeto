ão
local openBadge = UIStyle.panel(openButton, {
	top = C.Coral, bottom = UIStyle.darken(C.Coral, 0.15), radius = 13, border = 2,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(1, -6, 0, 6), size = UDim2.fromOffset(26, 26),
})
openBadge.ZIndex = 5
openBadge.Visible = false
UIStyle.label(openBadge, { Size = UDim2.fromScale(1, 1), TextSize = 18, Text = "!", ZIndex = 6 })

-- painel principal
local panel = UIStyle.panel(gui, {
	top = C.Aqua, bottom = C.Blue, radius = 26, border = 5,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.92, 0.86),
})
panel.Visible = false

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(660, 520)
sizeLimit.MinSize = Vector2.new(320, 400)
sizeLimit.Parent = panel

local panelScale = Instance.new("UIScale")
panelScale.Parent = panel

-- t