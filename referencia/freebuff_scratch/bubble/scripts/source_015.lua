ões extra do PetConfig
local function getSellPrice(petName)
	local rarityName = PetConfig.getRarity(petName)
	local info = rarityName and PetConfig.getRarityInfo(rarityName)
	return (info and info.sell) or 0
end

local function formatNumber(n)
	local s = tostring(math.floor(n))
	local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (formatted:gsub("^,", ""))
end

-- pet 3D dentro de um ViewportFrame; devolve { vf, model, center, baseCF, angle }
local function buildViewport(parent, template, sizeScale, zindex)
	local vf = Instance.new("ViewportFrame")
	vf.AnchorPoint = Vector2.new(0.5, 0.5)
	vf.Position = UDim2.fromScale(0.5, 0.5)
	vf.Size = UDim2.fromScale(sizeScale, sizeScale)
	vf.BackgroundTransparency = 1
	vf.Ambient = Color3.fromRGB(170, 170, 170)
	vf.LightColor = WHITE
	vf.LightDirection = Vector3.new(-1, -1, -1)
	vf.ZIndex = zindex
	vf.Parent = parent

	local model = PetUtil.clonePet(template)
	if not model then
		vf:Destroy()
		return nil
	end
	model.Parent = vf

	local cam = Instance.new("Camera")
	cam.Parent = vf
	vf.CurrentCamera = cam

	local boxCF, boxSize = model:GetBoundingBox()
	local center = boxCF.Position
	local dist = math.max(boxSize.X, boxSize.Y, boxSize.Z) * 1.5
	cam.CFrame = CFrame.new(center + Vector3.new(0, boxSize.Y * 0.1, dist), center)

	return {
		vf = vf,
		model = model,
		center = center,
		baseCF = model:GetPivot(),
		angle = rng:NextNumber(0, math.pi * 2),
	}
end

local function spinView(view, dt)
	view.angle += math.rad(35) * dt
	view.model:PivotTo(
		CFrame.new(view.center) * CFrame.Angles(0, view.angle, 0) * CFrame.new(-view.center) * view.baseCF
	)
end

-- ===== UI base =====
local gui = Instance.new("ScreenGui")
gui.Name = "PetInventory"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- sem isto, o fundo do cart