ão centralizados no BlowConfig.
local REQUEST_COOLDOWN = 0.25 -- pausa entre pedidos de UI (equip/sell/troca)

local function getOrCreate(className, name)
	local obj = ReplicatedStorage:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = ReplicatedStorage
	end
	return obj
end

local prepareFunction = getOrCreate("RemoteFunction", "BubblePrepare") -- cliente -> servidor: "premi" (sorteio j