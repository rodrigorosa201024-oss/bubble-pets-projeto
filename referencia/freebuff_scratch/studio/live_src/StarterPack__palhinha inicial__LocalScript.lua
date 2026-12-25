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
local sessionStart = nil   -- timestamp sincronizado do servidor no início do sopro
local activeBubble = nil   -- controller da bolha (.pop() rebenta onde estiver)
local startBlow -- forward declaration para retomar assim que o release terminar
local releasePending = false -- serializa release -> próximo prepare, sem cooldown
local queuedStart = false
local startRequestPending = false
local blowToken = 0        -- invalida o limite de segurança quando a bolha acaba

-- Largar: rebenta a bolha onde ela estiver e entrega o resultado ao servidor.
local function finishBubble()
	blowToken += 1 -- cancela o limite de segurança deste sopro
	local bubble = activeBubble
	activeBubble = nil

	-- Avalia o último tempo efetivamente mostrado no frame, não um tempo mais
	-- recente que a bolha ainda não teve oportunidade de desenhar.
	local elapsed = sessionStart and PrecisionUI.getDisplayedElapsed() or 0
	local rimProgressOffset = sessionStart and PrecisionUI.getRimProgressOffset() or 0
	local hadSession = sessionStart ~= nil
	sessionStart = nil
	holding = false

	if not hadSession and not bubble then return end

	-- o marcador volta ao modo descanso
	PrecisionUI.endSession()

	-- rebenta a bolha visualmente no sítio exato onde ela está
	if bubble then
		bubble.pop()
	end

	-- o servidor mede a precisão com o mesmo relógio que animou o enchimento
	releasePending = true
	task.spawn(function()
		local ok, result = pcall(function()
			return releaseFunction:InvokeServer(elapsed, rimProgressOffset)
		end)
		releasePending = false
		if ok and typeof(result) == "table" then
			PrecisionUI.showResult(result.quality)
		end

		-- Se o jogador já começou a segurar outra vez enquanto o release
		-- estava a chegar ao servidor, inicia-a assim que a sessão anterior fechar.
		if queuedStart and pressActive then
			queuedStart = false
			task.defer(startBlow)
		else
			queuedStart = false
		end
	end)
end

-- Premir: a bolha começa a crescer JÁ (o servidor sorteia antecipadamente).
startBlow = function()
	pressActive = true
	if holding or startRequestPending then return end
	if releasePending then
		queuedStart = true
		return
	end

	startRequestPending = true
	local ok, config = pcall(function()
		return prepareFunction:InvokeServer()
	end)
	startRequestPending = false
	if not ok or typeof(config) ~= "table" then
		return -- o servidor recusou (troca pendente, sem personagem...)
	end

	holding = true
	sessionStart = config.startedAt or workspace:GetServerTimeNow()
	PrecisionUI.beginSession(config)

	-- o jogador já tinha largado enquanto o servidor respondia: resolve logo
	if not pressActive then
		finishBubble()
		return
	end

	activeBubble = BubbleFX.spawnBubble(tip, config.visual, 1 / config.speed,
		nil,          -- a bolha NUNCA rebenta sozinha: só quando o jogador larga
		finishBubble, -- a palhinha desapareceu a meio: entrega à mesma
		false,
		config.startedAt
	)

	-- limite de segurança: se o jogador segurar para sempre sem largar,
	-- o sopro acaba sozinho (o servidor faz o mesmo)
	blowToken += 1
	local myToken = blowToken
	task.delay(BlowConfig.SESSION_TIMEOUT + 0.1, function()
		if myToken == blowToken and (holding or activeBubble) then
			finishBubble()
		end
	end)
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