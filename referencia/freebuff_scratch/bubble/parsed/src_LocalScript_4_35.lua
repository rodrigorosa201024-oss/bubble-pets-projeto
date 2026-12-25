local tool = script.Parent
local handle = tool:WaitForChild("Handle")
local tip = handle:WaitForChild("BubbleTip")

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BubbleFX = require(ReplicatedStorage:WaitForChild("BubbleFX"))
local BlowConfig = require(ReplicatedStorage:WaitForChild("BlowConfig"))
local PrecisionUI = require(ReplicatedStorage:WaitForChild("PrecisionUI"))
local prepareFunction = ReplicatedStorage:WaitForChild("BubblePrepare")
local releaseFunction = ReplicatedStorage:WaitForChild("BubbleRelease")

-- ID da animação (se publicares uma animação nova, troca aqui)
local ANIMATION_ID = "rbxassetid://98456842603271"

-- A animação congela este tempo (em segundos) antes do fim,
-- ficando parada na pose final (mão na boca)
local FREEZE_MARGIN = 0.05

local animationTrack = nil
local freezeConn = nil

local holding = false      -- true enquanto a bolha está a crescer (botão premido)
local pressActive = false  -- true enquanto o botão está premido
local sessionStart = nil   -- os.clock() do início do sopro (o mesmo relógio do marcador)
local activeBubble = nil   -- controller da bolha (.pop() rebenta onde estiver)
local cooldownUntil = 0    -- não aceita novo sopro antes disto

-- Largar: rebenta a bolha onde ela estiver e entrega o resultado ao servidor.
local function finishBubble()
	local bubble = activeBubble
	activeBubble = nil

	local elapsed = sessionStart and (os.clock() - sessionStart) or 0
	local hadSession = sessionStart ~= nil
	sessionStart = nil
	holding = false
	cooldownUntil = os.clock() + BlowConfig.BLOW_COOLDOWN

	if not hadSession and not bubble then return end

	-- o marcador volta ao modo descanso
	PrecisionUI.endSession()

	-- rebenta a bolha visualmente no sítio exato onde ela está
	if bubble then
		bubble.pop()
	end

	-- o servidor mede a precisão com o MESMO tempo que animou o marcador
	task.spawn(function()
		local ok, result = pcall(function()
			return releaseFunction:InvokeServer(elapsed)
		end)
		if ok and typeof(result) == "table" then
			PrecisionUI.showResult(result.quality)
		end
	end)
end

-- Premir: a bolha começa a crescer JÁ (o servidor sorteia antecipadamente).
local function startBlow()
	if holding or os.clock() < cooldownUntil then return end
	pressActive = true

	local ok, config = pcall(function()
		return prepareFunction:InvokeServer()
	end)
	if not ok or typeof(config) ~= "table" then
		return -- o servidor recusou (troca pendente, cooldown, sem personagem...)
	end

	holding = true
	sessionStart = os.clock()
	PrecisionUI.beginSession(config)

	-- o jogador já tinha largado enquanto o servidor respondia: resolve logo
	if not pressActive then
		finishBubble()
		return
	end

	activeBubble = BubbleFX.spawnBubble(tip, config.visual, BlowConfig.GROW_TIME,
		finishBubble, -- a bolha chegou ao tamanho máximo: rebenta sozinha
		finishBubble  -- a palhinha desapareceu a meio: entrega à mesma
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

	-- espera a animação carregar para saber a duração real
	local waited = 0
	while track.Length == 0 and waited < 5 do
		waited += task.wait()
	end

	-- a tool foi largada enquanto carregava
	if animationTrack ~= track then return end

	if track.Length == 0 then
		warn("Não foi possível carregar a animação: " .. ANIMATION_ID)
		return
	end

	track:Play(0.1)

	-- congela a animação mesmo antes de ela acabar, com a mão na boca
	local freezeAt = math.max(track.Length - FREEZE_MARGIN, 0)
	freezeConn = RunService.Heartbeat:Connect(function()
		if track.TimePosition >= freezeAt then
			freezeConn:Disconnect()
			freezeConn = nil
			track:AdjustSpeed(0)
		end
	end)
end)

tool.Unequipped:Connect(function()
	stopAnimation()
	PrecisionUI.hide()
	-- largou a palhinha a meio de um sopro: entrega o resultado à mesma
	if holding or activeBubble then
		finishBubble()
	end
end)

tool.Activated:Connect(startBlow)    -- premir: a bolha começa a crescer

tool.Deactivated:Connect(function() -- largar: a bolha rebenta
	pressActive = false
	if holding or activeBubble then
		finishBubble()
	end
end)