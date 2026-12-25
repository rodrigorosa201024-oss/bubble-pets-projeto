local TweenService = game:GetService("TweenService")

local UIStyle = {}

UIStyle.Font = Enum.Font.FredokaOne

UIStyle.Colors = {
	Aqua = Color3.fromRGB(95, 220, 255),
	Blue = Color3.fromRGB(45, 140, 255),
	Ocean = Color3.fromRGB(28, 88, 215),
	Deep = Color3.fromRGB(16, 40, 105),   -- contorno do texto
	Foam = Color3.fromRGB(255, 255, 255),
	Pink = Color3.fromRGB(255, 120, 205),
	Violet = Color3.fromRGB(150, 110, 255),
	Sun = Color3.fromRGB(255, 214, 64),
	Orange = Color3.fromRGB(255, 160, 50),
	Mint = Color3.fromRGB(55, 215, 150),
	Coral = Color3.fromRGB(255, 95, 115),
}
local C = UIStyle.Colors

function UIStyle.lighten(color, amount)
	return color:Lerp(C.Foam, amount)
end

function UIStyle.darken(color, amount)
	return color:Lerp(C.Deep, amount)
end

-- radius: UDim ou número (pixels)
function UIStyle.corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = (typeof(radius) == "UDim") and radius or UDim.new(0, radius)
	c.Parent = parent
	return c
end

-- contorno do elemento (não do texto)
function UIStyle.stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = color or C.Foam
	s.Thickness = thickness or 3
	s.Transparency = transparency or 0
	s.Parent = parent
	return s
end

function UIStyle.gradient(parent, top, bottom, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bottom)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

-- muda a cor de um painel/botão criado por este módulo
function UIStyle.recolor(obj, color)
	local g = obj:FindFirstChildOfClass("UIGradient")
	if g then
		g.Color = ColorSequence.new(UIStyle.lighten(color, 0.3), color)
	end
end

-- texto com contorno azul-marinho. outline: cor, ou false para não ter contorno
function UIStyle.label(parent, props, outline)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = UIStyle.Font
	l.TextColor3 = C.Foam
	l.TextSize = 18
	l.Text = ""
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	if outline ~= false then
		local s = Instance.new("UIStroke")
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		s.Color = outline or C.Deep
		s.Thickness = 2
		s.Parent = l
	end
	l.Parent = parent
	return l
end

-- brilho de vidro na metade de cima
function UIStyle.gloss(parent)
	local g = Instance.new("Frame")
	g.Name = "Gloss"
	g.BackgroundColor3 = C.Foam
	g.BorderSizePixel = 0
	g.Position = UDim2.fromOffset(5, 3)
	g.Size = UDim2.new(1, -10, 0.5, -3)
	g.Parent = parent
	UIStyle.corner(g, UDim.new(0.5, 0))
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Transparency = NumberSequence.new(0.55, 1)
	grad.Parent = g
	return g
end

-- o botão "salta" quando tocado
function UIStyle.bouncy(button)
	local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = button
	local function to(target, time, style)
		TweenService:Create(scale, TweenInfo.new(time, style or Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play()
	end
	button.MouseButton1Down:Connect(function() to(0.92, 0.08, Enum.EasingStyle.Quad) end)
	button.MouseButton1Up:Connect(function() to(1, 0.18) end)
	button.MouseEnter:Connect(function() to(1.05, 0.12) end)
	button.MouseLeave:Connect(function() to(1, 0.12) end)
	return scale
end

-- painel com gradiente e contorno branco grosso
-- props: anchor, position, size, radius, top, bottom, border, borderColor
function UIStyle.panel(parent, props)
	props = props or {}
	local f = Instance.new("Frame")
	f.BackgroundColor3 = C.Foam
	f.BorderSizePixel = 0
	f.AnchorPoint = props.anchor or Vector2.zero
	f.Position = props.position or UDim2.new()
	f.Size = props.size or UDim2.fromOffset(200, 100)
	f.Parent = parent
	UIStyle.corner(f, props.radius or 24)
	UIStyle.gradient(f, props.top or C.Aqua, props.bottom or C.Blue, 90)
	UIStyle.stroke(f, props.borderColor or C.Foam, props.border or 4)
	return f
end

-- botão gordinho com brilho. props: color, text, textSize, anchor, position, size
function UIStyle.button(parent, props)
	props = props or {}
	local color = props.color or C.Mint

	local b = Instance.new("TextButton")
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundColor3 = C.Foam
	b.BorderSizePixel = 0
	b.AnchorPoint = props.anchor or Vector2.zero
	b.Position = props.position or UDim2.new()
	b.Size = props.size or UDim2.fromOffset(120, 44)
	b.Parent = parent

	UIStyle.corner(b, UDim.new(0.5, 0))
	UIStyle.gradient(b, UIStyle.lighten(color, 0.3), color, 90)
	UIStyle.stroke(b, C.Foam, 3)
	UIStyle.gloss(b)

	UIStyle.label(b, {
		Name = "Label",
		Size = UDim2.fromScale(1, 1),
		Text = props.text or "",
		TextSize = props.textSize or 20,
		ZIndex = 3,
	})

	UIStyle.bouncy(b)
	return b
end

function UIStyle.setText(button, text)
	local l = button:FindFirstChild("Label")
	if l then
		l.Text = text
	end
end

return UIStyle