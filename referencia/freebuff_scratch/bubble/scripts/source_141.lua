ógio
-- que animou o marcador no cliente (portanto bate com o que o jogador viu).
local function resolveRelease(player, elapsed)
	local session = sessions[player]
	if not session then return nil end
	sessions[player] = nil
	lastBlow[player] = os.clock()

	-- valores imposs