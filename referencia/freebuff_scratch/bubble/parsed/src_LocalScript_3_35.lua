local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local UIStyle = require(ReplicatedStorage:WaitForChild("UIStyle"))
local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))
local coinBubblesEvent = ReplicatedStorage:WaitForChild("CoinBubbles")
local collectEvent = ReplicatedStorage:WaitForChild("CollectCoinBubble")
local coinEvent = ReplicatedStorage:WaitForChild("CoinReward")

local C = UIStyle.Colors
local WHITE = Color3.new(1, 1, 1)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local rng = Random.new()
local COLLECT_SOUND = "rbxassetid://1289263994"
local MAX_ACTIVE = 40 -- máximo de bolhinhas douradas ao mesmo tempo

-- cor do streak por nível (0 = ainda sem streak)
local TIER_COLORS = {
	Color3.fromRGB(200, 230, 255),
	C.Sun,
	C.Orange,
	C.Coral,
	C.Pink,
	C.Violet,
}

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "StreakHUD"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = playerGui

local streakCard = UIStyle.panel(gui, {
	top = UIStyle.lighten(C.Aqua, 0.2), bottom = C.Blue, radius = 33, border = 3,
	anchor = Vector2.new(0, 0.5), position = UDim2.new(0, 14, 0.33, 0), size = UDim2.fromOffset(232, 66),
})
streakCard.Visible = false
UIStyle.gloss(streakCard)

local cardScale = Instance.new("UIScale")
cardScale.Parent = streakCard

-- bolha com o número de sopros
local badge = UIStyle.panel(streakCard, {
	top = C.Sun, bottom = C.Orange, radius = 26, border = 3,
	position = UDim2.fromOffset(7, 7), size = UDim2.fromOffset(52, 52),
})
UIStyle.gloss(badge)
local badgeLabel = UIStyle.label(badge, { Size = UDim2.fromScale(1, 1), TextSize = 24, Text = "0", ZIndex = 3 })

local title = UIStyle.label(streakCard, {
	Position = UDim2.fromOffset(68, 6), Size = UDim2.new(1, -76, 0, 22),
	TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
})

local barTrack = Instance.new("Frame")
barTrack.Position = UDim2.fromOffset(68, 32)
barTrack.Size = UDim2.new(1, -78, 0, 16)
barTrack.BackgroundColor3 = C.Deep
barTrack.BackgroundTransparency = 0.45
barTrack.BorderSizePixel = 0
barTrack.Parent = streakCard
UIStyle.corner(barTrack, UDim.new(0.5, 0))

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = WHITE
fill.BorderSizePixel = 0
fill.Parent = barTrack
UIStyle.corner(fill, UDim.new(0.5, 0))
UIStyle.gradient(fill, UIStyle.lighten(C.Sun, 0.3), C.Sun, 90)

local barText = UIStyle.label(barTrack, { Size = UDim2.fromScale(1, 1), TextSize = 12, Text = "", ZIndex = 3 })

-- tempo que falta antes de o streak acabar
local timerTrack = Instance.new("Frame")
timerTrack.Position = UDim2.fromOffset(68, 53)
timerTrack.Size = UDim2.new(1, -78, 0, 5)
timerTrack.BackgroundColor3 = C.Deep
timerTrack.BackgroundTransparency = 0.5
timerTrack.BorderSizePixel = 0
timerTrack.Parent = streakCard
UIStyle.corner(timerTrack, UDim.new(0.5, 0))

local timerFill = Instance.new("Frame")
timerFill.Size = UDim2.fromScale(1, 1)
timerFill.BackgroundColor3 = C.Mint
timerFill.BorderSizePixel = 0
timerFill.Parent = timerTrack
UIStyle.corner(timerFill, UDim.new(0.5, 0))

-- aviso grande de nível
local banner = UIStyle.label(gui, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.3),
	Size = UDim2.fromOffset(460, 76),
	Font = Enum.Font.FredokaOne,
	TextSize = 52,
	TextTransparency = 1,
	Visible = false,
})
local bannerStroke = banner:FindFirstChildOfClass("UIStroke")
bannerStroke.Thickness = 4
bannerStroke.Transparency = 1
local bannerScale = Instance.new("UIScale")
bannerScale.Parent = banner

