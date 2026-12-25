ão se perder
task.spawn(function()
	while true do
		task.wait(1)
		for player, session in pairs(sessions) do
			if os.clock() - session.startedAt > BlowConfig.SESSION_TIMEOUT then
				resolveRelease(player, BlowConfig.GROW_TIME)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastRequest[player] = nil
	lastBlow[player] = nil
	sessions[player] = nil
	pendingSwap[player] = nil
	streaks[player] = nil
	coinPools[player] = nil
	blowsSincePet[player] = nil
end)