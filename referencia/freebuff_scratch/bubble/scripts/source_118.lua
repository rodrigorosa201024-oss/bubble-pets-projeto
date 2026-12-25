ão da palhinha a partir da boca (pitch positivo = para cima e para fora)
	local D = (CFrame.Angles(math.rad(pitch), math.rad(yaw), 0) * Vector3.new(0, 0, -1)).Unit

	local axis, length = getAxis()
	local sign = flip and -1 or 1
	local tipLocal = axis * (length / 2) * sign
	local u = -axis * sign -- da ponta da boca para a outra ponta (espa