local bannerToken = 0
local function showBanner(text, color)
	bannerToken += 1
	local token = bannerToken
	task.spawn(function()
		banner.Text = text
		banner.TextColor3 = color
		banner.Visible = true
		banner.TextTransparency = 0
		bannerStroke.Transparency = 0
		bannerScale.Scale = 0.4
		TweenService:Create(bannerScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.1 }):Play()
		task.wait(0.25)
		if token ~= bannerToken then return end
		TweenService:Create(bannerScale, TweenInfo.new(0.15), { Scale = 1 }):Play()
		task.wait(1)
		if token ~= bannerToken then return end
		TweenService:Create(banner, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		TweenService:Create(bannerStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
		task.wait(0.4)
		if token == bannerToken then
			banner.Visible = false
		end
	end)
end

-- ===== Streak =====
local function refresh()
	local count = player:GetAttribute("Streak") or 0
	local tier = player:GetAttribute("StreakTier") or 0
	local goal = math.max(player:GetAttribute("StreakGoal") or 8, 1)

	if count <= 0 then
		streakCard.Visible = false
		return
	end

	streakCard.Visible = true
	local color = TIER_COLORS[tier + 1] or C.Sun
	UIStyle.recolor(badge, color)
	UIStyle.recolor(fill, color)
	fill.Size = UDim2.fromScale(math.clamp(count / goal, 0, 1), 1)
	badgeLabel.Text = tostring(count)

	if tier == 0 then
		title.Text = "Build your streak!"
		barText.Text = count .. " / " .. goal
	elseif count >= goal then
		title.Text = "🔥 MAX Streak x" .. tier .. "!"
		barText.Text = "MAX"
	else
		title.Text = "🔥 Streak x" .. tier
		barText.Text = count .. " / " .. goal
	end

	-- pequeno pulso a cada sopro
	cardScale.Scale = 1.08
	TweenService:Create(cardScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local lastTier = 0
player:GetAttributeChangedSignal("StreakTier"):Connect(function()
	local tier = player:GetAttribute("StreakTier") or 0
	if tier > lastTier and tier > 0 then
		local text = (tier == 1) and "STREAK!" or ("STREAK x" .. tier .. "!")
		showBanner(text, TIER_COLORS[tier + 1] or C.Sun)
	end
	lastTier = tier
end)
player:GetAttributeChangedSignal("Streak"):Connect(refresh)
refresh()

-- ===== "+N moedas" =====
local gain = 0
local flushScheduled = false

local function showGainPopup(amount)
	local label = UIStyle.label(gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.62),
		Size = UDim2.fromOffset(220, 44),
		TextSize = 30,
		TextColor3 = C.Sun,
		Text = "+" .. amount .. " 🪙",
	})
	local stroke = label:FindFirstChildOfClass("UIStroke")

	TweenService:Create(label, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.54),
		TextTransparency = 1,
	}):Play()
	TweenService:Create(stroke, TweenInfo.new(1), { Transparency = 1 }):Play()
	Debris:AddItem(label, 1.1)
end

-- junta vários ganhos seguidos num único aviso (evita spam no ecrã)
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
		delay = rng:NextNumber(0.45, 0.9), -- quando começam a voar para ti
	})
end

coinBubblesEvent.OnClientEvent:Connect(function(count, value)
	if typeof(count) ~= "number" or typeof(value) ~= "number" then return end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	-- nascem onde a bolha grande rebentou
	local origin = root.Position + Vector3.new(0, 2, 0)
	local lp = BubbleFX.lastPop
	if lp and os.clock() - lp.time < 2 then
		origin = lp.position
	end

	for _ = 1, count do
		if #active >= MAX_ACTIVE then
			-- demasiadas no ecrã: paga logo, sem animação
			collectEvent:FireServer()
			addGain(value)
		else
			createCoin(origin, value)
		end
	end
end)

local function updateCoins(dt)
	if #active == 0 then return end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local now = os.clock()

	for i = #active, 1, -1 do
		local b = active[i]
		if b.done then
			table.remove(active, i)
		else
			local age = now - b.born
			if age > 15 then
				b.done = true
				b.part:Destroy()
				table.remove(active, i)
			else
				if age < b.delay or not root then
					-- explode para fora e abranda
					b.vel = b.vel * math.max(1 - dt * 3.5, 0)
					b.pos += b.vel * dt
				else
					-- voa para ti, cada vez mais depressa
					local target = root.Position + Vector3.new(0, 1.5, 0)
					local to = target - b.pos
					local dist = to.Magnitude
					if dist < 2.3 then
						collect(b)
					else
						local speed = math.min(10 + (age - b.delay) * 45, 70)
						b.pos += (to / dist) * math.min(speed * dt, dist)
					end
				end

				if not b.done then
					b.part.Position = b.pos + Vector3.new(0, math.sin(age * 5 + b.phase) * 0.12, 0)
				end
			end
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	if streakCard.Visible then
		local window = math.max(player:GetAttribute("StreakWindow") or 10, 1)
		local expires = player:GetAttribute("StreakExpires") or 0
		local remaining = math.clamp((expires - workspace:GetServerTimeNow()) / window, 0, 1)
		timerFill.Size = UDim2.fromScale(remaining, 1)
		timerFill.BackgroundColor3 = (remaining < 0.3) and C.Coral or C.Mint
	end
	updateCoins(dt)
end)