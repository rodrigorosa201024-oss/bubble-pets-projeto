ão da palhinha
		local dir = tip.WorldPosition - handle.Position
		if dir.Magnitude < 0.01 then
			dir = handle.CFrame.UpVector
		else
			dir = dir.Unit
		end
		local center = tip.WorldPosition + dir * (diameter * 0.42)
		lastCenter = center

		shell.Size = Vector3.new(diameter, diameter, diameter)
		shell.Position = center
		film.Size = Vector3.new(diameter * 0.94, diameter * 0.94, diameter * 0.94)
		film.Position = center

		-- cores: arco-