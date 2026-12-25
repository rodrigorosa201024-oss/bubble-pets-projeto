ão perto
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
				if otherRoot and (otherRoot.Position - root.Position).Magnitude <= BlowConfig.SHOW_DISTANCE then
					showEvent:FireClient(other, player, visual)
				end
			end
		end
	end

	return {
		speed = speed,
		zoneCenter = zoneCenter,
		zoneHalf = zoneHalf,
		visual = visual,
	}
end

-- 2) largar: mede a precis