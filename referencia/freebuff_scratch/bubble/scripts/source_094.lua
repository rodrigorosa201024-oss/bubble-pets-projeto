ão "salta" quando tocado
function UIStyle.bouncy(button)
	local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = button
	local function to(target, time, style)
		TweenService:Create(scale, TweenInfo.new(time, style or Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play()
	end
	button.MouseButton1Down:Connect(function() to(0.92, 0.08, Enum.EasingStyle.Quad) end)
	button.MouseButton1Up:Connect(function() to(1, 0.18) end)
	button.MouseEnter:Connect(function() to(1.05, 0.12) end)
	button.MouseLeave:Connect(function() to(1, 0.12) end)
	return scale
end

-- painel com gradiente e contorno branco grosso
-- props: anchor, position, size, radius, top, bottom, border, borderColor
function UIStyle.panel(parent, props)
	props = props or {}
	local f = Instance.new("Frame")
	f.BackgroundColor3 = C.Foam
	f.BorderSizePixel = 0
	f.AnchorPoint = props.anchor or Vector2.zero
	f.Position = props.position or UDim2.new()
	f.Size = props.size or UDim2.fromOffset(200, 100)
	f.Parent = parent
	UIStyle.corner(f, props.radius or 24)
	UIStyle.gradient(f, props.top or C.Aqua, props.bottom or C.Blue, 90)
	UIStyle.stroke(f, props.borderColor or C.Foam, props.border or 4)
	return f
end

-- bot