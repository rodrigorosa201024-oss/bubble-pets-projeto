🪙",
	})
	local stroke = label:FindFirstChildOfClass("UIStroke")

	TweenService:Create(label, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.54),
		TextTransparency = 1,
	}):Play()
	TweenService:Create(stroke, TweenInfo.new(1), { Transparency = 1 }):Play()
	Debris:AddItem(label, 1.1)
end

-- junta v