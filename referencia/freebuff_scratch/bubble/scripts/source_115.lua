á na boca
local equipToken = 0

local function num(name, default)
	local v = tool:GetAttribute(name)
	return typeof(v) == "number" and v or default
end

-- eixo do Handle que 