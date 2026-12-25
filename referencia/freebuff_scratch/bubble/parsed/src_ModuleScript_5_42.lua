-- PrecisionUI (só cliente): barra de sopro de precisão.
-- A barra fica sempre no ecrã enquanto a palhinha está equipada:
-- show() ao equipar, hide() ao largar, beginSession(config) ao PREMIR
-- (a bolha cresce enquanto se segura), endSession() ao LARGAR,
-- showResult(quality) para o feedback depois do servidor responder.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UIStyle = require(script.Parent:WaitForChild("UIStyle"))
local BlowConfig = require(script.Parent:WaitForChild("BlowConfig"))

local C = UIStyle.Colors
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local PrecisionUI = {}

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "PrecisionBar"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local card = UIStyle.panel(gui, {
	top = C.Aqua, bottom = C.Blue, radius = 24, border = 4,
	anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -96), size = UDim2.fromOffset(500, 96),
})
card.Visible = false
UIStyle.gloss(card)

local hint = UIStyle.label(card, {
	Position = UDim2.new(0, 14, 0, 4), Size = UDim2.new(1, -124, 0, 22),
	TextSize = 16, Text = "Hold to blow, release in the zone!",
	TextXAlignment = Enum.TextXAlignment.Left,
})

-- pílula do streak (mesmo estilo da pílula das moedas do inventário)
local streakPill = UIStyle.panel(card, {
	top = C.Sun, bottom = C.Orange, radius = 16, border = 2,
	anchor = Vector2.new(1, 0), position = UDim2.new(1, -12, 0, 4), size = UDim2.fromOffset(100, 26),
})
local streakLabel = UIStyle.label(streakPill, {
	Size = UDim2.fromScale(1, 1), TextSize = 16, Text = "🔥 0",
})

-- "água" por onde o marcador passa (mesmo estilo da água do inventário)
local track = Instance.new("Frame")
track.Position = UDim2.new(0, 12, 0, 32)
track.Size = UDim2.new(1, -24, 0, 48)
track.BorderSizePixel = 0
track.Parent = card
UIStyle.corner(track, 20)
UIStyle.gradient(track, C.Aqua, C.Ocean)
UIStyle.stroke(track, C.Foam, 3, 0.35)

-- zona de acerto (menta, como os botões do inventário)
local zone = Instance.new("Frame")
zone.Size = UDim2.fromScale(1, 1)
zone.BorderSizePixel = 0
zone.Parent = track
UIStyle.corner(zone, 14)
UIStyle.gradient(zone, UIStyle.lighten(C.Mint, 0.3), C.Mint)
UIStyle.stroke(zone, C.Foam, 2, 0.2)

-- centro da zona: "perfect"
local perfectZone = Instance.new("Frame")
perfectZone.AnchorPoint = Vector2.new(0.5, 0)
perfectZone.Position = UDim2.fromScale(0.5, 0)
perfectZone.Size = UDim2.fromScale(BlowConfig.PERFECT_RATIO, 1)
perfectZone.BorderSizePixel = 0
perfectZone.ZIndex = 2
perfectZone.Parent = zone
UIStyle.corner(perfectZone, 12)
UIStyle.gradient(perfectZone, UIStyle.lighten(C.Sun, 0.35), C.Sun)
UIStyle.stroke(perfectZone, C.Foam, 2, 0.25)

-- marcador que vai e volta
local marker = Instance.new("Frame")
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Position = UDim2.fromScale(0, 0.5)
marker.Size = UDim2.new(0, 9, 1, -8)
marker.BackgroundColor3 = C.Foam
marker.BorderSizePixel = 0
marker.ZIndex = 4
marker.Parent = track
UIStyle.corner(marker, UDim.new(1, 0))
UIStyle.stroke(marker, C.Ocean, 2)

-- aviso do resultado (PERFECT / GOOD / MISS)
local resultLabel = UIStyle.label(gui, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -200),
	Size = UDim2.fromOffset(400, 54),
	Font = Enum.Font.FredokaOne,
	TextSize = 44,
	Visible = false,
})

-- ===== streak da pílula =====
local function refreshStreak()
	streakLabel.Text = "🔥 " .. tostring(player:GetAttribute("Streak") or 0)
end
player:GetAttributeChangedSignal("Streak"):Connect(refreshStreak)
refreshStreak()

-- ===== animação do marcador =====
-- fora de um sopro, o marcador continua a passear (a barra nunca "morre").
-- Usa a velocidade base para nunca parecer mais lento do que um sopro a sério.
local IDLE_SPEED = BlowConfig.BASE_SPEED
local session = nil -- { startedAt, speed } enquanto dura um sopro

RunService.RenderStepped:Connect(function()
	if session then
		local t = os.clock() - session.startedAt
		marker.Position = UDim2.fromScale(BlowConfig.markerPos(t, session.speed), 0.5)
	else
		marker.Position = UDim2.fromScale(BlowConfig.markerPos(os.clock(), IDLE_SPEED), 0.5)
	end
end)

-- ===== API =====
local sessionToken = 0
local zoneShown = false -- a zona já foi posicionada por um sopro (ou pelo descanso)

-- Mostra a barra (chamado ao equipar a palhinha)
function PrecisionUI.show()
	if not zoneShown then
		-- zona de descanso ao centro, para a barra não ficar vazia antes do 1.º sopro
		zone.Position = UDim2.fromScale(0.5 - BlowConfig.BASE_ZONE_HALF, 0)
		zone.Size = UDim2.fromScale(BlowConfig.BASE_ZONE_HALF * 2, 1)
		zone.Visible = true
	end
	card.Visible = true
end

-- Esconde a barra (chamado ao largar a palhinha)
function PrecisionUI.hide()
	sessionToken += 1
	session = nil
	zoneShown = false
	zone.Visible = false
	resultLabel.Visible = false
	card.Visible = false
end

-- Começa um sopro (chamado ao PREMIR): a zona surge e o marcador passa a
-- seguir a velocidade da sessão. A bolha cresce enquanto o jogador segura.
-- config = { speed, zoneCenter, zoneHalf } (devolvido pelo servidor)
function PrecisionUI.beginSession(config)
	sessionToken += 1

	zone.Position = UDim2.fromScale(math.clamp(config.zoneCenter - config.zoneHalf, 0, 1), 0)
	zone.Size = UDim2.fromScale(config.zoneHalf * 2, 1)
	zone.Visible = true
	zoneShown = true
	resultLabel.Visible = false
	card.Visible = true

	session = { startedAt = os.clock(), speed = config.speed }
end

-- Termina o sopro (chamado ao LARGAR): o marcador volta ao modo descanso.
function PrecisionUI.endSession()
	session = nil
end

-- Feedback do resultado: "perfect" / "good" / "miss" / nil (volta ao descanso).
-- A barra NÃO desaparece: fica no ecrã até o jogador largar a palhinha.
-- A zona verde também fica visível (só muda de sítio no próximo sopro).
function PrecisionUI.showResult(quality)
	local token = sessionToken

	local text, color
	if quality == "perfect" then
		text, color = "PERFECT!", C.Mint
	elseif quality == "good" then
		text, color = "GOOD!", C.Sun
	elseif quality == "miss" then
		text, color = "MISS!", C.Coral
	end

	if text then
		resultLabel.Text = text
		resultLabel.TextColor3 = color
		resultLabel.Visible = true
	end

	task.delay(0.6, function()
		if token ~= sessionToken then return end
		resultLabel.Visible = false
	end)
end

return PrecisionUI