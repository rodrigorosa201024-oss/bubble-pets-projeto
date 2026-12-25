úmero (pixels)
function UIStyle.corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = (typeof(radius) == "UDim") and radius or UDim.new(0, radius)
	c.Parent = parent
	return c
end

-- contorno do elemento (n