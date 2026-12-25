ério.
local IDLE_SPEED = BlowConfig.BASE_SPEED
local session = nil -- { startedAt, speed } enquanto dura um sopro

RunService.RenderStepped:Connect(function()
	if session then
		local t = os.clock() - session.startedAt
		marker.Position = UDim2.fromScale(BlowConfig.markerPos(t, session.speed), 0.5)
	else
		marker.Position = UDim2.fromScale(BlowConfig.markerPos(os.clock(), IDLE_SPEED), 0.5)
	end
end)

-- ===== API =====
local sessionToken = 0
local zoneShown = false -- a zona j