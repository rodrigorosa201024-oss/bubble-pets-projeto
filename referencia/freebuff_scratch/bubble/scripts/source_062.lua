ão na boca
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
	-- largou a palhinha a meio de um sopro: entrega o resultado 