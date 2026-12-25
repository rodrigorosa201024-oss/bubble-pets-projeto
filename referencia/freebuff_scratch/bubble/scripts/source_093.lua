ão ter contorno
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

-- o bot