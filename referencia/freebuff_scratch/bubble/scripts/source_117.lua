ça
local function computeTarget(head)
	local offset = tool:GetAttribute("MouthOffset")
	if typeof(offset) ~= "Vector3" then offset = DEFAULT_OFFSET end
	local pitch = num("MouthPitch", DEFAULT_PITCH)
	local yaw = num("MouthYaw", DEFAULT_YAW)
	local flip = tool:GetAttribute("FlipEnd")
	if typeof(flip) ~= "boolean" then flip = DEFAULT_FLIP end

	local face = head:FindFirstChild("FaceFrontAttachment")
	local basePos = face and face.Position or Vector3.new(0, 0, -head.Size.Z / 2)
	local mouthPoint = basePos + offset

	-- dire