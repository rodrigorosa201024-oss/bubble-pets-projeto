ão. A bolha cresce enquanto o jogador segura.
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
-- A barra N