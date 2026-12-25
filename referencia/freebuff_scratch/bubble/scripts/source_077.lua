ó nas raras)
	if not isViewer and style.flash > 0 then
		local light = Instance.new("PointLight")
		light.Color = style.color
		light.Brightness = 1 + style.flash * 0.15
		light.Range = 6 + style.size * 2
		light.Shadows = false
		light.Parent = shell
	end

	-- fa