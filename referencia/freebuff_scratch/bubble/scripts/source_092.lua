ódulo
function UIStyle.recolor(obj, color)
	local g = obj:FindFirstChildOfClass("UIGradient")
	if g then
		g.Color = ColorSequence.new(UIStyle.lighten(color, 0.3), color)
	end
end

-- texto com contorno azul-marinho. outline: cor, ou false para n