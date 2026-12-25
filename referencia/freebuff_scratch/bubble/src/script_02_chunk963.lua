-- PetUtil: funções partilhadas entre o jogo (PetClient) e o inventário (InventoryController).
local PetUtil = {}

-- Clona o modelo do pet e deixa-o só visual:
-- tudo anchored, sem colisões, sem luzes/scripts/sons (poupa performance).
--
-- Se o modelo tiver o Attribute "FacingYaw" (graus), roda o pet DENTRO da bolha:
--   0   = o pet olha para +Z do modelo (para quem está atrás do jogador)
--   180 = o pet olha para o lado contrário
-- Se vires o dragão de costas, põe FacingYaw = 180 no modelo (ReplicatedStorage.PetModels).
function PetUtil.clonePet(template)
	local model = template:Clone()

	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = false
			d.Massless = true
		elseif d:IsA("Light") or d:IsA("BaseScript") or d:IsA("Sound") then
			d:Destroy()
		end
	end

	local primary = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if not primary then
		model:Destroy()
		return nil
	end
	model.PrimaryPart = primary

	local yaw = model:GetAttribute("FacingYaw")
	if typeof(yaw) == "number" and yaw ~= 0 then
		local inner = model:FindFirstChildWhichIsA("Model")
		if inner then
			local pivot = primary.CFrame
			inner:PivotTo(pivot * CFrame.Angles(0, math.rad(yaw), 0) * pivot:ToObjectSpace(inner:GetPivot()))
		end
	end

	return model
end

return PetUtil
