ã)
local function addGain(n)
	gain += n
	if flushScheduled then return end
	flushScheduled = true
	task.delay(0.4, function()
		flushScheduled = false
		local g = gain
		gain = 0
		if g > 0 then
			showGainPopup(g)
		end
	end)
end

coinEvent.OnClientEvent:Connect(function(amount)
	if typeof(amount) == "number" then
		addGain(amount)
	end
end)

-- ===== Bolhinhas douradas =====
local coinFolder = Instance.new("Folder")
coinFolder.Name = "LocalCoinBubbles"
coinFolder.Parent = workspace

local active = {}

local function playCollectSound()
	local s = Instance.new("Sound")
	s.SoundId = COLLECT_SOUND
	s.PlaybackSpeed = rng:NextNumber(1.7, 2.3)
	s.Volume = 0.35
	s.Parent = gui
	s:Play()
	Debris:AddItem(s, 1.5)
end

local function collect(b)
	if b.done then return end
	b.done = true
	collectEvent:FireServer()
	addGain(b.value)
	playCollectSound()

	local part = b.part
	TweenService:Create(part, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = part.Size * 2,
		Transparency = 1,
	}):Play()
	Debris:AddItem(part, 0.25)
end

local function createCoin(origin, value)
	local size = rng:NextNumber(0.7, 1.0)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = C.Sun
	part.Transparency = 0.2
	part.Size = Vector3.new(size, size, size)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Position = origin
	part.Parent = coinFolder

	local angle = rng:NextNumber(0, math.pi * 2)
	local out = rng:NextNumber(5, 12)
	table.insert(active, {
		part = part,
		value = value,
		pos = origin,
		vel = Vector3.new(math.cos(angle) * out, rng:NextNumber(7, 13), math.sin(angle) * out),
		born = os.clock(),
		phase = rng:NextNumber(0, math.pi * 2),
		delay = rng:NextNumber(0.45, 0.9), -- quando come