é quem decide).
function PrecisionConfig.markerPos(t, speed)
	local phase = (t * speed) % 2
	return 1 - math.abs(1 - phase)
end

-- Velocidade e tamanho da zona para um dado streak.
-- upgrades (RESERVADO para melhorias futuras 