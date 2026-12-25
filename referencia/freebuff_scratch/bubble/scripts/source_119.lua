ço do Handle)

	local rot = rotLook(D) * rotLook(u):Inverse()
	return CFrame.new(mouthPoint) * rot * CFrame.new(-tipLocal)
end

local function update()
	if settled and weld and weld.Parent and weldHead then
		weld.C0 = computeTarget(weldHead)
		weld.C1 = CFrame.new()
	end
end

local function removeWeld()
	settled = false
	weldHead = nil
	if weld then
		weld:Destroy()
		weld = nil
	end
end

tool.Equipped:Connect(function()
	equipToken += 1
	local myToken = equipToken
	removeWeld()

	local character = tool.Parent
	if not character then return end
	local head = character:FindFirstChild("Head")
	if not head then return end

	-- a palhinha fica na m