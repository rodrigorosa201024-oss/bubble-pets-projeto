á agora
	local startRel = head.CFrame:ToObjectSpace(handle.CFrame)
	if grip then grip:Destroy() end

	weld = Instance.new("Weld")
	weld.Name = "MouthWeld"
	weld.Part0 = head
	weld.Part1 = handle
	weld.C0 = startRel
	weld.C1 = CFrame.new()
	weld.Parent = handle
	weldHead = head

	-- desliza da m