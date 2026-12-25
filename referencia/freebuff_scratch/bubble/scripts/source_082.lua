âmara
		if camera then
			local cc = camera.CFrame
			local toward = (cc.UpVector * 0.55 - cc.RightVector * 0.5 - cc.LookVector * 0.65).Unit
			local g = math.max(diameter * 0.16, 0.05)
			glint.Size = Vector3.new(g, g, g)
			glint.Position = center + toward * (diameter * 0.46)
		end

		-- bolhinhas l