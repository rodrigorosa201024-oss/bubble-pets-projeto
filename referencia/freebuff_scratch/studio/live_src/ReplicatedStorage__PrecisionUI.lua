-- PrecisionUI (só cliente): a bolha cresce e encolhe enquanto seguras; larga
-- quando ela atinge o anel certo. Substitui a barra horizontal por um visual
-- que é literalmente o que estás a fazer no jogo: soprar uma bolha.
--
-- A bolha e o servidor usam a mesma curva triangular do BlowConfig. Os aros
-- mostram a tolerância aplicada ao progresso 0..1, tanto ao crescer como ao encolher.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local UIStyle = require(script.Parent:WaitForChild("UIStyle"))
local BlowConfig = require(script.Parent:WaitForChild("BlowConfig"))

local C = UIStyle.Colors
local WHITE = Color3.new(1, 1, 1)
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local rng = Random.new()

local PrecisionUI = {}

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "PrecisionBar"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local card = UIStyle.panel(gui, {
	top = C.Aqua, bottom = C.Blue, radius = 28, border = 4,
	anchor = Vector2.new(1, 1), position = UDim2.new(1, -20, 1, -20), size = UDim2.fromOffset(270, 285),
})
card.Visible = false
card.ClipsDescendants = false
UIStyle.gloss(card)

local hint = UIStyle.label(card, {
	Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -112, 0, 34),
	TextSize = 14, TextWrapped = true, Text = "Hold, then release at the ring!", 
	TextXAlignment = Enum.TextXAlignment.Left,
})

local streakPill = UIStyle.panel(card, {
	top = C.Sun, bottom = C.Orange, radius = 16, border = 2,
	anchor = Vector2.new(1, 0), position = UDim2.new(1, -8, 0, 6), size = UDim2.fromOffset(92, 26),
})
UIStyle.gloss(streakPill)
local streakLabel = UIStyle.label(streakPill, {
	Size = UDim2.fromScale(1, 1), TextSize = 16, Text = "🔥 0", ZIndex = 3,
})

-- ===== Arena circular onde a bolha cresce e encolhe =====
local arena = Instance.new("Frame")
arena.AnchorPoint = Vector2.new(0.5, 0)
arena.Position = UDim2.new(0.5, 0, 0, 46)
arena.Size = UDim2.new(1, -36, 1, -64)
arena.BackgroundTransparency = 1
arena.Parent = card

local aspect = Instance.new("UIAspectRatioConstraint")
aspect.AspectRatio = 1
aspect.Parent = arena

-- "água" de fundo, para a bolha ter contra o que se destacar
local pool = Instance.new("Frame")
pool.AnchorPoint = Vector2.new(0.5, 0.5)
pool.Position = UDim2.fromScale(0.5, 0.5)
pool.Size = UDim2.fromScale(1, 1)
pool.BorderSizePixel = 0
pool.ZIndex = 1
pool.Parent = arena
UIStyle.corner(pool, UDim.new(0.5, 0))
UIStyle.gradient(pool, C.Ocean, C.Aqua, 90)
UIStyle.stroke(pool, C.Foam, 3, 0.4)

-- anel "Good" (banda verde-menta, grossa, à volta do raio-alvo)
local goodRing = Instance.new("Frame")
goodRing.AnchorPoint = Vector2.new(0.5, 0.5)
goodRing.Position = UDim2.fromScale(0.5, 0.5)
goodRing.BackgroundTransparency = 1
goodRing.ZIndex = 2
goodRing.Parent = arena
local goodStroke = Instance.new("UIStroke")
goodStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
goodStroke.BorderStrokePosition = Enum.BorderStrokePosition.Center
goodStroke.Color = C.Mint
goodStroke.Transparency = 0.15
goodStroke.Parent = goodRing
UIStyle.corner(goodRing, UDim.new(0.5, 0))

-- anel "Perfect" (banda fina, dourada, dentro do anel Good)
local perfectRing = Instance.new("Frame")
perfectRing.AnchorPoint = Vector2.new(0.5, 0.5)
perfectRing.Position = UDim2.fromScale(0.5, 0.5)
perfectRing.BackgroundTransparency = 1
perfectRing.ZIndex = 3
perfectRing.Parent = arena
local perfectStroke = Instance.new("UIStroke")
perfectStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
perfectStroke.BorderStrokePosition = Enum.BorderStrokePosition.Center
perfectStroke.Color = C.Sun
perfectStroke.Transparency = 0
perfectStroke.Parent = perfectRing
UIStyle.corner(perfectRing, UDim.new(0.5, 0))

