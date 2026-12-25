Á (o servidor sorteia antecipadamente).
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

	-- o jogador j