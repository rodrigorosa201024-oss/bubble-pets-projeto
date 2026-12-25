à mesma
	)
end

local function stopAnimation()
	if freezeConn then
		freezeConn:Disconnect()
		freezeConn = nil
	end
	if animationTrack then
		animationTrack:Stop(0.1)
		animationTrack = nil
	end
end

tool.Equipped:Connect(function()
	stopAnimation()
	PrecisionUI.show()

	local character = tool.Parent
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end

	local anim = Instance.new("Animation")
	anim.AnimationId = ANIMATION_ID

	local track = animator:LoadAnimation(anim)
	animationTrack = track
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = false

	-- espera a anima