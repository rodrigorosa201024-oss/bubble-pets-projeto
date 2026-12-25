á dentro
		local radius = diameter * 0.5
		for _, s in ipairs(insiders) do
			local a = elapsed * s.speed + s.phase
			local offset = Vector3.new(math.cos(a), math.sin(a * 1.31), math.sin(a * 0.77 + s.phase)) * (radius * s.orbit * 2)
			local sz = math.max(s.size * style.size * eased * 2, 0.05)
			s.part.Size = Vector3.new(sz, sz, sz)
			s.part.Position = center + offset
		end

		if p >= 1 then
			popNow()
		end
	end)

	-- controller devolvido a quem chamou: .pop() rebenta a bolha onde ela estiver
	local controller = {}
	controller.pop = popNow
	return controller
end

-- ===== Rebentar =====

local function playSound(parent, soundId, speed, volume)
	local s = Instance.new("Sound")
	s.SoundId = soundId
	s.PlaybackSpeed = speed
	s.Volume = volume
	s.RollOffMaxDistance = 80
	s.Parent = parent
	s:Play()
end

local flashFrame
local function screenFlash(strength, color)
	if strength <= 0 or not RunService:IsClient() then return end
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end

	if not flashFrame or not flashFrame:IsDescendantOf(game) then
		local gui = Instance.new("ScreenGui")
		gui.Name = "BubbleFlash"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 50
		local f = Instance.new("Frame")
		f.Size = UDim2.fromScale(1, 1)
		f.BorderSizePixel = 0
		f.BackgroundTransparency = 1
		f.Parent = gui
		gui.Parent = playerGui
		flashFrame = f
	end

	flashFrame.BackgroundColor3 = color
	flashFrame.BackgroundTransparency = 1 - strength
	TweenService:Create(flashFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
	}):Play()
end

local punching = false
local function fovPunch(amount)
	local cam = workspace.CurrentCamera
	if not cam or punching or amount <= 0 then return end
	punching = true
	task.spawn(function()
		local base = cam.FieldOfView
		local up = TweenService:Create(cam, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = base + amount })
		up:Play()
		up.Completed:Wait()
		local down = TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = base })
		down:Play()
		down.Completed:Wait()
		punching = false
	end)
end

-- Som + efeitos ao rebentar. isOwner = true s