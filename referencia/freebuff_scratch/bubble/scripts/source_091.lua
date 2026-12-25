ão do texto)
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

-- muda a cor de um painel/bot