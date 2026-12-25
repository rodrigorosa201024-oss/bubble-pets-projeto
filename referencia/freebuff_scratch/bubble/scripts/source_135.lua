Á.
prepareFunction.OnServerInvoke = function(player)
	-- uma bolha de cada vez, com pausa entre bolhas
	local now = os.clock()
	if sessions[player] then return nil end
	local last = lastBlow[player]
	if last and now - last < BlowConfig.BLOW_COOLDOWN then return nil end

	-- enquanto h