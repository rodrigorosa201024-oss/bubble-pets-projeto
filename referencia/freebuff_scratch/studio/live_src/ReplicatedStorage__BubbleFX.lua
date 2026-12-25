local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BlowConfig = require(ReplicatedStorage:WaitForChild("BlowConfig"))
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local BubbleFX = {}

BubbleFX.GROW_TIME = BlowConfig.GROW_TIME -- duração de cada fase, igual à avaliação do servidor
BubbleFX.lastPop = nil   -- { position, time } do último rebentar do próprio jogador (só no cliente)

local POP_SOUND = "rbxassetid://1289263994"

-- Para sons dramáticos a sério: procura na Creator Store (Audio) e cola o ID aqui.
local EXTRA_SOUNDS = {
	Legendary = "",
	Mythic = "",
}

local rng = Random.new()

-- size = diâmetro da bolha | inside = bolhinhas lá dentro | burst = bolhinhas ao rebentar
-- flash = força do flash de luz | screenFlash = flash no ecrã | fov = impulso de câmara
-- arp = velocidades do POP, tocadas em sequência (dá o efeito de "notas")
local STYLES = {
	Common    = { color = Color3.fromRGB(235, 245, 255), size = 1.2, inside = 0,  sparkle = false, burst = 6,  flash = 0,   screenFlash = 0,    fov = 0,  arp = { 1 } },
	Uncommon  = { color = Color3.fromRGB(80, 160, 255),  size = 1.35, inside = 2, sparkle = false, burst = 9,  flash = 0,   screenFlash = 0,    fov = 0,  arp = { 1.12 } },
	Rare      = { color = Color3.fromRGB(150, 80, 255),  size = 1.5, inside = 4,  sparkle = false, burst = 12, flash = 1.5, screenFlash = 0.15, fov = 0,  arp = { 1, 1.25 } },
	Epic      = { color = Color3.fromRGB(255, 80, 200),  size = 1.7, inside = 6,  sparkle = true,  burst = 15, flash = 2.5, screenFlash = 0.25, fov = 0,  arp = { 1, 1.25, 1.5 } },
	Legendary = { color = Color3.fromRGB(255, 200, 40),  size = 1.9, inside = 8,  sparkle = true,  burst = 19, flash = 4,   screenFlash = 0.4,  fov = 6,  arp = { 1, 1.25, 1.5, 2 } },
	Mythic    = { color = Color3.fromRGB(255, 255, 255), size = 2.2, inside = 10, sparkle = true,  burst = 24, flash = 6,   screenFlash = 0.55, fov = 10, arp = { 0.8, 1, 1.25, 1.5, 2 }, rainbow = true },
}

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 70)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 230, 130)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 160, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 100, 255)),
})

local function getStyle(rarityName)
	return STYLES[rarityName] or STYLES.Common
end

local function hueColor(speed, offset)
	return Color3.fromHSV((os.clock() * speed + (offset or 0)) % 1, 0.5, 1)
end

local function colorFor(style)
	if style.rainbow then
		return hueColor(0.7)
	end
	return style.color
end

local function sequenceFor(style)
	return style.rainbow and RAINBOW or ColorSequence.new(style.color)
end

local function newBall(size, color, transparency, material)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Material = material or Enum.Material.Glass
	p.Size = Vector3.new(size, size, size)
	p.Color = color
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