-- ===== A bolha que cresce (o verdadeiro indicador) =====
local bubbleGlow = Instance.new("Frame") -- halo suave atrás, acompanha o tamanho
bubbleGlow.AnchorPoint = Vector2.new(0.5, 0.5)
bubbleGlow.Position = UDim2.fromScale(0.5, 0.5)
bubbleGlow.BackgroundColor3 = WHITE
bubbleGlow.BackgroundTransparency = 0.75
bubbleGlow.BorderSizePixel = 0
bubbleGlow.ZIndex = 4
bubbleGlow.Parent = arena
UIStyle.corner(bubbleGlow, UDim.new(0.5, 0))

local bubble = Instance.new("Frame")
bubble.AnchorPoint = Vector2.new(0.5, 0.5)
bubble.Position = UDim2.fromScale(0.5, 0.5)
bubble.BackgroundColor3 = WHITE
bubble.BorderSizePixel = 0
bubble.ZIndex = 5
bubble.Parent = arena
UIStyle.corner(bubble, UDim.new(0.5, 0))

local bubbleGradient = Instance.new("UIGradient")
bubbleGradient.Color = ColorSequence.new(UIStyle.lighten(C.Aqua, 0.75), UIStyle.lighten(C.Blue, 0.3))
bubbleGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.3),
	NumberSequenceKeypoint.new(1, 0.68),
})
bubbleGradient.Rotation = 55
bubbleGradient.Parent = bubble

-- Contorno preto visível da bolha. Os anéis compensam a sua espessura
-- para que o instante de contacto corresponda exatamente à classificação.
local bubbleRim = Instance.new("UIStroke")
bubbleRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
bubbleRim.BorderStrokePosition = Enum.BorderStrokePosition.Outer
bubbleRim.Thickness = 3
bubbleRim.Transparency = 0
bubbleRim.Color = Color3.new(0, 0, 0)
bubbleRim.Parent = bubble

-- reflexo de vidro, como nas outras bolhas do jogo
local shine = Instance.new("Frame")
shine.AnchorPoint = Vector2.new(0.5, 0.5)
shine.Position = UDim2.fromScale(0.32, 0.26)
shine.Size = UDim2.fromScale(0.26, 0.14)
shine.Rotation = -35
shine.BackgroundColor3 = WHITE
shine.BackgroundTransparency = 0.35
shine.BorderSizePixel = 0
shine.ZIndex = 6
shine.Parent = bubble
UIStyle.corner(shine, UDim.new(0.5, 0))

local bubbleScale = Instance.new("UIScale") -- para os "punches" de acerto
bubbleScale.Parent = bubble

-- aviso do resultado
local resultLabel = UIStyle.label(gui, {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -20, 1, -317),
	Size = UDim2.fromOffset(230, 44),
	Font = Enum.Font.FredokaOne,
	TextSize = 32,
	TextXAlignment = Enum.TextXAlignment.Right,
	Visible = false,
})
local resultScale = Instance.new("UIScale")
resultScale.Parent = resultLabel

-- ===== streak da pílula =====
local function refreshStreak()
	streakLabel.Text = "🔥 " .. tostring(player:GetAttribute("Streak") or 0)
end
player:GetAttributeChangedSignal("Streak"):Connect(refreshStreak)
refreshStreak()

-- ===== posicionar os anéis Good/Perfect a partir dos MESMOS números de sempre =====
-- config.zoneCenter / config.zoneHalf continuam a ser frações 0..1, só que agora
-- representam um RAIO em vez de uma posição horizontal.
local activeZoneCenter, activeZoneHalf

local function setRings(zoneCenter, zoneHalf)
	activeZoneCenter, activeZoneHalf = zoneCenter, zoneHalf
	local arenaWidth = arena.AbsoluteSize.X
	local perfectHalf, goodHalf = BlowConfig.getScoreThresholds(zoneHalf)

	-- O centro dos anéis representa o progresso-alvo. O servidor classifica
	-- separadamente o progresso da borda exterior da bolha (incluindo o contorno).
	local diameter = math.clamp(zoneCenter, 0, 1)
	goodRing.Size = UDim2.fromScale(diameter, diameter)

	-- A largura do stroke converte o limite +/-half do classificador em
	-- banda visual radial: strokeThickness = half * largura da arena.
	goodStroke.Thickness = goodHalf * arenaWidth
	perfectRing.Size = UDim2.fromScale(diameter, diameter)
	perfectStroke.Thickness = perfectHalf * arenaWidth
end

arena:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if activeZoneCenter and activeZoneHalf then
		setRings(activeZoneCenter, activeZoneHalf)
	end
end)

-- ===== crescimento/encolhimento: sincronizado com o relógio do servidor =====
local session = nil -- { startedAt (GetServerTimeNow), speed }
local lastDisplayedElapsed = 0

RunService.RenderStepped:Connect(function()
	local progress = 0.08
	if session then
		lastDisplayedElapsed = math.max(workspace:GetServerTimeNow() - session.startedAt, 0)
		progress = BlowConfig.fillProgress(lastDisplayedElapsed, session.speed)
	end

	bubble.Size = UDim2.fromScale(progress, progress)
	bubbleGlow.Size = UDim2.fromScale(progress * 1.15, progress * 1.15)
end)

