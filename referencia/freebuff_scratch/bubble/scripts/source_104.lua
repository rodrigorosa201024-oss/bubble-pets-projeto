º sopro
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

-- Come