-- ===== Bolha grande =====
-- Cria a bolha presa à ponta da palhinha (tip); cresce e encolhe em ciclos
-- enquanto o jogador segura. NUNCA rebenta sozinha. Devolve um controller
-- com .pop(): rebenta a bolha onde ela estiver (efeitos incluídos).
-- onCancel() se a palhinha desaparecer.
-- isViewer = true para as bolhas dos OUTROS jogadores (versão mais leve).
function BubbleFX.spawnBubble(tip, rarityName, growTime, onDone, onCancel, isViewer, synchronizedStartAt)
	local style = getStyle(rarityName)
	local handle = tip.Parent
	local camera = workspace.CurrentCamera

	local container = Instance.new("Folder")
	container.Name = "BubbleVisual"
	container.Parent = workspace

	-- casca de vidro
	local shell = newBall(0.05, colorFor(style), 0.72, Enum.Material.Glass)
	shell.Reflectance = 0.1
	shell.Parent = container

	-- película iridescente (o brilho do sabão)
	local film = newBall(0.05, style.color, 0.88, Enum.Material.Neon)
	film.Parent = container

	-- reflexo de luz (vira-se sempre para a câmara)
	local glint = newBall(0.05, Color3.new(1, 1, 1), 0.2, Enum.Material.Neon)
	glint.Parent = container

	-- bolhinhas lá dentro (só para o dono)
	local insiders = {}
	local insideCount = isViewer and 0 or style.inside
	for i = 1, insideCount do
		local color = style.rainbow and hueColor(0.7, i / insideCount) or style.color:Lerp(Color3.new(1, 1, 1), 0.5)
		local p = newBall(0.05, color, 0.3, Enum.Material.Glass)
		p.Parent = container
		insiders[i] = {
			part = p,
			phase = rng:NextNumber(0, math.pi * 2),
			speed = rng:NextNumber(0.9, 1.8),
			orbit = rng:NextNumber(0.12, 0.4),
			size = rng:NextNumber(0.08, 0.17),
		}
	end

	-- luz que acompanha a bolha (só o dono, e só nas raras)
	if not isViewer and style.flash > 0 then
		local light = Instance.new("PointLight")
		light.Color = style.color
		light.Brightness = 1 + style.flash * 0.15
		light.Range = 6 + style.size * 2
		light.Shadows = false
		light.Parent = shell
	end

	-- faíscas (os outros só veem nas lendárias e míticas)
	if style.sparkle and (not isViewer or style.flash >= 4) then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Rate = 10 + style.flash * 2
		emitter.Lifetime = NumberRange.new(0.6, 1)
		emitter.Speed = NumberRange.new(0.5, 1.5)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Shape = Enum.ParticleEmitterShape.Sphere
		emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter.LightEmission = 1
		emitter.Color = sequenceFor(style)
		emitter.Parent = shell
	end

	local startTime = os.clock()
	local finished = false
	local connection
	local lastCenter = tip.WorldPosition

	local function finish(completed)
		if finished then return end
		finished = true
		if connection then connection:Disconnect() end
		container:Destroy()
		if onCancel then onCancel() end
	end

	-- rebenta a bolha onde ela estiver (com efeitos de quem soprou)
	local function popNow()
		if finished then return end
		local center = lastCenter
		finish(true)
		if not isViewer then
			BubbleFX.playPop(center, rarityName, true)
		end
	end

	connection = RunService.RenderStepped:Connect(function()
		if not tip:IsDescendantOf(workspace) then
			finish(false)
			return
		end

		local elapsed = if synchronizedStartAt
			then math.max(workspace:GetServerTimeNow() - synchronizedStartAt, 0)
			else os.clock() - startTime
		-- Usa a mesma curva triangular que o UI e o servidor usam para avaliar.
		local p = BlowConfig.fillProgress(elapsed, 1 / growTime)
		local eased = p

		-- tremor: aumenta à medida que a bolha se aproxima do tamanho máximo.
		-- Não oscilar o diâmetro: isso fazia a borda física desalinhar da zona julgada.
		local diameter = math.max(style.size * eased, 0.05)

		-- o centro fica logo acima da ponta, na direção da palhinha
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

		-- cores: arco-íris nas míticas, brilho suave de sabão nas outras
		if style.rainbow then
			shell.Color = hueColor(0.7)
			film.Color = hueColor(0.7, 0.15)
		else
			local isCommon = (style == STYLES.Common)
			film.Color = style.color:Lerp(hueColor(0.35), isCommon and 0.85 or 0.3)
		end

		-- reflexo virado para a câmara
		if camera then
			local cc = camera.CFrame
			local toward = (cc.UpVector * 0.55 - cc.RightVector * 0.5 - cc.LookVector * 0.65).Unit
			local g = math.max(diameter * 0.16, 0.05)
			glint.Size = Vector3.new(g, g, g)
			glint.Position = center + toward * (diameter * 0.46)
		end

		-- bolhinhas lá dentro
		local radius = diameter * 0.5
		for _, s in ipairs(insiders) do
			local a = elapsed * s.speed + s.phase
			local offset = Vector3.new(math.cos(a), math.sin(a * 1.31), math.sin(a * 0.77 + s.phase)) * (radius * s.orbit * 2)
			local sz = math.max(s.size * style.size * eased * 2, 0.05)
			s.part.Size = Vector3.new(sz, sz, sz)
			s.part.Position = center + offset
		end
		-- ao chegar ao máximo a bolha fica cheia, à espera que o jogador largue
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

-- Som + efeitos ao rebentar. isOwner = true só para quem soprou (efeitos locais).
function BubbleFX.playPop(position, rarityName, isOwner)
	local style = getStyle(rarityName)

	if isOwner then
		BubbleFX.lastPop = { position = position, time = os.clock() }
	end

	local anchor = Instance.new("Part")
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Position = position
	anchor.Parent = workspace
	Debris:AddItem(anchor, 3)

	-- sons: o dono ouve todas as notas, os outros só a primeira e mais baixinho
	local notes = isOwner and style.arp or { style.arp[1] }
	for i, speed in ipairs(notes) do
		task.delay((i - 1) * 0.09, function()
			if anchor.Parent then
				playSound(anchor, POP_SOUND, speed, isOwner and 1 or 0.5)
			end
		end)
	end

	if not isOwner then return end

	local extra = EXTRA_SOUNDS[rarityName]
	if extra and extra ~= "" then
		playSound(anchor, extra, 1, 1)
	end

	-- flash de luz
	if style.flash > 0 then
		local light = Instance.new("PointLight")
		light.Color = style.color
		light.Brightness = 0
		light.Range = 10 + style.flash * 3
		light.Shadows = false
		light.Parent = anchor
		TweenService:Create(light, TweenInfo.new(0.08), { Brightness = style.flash }):Play()
		task.delay(0.08, function()
			if light.Parent then
				TweenService:Create(light, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			end
		end)

		-- faíscas
		local emitter = Instance.new("ParticleEmitter")
		emitter.Rate = 0
		emitter.Lifetime = NumberRange.new(0.5, 1)
		emitter.Speed = NumberRange.new(8, 16)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Drag = 3
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.LightEmission = 1
		emitter.Color = sequenceFor(style)
		emitter.Parent = anchor
		emitter:Emit(8 + style.burst)
	end

	-- flash no ecrã e impulso de câmara (só tu vês)
	screenFlash(style.screenFlash, style.color:Lerp(Color3.new(1, 1, 1), 0.5))
	fovPunch(style.fov)

	-- onda de choque (Epic ou acima)
	if style.flash >= 2.5 then
		local ring = newBall(0.5, style.rainbow and hueColor(1) or style.color, 0.5, Enum.Material.Neon)
		ring.Position = position
		ring.Parent = workspace
		TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(9, 9, 9),
			Transparency = 1,
		}):Play()
		Debris:AddItem(ring, 0.6)
	end

	-- bolhinhas: metade explode para fora, metade sobe devagar como sabão
	for i = 1, style.burst do
		local size = rng:NextNumber(0.15, 0.4)
		local color = style.rainbow and Color3.fromHSV(rng:NextNumber(), 0.5, 1) or style.color
		local b = newBall(size, color, 0.35, Enum.Material.Glass)
		b.Position = position
		b.Parent = workspace

		if i % 2 == 0 then
			local t = rng:NextNumber(1.1, 1.7)
			local endPos = position + Vector3.new(rng:NextNumber(-2, 2), rng:NextNumber(3, 6), rng:NextNumber(-2, 2))
			TweenService:Create(b, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Position = endPos,
				Transparency = 1,
			}):Play()
			Debris:AddItem(b, t + 0.1)
		else
			local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(0.1, 1.2), rng:NextNumber(-1, 1))
			if dir.Magnitude < 0.05 then dir = Vector3.new(0, 1, 0) end
			local t = rng:NextNumber(0.5, 0.9)
			TweenService:Create(b, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = position + dir.Unit * rng:NextNumber(2, 5),
				Transparency = 1,
				Size = b.Size * 0.3,
			}):Play()
			Debris:AddItem(b, t + 0.1)
		end
	end
end

return BubbleFX