-- ===== efeitos de acerto/falha =====
local bubblePunchToken = 0
local bubblePunchTweens = {}

local function resetBubblePunch()
	bubblePunchToken += 1
	for _, tween in ipairs(bubblePunchTweens) do
		tween:Cancel()
	end
	table.clear(bubblePunchTweens)
	bubbleScale.Scale = 1
end

local function punch(peak, time)
	resetBubblePunch()
	local token = bubblePunchToken
	local punchTween = TweenService:Create(bubbleScale, TweenInfo.new(time * 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = peak })
	table.insert(bubblePunchTweens, punchTween)
	punchTween:Play()
	task.delay(time * 0.35, function()
		if token ~= bubblePunchToken then return end
		local settleTween = TweenService:Create(bubbleScale, TweenInfo.new(time * 0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
		table.insert(bubblePunchTweens, settleTween)
		settleTween:Play()
	end)
end

local function burstRing(color, fromSize)
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = fromSize
	ring.BackgroundTransparency = 1
	ring.ZIndex = 7
	ring.Parent = arena
	UIStyle.corner(ring, UDim.new(0.5, 0))
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Thickness = 5
	stroke.Parent = ring

	TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(1.5, 1.5),
	}):Play()
	TweenService:Create(stroke, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.5)
end

local function sparkBurst(color, count)
	for _ = 1, count do
		local s = Instance.new("Frame")
		s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Position = UDim2.fromScale(0.5, 0.5)
		s.Size = UDim2.new(0, 7, 0, 7)
		s.BackgroundColor3 = color
		s.BorderSizePixel = 0
		s.ZIndex = 8
		s.Parent = arena
		UIStyle.corner(s, UDim.new(0.5, 0))

		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(40, 90)
		TweenService:Create(s, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0.5 + math.cos(angle) * 0.01 * dist, 0.5 + math.sin(angle) * 0.01 * dist),
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 2, 0, 2),
		}):Play()
		Debris:AddItem(s, 0.5)
	end
end

local function poofBubble()
	-- a bolha "murcha" sem brilho, em vez de rebentar em festa
	TweenService:Create(bubble, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(bubbleGlow, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(shine, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
	task.delay(0.3, function()
		bubble.BackgroundTransparency = 0
		bubbleGlow.BackgroundTransparency = 0.75
		shine.BackgroundTransparency = 0.35
	end)
end

-- ===== API (assinaturas iguais às de antes) =====
local sessionToken = 0
local zoneShown = false

function PrecisionUI.show()
	if not zoneShown then
		setRings(0.5, BlowConfig.BASE_ZONE_HALF)
	end
	card.Visible = true
end

function PrecisionUI.hide()
	sessionToken += 1
	session = nil
	zoneShown = false
	resultLabel.Visible = false
	card.Visible = false
end

function PrecisionUI.beginSession(config)
	sessionToken += 1
	-- Não deixar o punch do resultado anterior alterar o tamanho visível da
	-- bolha: o servidor avalia o progresso real, sem essa escala decorativa.
	resetBubblePunch()

	setRings(config.zoneCenter, config.zoneHalf)
	zoneShown = true
	resultLabel.Visible = false
	card.Visible = true

	lastDisplayedElapsed = 0
	session = {
		startedAt = config.startedAt or workspace:GetServerTimeNow(),
		speed = config.speed,
	}
end

function PrecisionUI.endSession()
	session = nil
end

-- Retorna o instante e a expansão normalizada da borda exterior do contorno.
-- O diâmetro do stroke cresce 3 px para fora em cada lado: total 2 * thickness.
function PrecisionUI.getDisplayedElapsed()
	return lastDisplayedElapsed
end

function PrecisionUI.getRimProgressOffset()
	local arenaWidth = arena.AbsoluteSize.X
	if arenaWidth <= 0 then return 0 end
	return (2 * bubbleRim.Thickness) / arenaWidth
end

function PrecisionUI.showResult(quality)
	local token = sessionToken

	local text, color
	if quality == "perfect" then
		text, color = "PERFECT!", C.Sun
		punch(1.3, 0.4)
		burstRing(C.Sun, bubble.Size)
		sparkBurst(C.Sun, 12)
	elseif quality == "good" then
		text, color = "GOOD!", C.Mint
		punch(1.15, 0.35)
		burstRing(C.Mint, bubble.Size)
		sparkBurst(C.Mint, 6)
	elseif quality == "miss" then
		text, color = "MISS!", C.Coral
		poofBubble()
	end

	if text then
		resultLabel.Text = text
		resultLabel.TextColor3 = color
		resultLabel.Visible = true
		resultScale.Scale = 0.6
		TweenService:Create(resultScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end

	task.delay(0.6, function()
		if token ~= sessionToken then return end
		resultLabel.Visible = false
	end)
end

return PrecisionUI