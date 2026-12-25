é o comprimento da palhinha
local function getAxis()
	local s = handle.Size
	local mode = tool:GetAttribute("StrawAxis")
	if typeof(mode) == "string" then
		mode = string.upper(mode)
		if mode == "X" then return Vector3.new(1, 0, 0), s.X end
		if mode == "Y" then return Vector3.new(0, 1, 0), s.Y end
		if mode == "Z" then return Vector3.new(0, 0, 1), s.Z end
	end
	-- Auto: o lado mais comprido
	if s.X >= s.Y and s.X >= s.Z then
		return Vector3.new(1, 0, 0), s.X
	elseif s.Y >= s.Z then
		return Vector3.new(0, 1, 0), s.Y
	else
		return Vector3.new(0, 0, 1), s.Z
	end
end

local function rotLook(dir)
	local up = Vector3.new(0, 1, 0)
	if math.abs(dir.Unit.Y) > 0.99 then
		up = Vector3.new(0, 0, 1)
	end
	return CFrame.lookAt(Vector3.zero, dir, up)
end

-- posi