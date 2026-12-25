ão aceita novo sopro antes disto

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

	-- rebenta a bolha visualmente no s