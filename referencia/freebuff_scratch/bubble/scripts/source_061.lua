ão real
	local waited = 0
	while track.Length == 0 and waited < 5 do
		waited += task.wait()
	end

	-- a tool foi largada enquanto carregava
	if animationTrack ~= track then return end

	if track.Length == 0 then
		warn("N