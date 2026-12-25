ão para a boca
	local blend = math.max(num("MouthBlend", DEFAULT_BLEND), 0.01)
	local t0 = os.clock()
	while true do
		if myToken ~= equipToken or not weld or not weld.Parent then return end
		local a = math.clamp((os.clock() - t0) / blend, 0, 1)
		a = a * a * (3 - 2 * a)
		weld.C0 = startRel:Lerp(computeTarget(head), a)
		if a >= 1 then break end
		RunService.Heartbeat:Wait()
	end

	settled = true
	update()
end)

tool.Unequipped:Connect(function()
	equipToken += 1
	removeWeld()
end)

for _, name in ipairs({ "StrawAxis", "MouthOffset", "MouthPitch", "MouthYaw", "FlipEnd" }) do
	tool:GetAttributeChangedSignal(name):Connect(update)
end_B