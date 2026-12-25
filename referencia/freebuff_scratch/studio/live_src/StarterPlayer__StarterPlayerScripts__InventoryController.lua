local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local UIStyle = require(ReplicatedStorage:WaitForChild("UIStyle"))
local PetUtil = require(ReplicatedStorage:WaitForChild("PetUtil"))
local PetConfig = require(ReplicatedStorage:WaitForChild("PetConfig"))
local equipEvent = ReplicatedStorage:WaitForChild("EquipPet")
local unequipEvent = ReplicatedStorage:WaitForChild("UnequipPet")
local rewardEvent = ReplicatedStorage:WaitForChild("PetReward")
local sellEvent = ReplicatedStorage:WaitForChild("SellPet")
local sellAllEvent = ReplicatedStorage:WaitForChild("SellAllPets")
local resolveSwapEvent = ReplicatedStorage:WaitForChild("ResolveSwap")
local petModelsFolder = ReplicatedStorage:WaitForChild("PetModels")

local C = UIStyle.Colors
local WHITE = Color3.new(1, 1, 1)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local DEFAULT_PER_TAB = 5
local MORE_SPACE_PER_TAB = 8
local BUBBLE = 96
local SPEED_MIN, SPEED_MAX = 22, 48
local CARD_RESERVE = 136   -- espaço em baixo reservado ao cartão (as bolhas não passam por baixo)
local SWAP_RESERVE = 196   -- idem, para o cartão de troca
local RARITIES = PetConfig.Rarities
local rng = Random.new()

local RAINBOW_SEQ = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 70)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 230, 130)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 160, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 90, 90)),
})

-- glow = transparência do brilho atrás da bolha (0 = sem brilho) | rimSpeed = velocidade do aro
local RARITY_FX = {
	Common    = { glow = 0,    sparkles = 0, rimSpeed = 20 },
	Uncommon  = { glow = 0,    sparkles = 0, rimSpeed = 30 },
	Rare      = { glow = 0.88, sparkles = 0, rimSpeed = 40 },
	Epic      = { glow = 0.82, sparkles = 2, rimSpeed = 55 },
	Legendary = { glow = 0.75, sparkles = 4, rimSpeed = 75 },
	Mythic    = { glow = 0.7,  sparkles = 5, rimSpeed = 100, rainbow = true },
}

-- ===== Helpers =====
local function getOwnedPets()
	local raw = player:GetAttribute("OwnedPets")
	if typeof(raw) ~= "string" then return {} end
	local ok, list = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(list) == "table" then
		return list
	end
	return {}
end

-- pet novo que espera decisão (aba cheia): { name, rarity } ou nil
local function readPending()
	local raw = player:GetAttribute("PendingPet")
	if typeof(raw) ~= "string" then return nil end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(data) == "table" and data.name and data.rarity then
		return data
	end
	return nil
end

-- não depende de funções extra do PetConfig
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
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- sem isto, o fundo do cartão (ZIndex 20) tapa os botões (ZIndex 1)
gui.Parent = playerGui

-- moedas
local coinPill = UIStyle.panel(gui, {
	top = C.Sun, bottom = C.Orange, radius = 21, border = 3,
	anchor = Vector2.new(0, 0.5), position = UDim2.new(0, 14, 0.46, 0), size = UDim2.fromOffset(150, 42),
})
UIStyle.gloss(coinPill)
local coinLabel = UIStyle.label(coinPill, { Size = UDim2.fromScale(1, 1), TextSize = 22, Text = "🪙 0" })

-- botão da mochila
local openButton = UIStyle.button(gui, {
	color = C.Aqua, text = "🎒", textSize = 34,
	anchor = Vector2.new(0, 0.5), position = UDim2.new(0, 14, 0.58, 0), size = UDim2.fromOffset(76, 76),
})

-- "!" quando há um pet novo à espera de decisão
local openBadge = UIStyle.panel(openButton, {
	top = C.Coral, bottom = UIStyle.darken(C.Coral, 0.15), radius = 13, border = 2,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(1, -6, 0, 6), size = UDim2.fromOffset(26, 26),
})
openBadge.ZIndex = 5
openBadge.Visible = false
UIStyle.label(openBadge, { Size = UDim2.fromScale(1, 1), TextSize = 18, Text = "!", ZIndex = 6 })

-- painel principal
local panel = UIStyle.panel(gui, {
	top = C.Aqua, bottom = C.Blue, radius = 26, border = 5,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(0.92, 0.86),
})
panel.Visible = false

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(660, 520)
sizeLimit.MinSize = Vector2.new(320, 400)
sizeLimit.Parent = panel

local panelScale = Instance.new("UIScale")
panelScale.Parent = panel

-- título em forma de etiqueta
local banner = UIStyle.panel(panel, {
	top = C.Pink, bottom = C.Violet, radius = 22, border = 4,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(0.5, 0, 0, 4), size = UDim2.new(0.62, 0, 0, 44),
})
banner.ZIndex = 10
local title = UIStyle.label(banner, { Size = UDim2.fromScale(1, 1), Text = "My Bubble Pets", TextScaled = true, ZIndex = 11 })
local titleLimit = Instance.new("UITextSizeConstraint")
titleLimit.MaxTextSize = 22
titleLimit.MinTextSize = 10
titleLimit.Parent = title

local closeButton = UIStyle.button(panel, {
	color = C.Coral, text = "X", textSize = 20,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(1, -10, 0, 10), size = UDim2.fromOffset(38, 38),
})
closeButton.ZIndex = 12

local tabBar = Instance.new("Frame")
tabBar.Position = UDim2.fromOffset(10, 38)
tabBar.Size = UDim2.new(1, -20, 0, 40)
tabBar.BackgroundTransparency = 1
tabBar.Parent = panel

-- "água" onde as bolhas flutuam
local arena = Instance.new("Frame")
arena.Position = UDim2.fromOffset(10, 88)
arena.Size = UDim2.new(1, -20, 1, -98)
arena.BackgroundColor3 = WHITE
arena.BorderSizePixel = 0
arena.ClipsDescendants = true
arena.Parent = panel
UIStyle.corner(arena, 20)
UIStyle.gradient(arena, Color3.fromRGB(70, 175, 255), Color3.fromRGB(28, 88, 215), 90)
UIStyle.stroke(arena, WHITE, 3, 0.4)

-- tocar no fundo vazio tira a seleção
local arenaClick = Instance.new("TextButton")
arenaClick.Size = UDim2.fromScale(1, 1)
arenaClick.BackgroundTransparency = 1
arenaClick.Text = ""
arenaClick.AutoButtonColor = false
arenaClick.ZIndex = 1
arenaClick.Parent = arena

local emptyLabel = UIStyle.label(arena, {
	Size = UDim2.fromScale(1, 1), TextSize = 18, TextWrapped = true, ZIndex = 3, Text = "",
})

-- aviso do modo de troca (topo da água)
local swapHint = UIStyle.panel(arena, {
	top = C.Pink, bottom = C.Violet, radius = 16, border = 3,
	anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 8), size = UDim2.new(0.92, 0, 0, 32),
})
swapHint.ZIndex = 6
swapHint.Visible = false
local swapHintLabel = UIStyle.label(swapHint, { Size = UDim2.fromScale(1, 1), TextScaled = true, ZIndex = 7 })
local swapHintLimit = Instance.new("UITextSizeConstraint")
swapHintLimit.MaxTextSize = 16
swapHintLimit.MinTextSize = 9
swapHintLimit.Parent = swapHintLabel

-- Venda em lote da categoria ativa; aparece apenas quando há pets nessa aba.
local sellAllButton = UIStyle.button(arena, {
	color = C.Orange, text = "Sell All", textSize = 17,
	anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 8), size = UDim2.fromOffset(160, 34),
})
sellAllButton.ZIndex = 10
sellAllButton.Visible = false

-- bolhinhas decorativas a subir
local decor = {}
for _ = 1, 12 do
	local size = rng:NextInteger(8, 22)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(size, size)
	f.BackgroundColor3 = WHITE
	f.BackgroundTransparency = 0.82
	f.BorderSizePixel = 0
	f.ZIndex = 2
	f.Parent = arena
	UIStyle.corner(f, UDim.new(0.5, 0))
	UIStyle.stroke(f, WHITE, 1.5, 0.45)
	table.insert(decor, {
		frame = f,
		x = rng:NextNumber(0.05, 0.95),
		y = rng:NextNumber(0, 1),
		speed = rng:NextNumber(0.03, 0.08),
		phase = rng:NextNumber(0, math.pi * 2),
		sway = rng:NextNumber(4, 12),
	})
end

-- cartão do pet selecionado (Equip / Sell)
local card = UIStyle.panel(panel, {
	top = WHITE, bottom = Color3.fromRGB(205, 238, 255), radius = 22, border = 4,
	anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -16), size = UDim2.new(1, -40, 0, 112),
})
card.Visible = false
card.ZIndex = 20
card.Active = true -- não deixa os toques passarem para o fundo
local cardStroke = card:FindFirstChildOfClass("UIStroke")
local cardScale = Instance.new("UIScale")
cardScale.Parent = card

local cardName = UIStyle.label(card, {
	Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -60, 0, 30),
	TextSize = 24, TextColor3 = C.Deep, TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, false)

local cardClose = UIStyle.button(card, {
	color = C.Coral, text = "X", textSize = 16,
	anchor = Vector2.new(1, 0), position = UDim2.new(1, -10, 0, 8), size = UDim2.fromOffset(30, 30),
})

local chip = UIStyle.panel(card, {
	top = C.Aqua, bottom = C.Blue, radius = 12, border = 2,
	position = UDim2.fromOffset(14, 40), size = UDim2.fromOffset(120, 24),
})
local chipLabel = UIStyle.label(chip, { Size = UDim2.fromScale(1, 1), TextSize = 14 })

local equipButton = UIStyle.button(card, {
	color = C.Mint, text = "Equip", textSize = 18,
	position = UDim2.new(0, 14, 0, 70), size = UDim2.new(0.5, -18, 0, 34),
})
local sellButton = UIStyle.button(card, {
	color = C.Orange, text = "Sell", textSize = 18,
	position = UDim2.new(0.5, 4, 0, 70), size = UDim2.new(0.5, -18, 0, 34),
})

-- cartão de troca (aba cheia): pet novo <-> pet que sai
local swapCard = UIStyle.panel(panel, {
	top = WHITE, bottom = Color3.fromRGB(205, 238, 255), radius = 22, border = 4,
	anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -16), size = UDim2.new(1, -40, 0, 176),
})
swapCard.Visible = false
swapCard.ZIndex = 22
swapCard.Active = true
local swapStroke = swapCard:FindFirstChildOfClass("UIStroke")
local swapScale = Instance.new("UIScale")
swapScale.Parent = swapCard

local slotsFrame = Instance.new("Frame")
slotsFrame.AnchorPoint = Vector2.new(0.5, 0)
slotsFrame.Position = UDim2.new(0.5, 0, 0, 12)
slotsFrame.Size = UDim2.fromOffset(238, 84)
slotsFrame.BackgroundTransparency = 1
slotsFrame.Parent = swapCard

local function makeSlot(position, tagText, tagTop, tagBottom)
	local frame = Instance.new("Frame")
	frame.Position = position
	frame.Size = UDim2.fromOffset(84, 84)
	frame.BackgroundColor3 = WHITE
	frame.BorderSizePixel = 0
	frame.Parent = slotsFrame
	UIStyle.corner(frame, UDim.new(0.5, 0))
	UIStyle.gradient(frame, Color3.fromRGB(235, 248, 255), Color3.fromRGB(150, 205, 255), 90)
	UIStyle.stroke(frame, WHITE, 3)

	local question = UIStyle.label(frame, { Size = UDim2.fromScale(1, 1), TextSize = 40, Text = "?", ZIndex = 2 })

	local tag = UIStyle.panel(frame, {
		top = tagTop, bottom = tagBottom, radius = 10, border = 2,
		anchor = Vector2.new(0.5, 0.5), position = UDim2.fromScale(0.5, 0.02), size = UDim2.fromOffset(52, 20),
	})
	tag.ZIndex = 6
	UIStyle.label(tag, { Size = UDim2.fromScale(1, 1), TextSize = 13, Text = tagText, ZIndex = 7 })

	return { frame = frame, question = question, view = nil, petName = nil }
end

local slotNew = makeSlot(UDim2.fromOffset(0, 0), "NEW!", C.Pink, C.Violet)
local slotOld = makeSlot(UDim2.fromOffset(154, 0), "SELL", C.Orange, UIStyle.darken(C.Orange, 0.15))

UIStyle.label(slotsFrame, {
	Position = UDim2.fromOffset(94, 0), Size = UDim2.fromOffset(50, 84), TextSize = 34, Text = "🔄",
})

local swapInfo = UIStyle.label(swapCard, {
	Position = UDim2.fromOffset(14, 100), Size = UDim2.new(1, -28, 0, 32),
	TextColor3 = C.Deep, TextScaled = true, TextWrapped = true, Text = "",
}, false)
local swapInfoLimit = Instance.new("UITextSizeConstraint")
swapInfoLimit.MaxTextSize = 16
swapInfoLimit.MinTextSize = 9
swapInfoLimit.Parent = swapInfo

local replaceButton = UIStyle.button(swapCard, {
	color = C.Mint, text = "Replace", textSize = 18,
	position = UDim2.new(0, 14, 0, 136), size = UDim2.new(0.5, -18, 0, 34),
})
local sellNewButton = UIStyle.button(swapCard, {
	color = C.Orange, text = "Sell new", textSize = 18,
	position = UDim2.new(0.5, 4, 0, 136), size = UDim2.new(0.5, -18, 0, 34),
})

-- aviso ("You got ...!")
local toast = UIStyle.panel(gui, {
	top = WHITE, bottom = Color3.fromRGB(205, 238, 255), radius = 24, border = 4,
	anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 14), size = UDim2.new(0.9, 0, 0, 52),
})
toast.Visible = false
toast.ZIndex = 30
local toastLimit = Instance.new("UISizeConstraint")
toastLimit.MaxSize = Vector2.new(400, 52)
toastLimit.Parent = toast
local toastScale = Instance.new("UIScale")
toastScale.Parent = toast
local toastStroke = toast:FindFirstChildOfClass("UIStroke")
local toastLabel = UIStyle.label(toast, { Size = UDim2.fromScale(1, 1), TextSize = 20, TextScaled = true, ZIndex = 31 })
local toastTextLimit = Instance.new("UITextSizeConstraint")
toastTextLimit.MaxTextSize = 22
toastTextLimit.MinTextSize = 10
toastTextLimit.Parent = toastLabel

local toastId = 0
local function showToast(text, color)
	toastId += 1
	local id = toastId
	toastLabel.Text = text
	toastLabel.TextColor3 = color
	toastStroke.Color = color
	toast.Visible = true
	toastScale.Scale = 0.7
	TweenService:Create(toastScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(3, function()
		if toastId == id then
			toast.Visible = false
		end
	end)
end

rewardEvent.OnClientEvent:Connect(function(ok, a, b)
	if ok then
		local ri = PetConfig.getRarityInfo(b)
		showToast("You got " .. a .. "! (" .. b .. ")", ri and ri.color or C.Sun)
	else
		showToast("Couldn't add pet", C.Coral)
	end
end)

-- ===== Estado =====
local currentTab = 1
local selectedId = nil
local pending = nil          -- pet novo à espera de decisão (aba cheia)
local states = {}            -- [petId] = { pos, vel, phase }
local bubbles = {}           -- bolhas da aba atual
local tabButtons = {}
local currentSellPrice = 0
local currentSellAllTotal = 0
local swapNewPrice = 0
local swapHasSelection = false

-- botão com confirmação por dois toques. Devolve uma função que o repõe no estado inicial.
local function armConfirm(button, idleText, idleColor, onConfirm, canArm)
	local armed = false
	local token = 0

	local function reset()
		armed = false
		token += 1
		UIStyle.setText(button, idleText())
		UIStyle.recolor(button, idleColor())
	end

	button.MouseButton1Click:Connect(function()
		if not armed then
			if canArm and not canArm() then return end
			armed = true
			token += 1
			local mine = token
			UIStyle.setText(button, "Sure?")
			UIStyle.recolor(button, C.Coral)
			task.delay(2.5, function()
				if armed and token == mine then
					reset()
				end
			end)
		else
			onConfirm()
			reset()
		end
	end)

	return reset
end

local resetSell = armConfirm(
	sellButton,
	function() return "Sell 🪙" .. currentSellPrice end,
	function() return C.Orange end,
	function()
		if selectedId then
			sellEvent:FireServer(selectedId)
		end
	end
)

local resetSellAll = armConfirm(
	sellAllButton,
	function() return "Sell All 🪙" .. formatNumber(currentSellAllTotal) end,
	function() return C.Orange end,
	function()
		local rarity = RARITIES[currentTab]
		if rarity and currentSellAllTotal > 0 and not pending then
			sellAllEvent:FireServer(rarity.name)
		end
	end,
	function() return currentSellAllTotal > 0 and not pending end
)

local resetReplace = armConfirm(
	replaceButton,
	function() return "Replace" end,
	function() return swapHasSelection and C.Mint or UIStyle.darken(C.Mint, 0.5) end,
	function()
		if selectedId and swapHasSelection then
			resolveSwapEvent:FireServer("replace", selectedId)
		end
	end,
	function() return swapHasSelection end
)

local resetSellNew = armConfirm(
	sellNewButton,
	function() return "Sell new 🪙" .. swapNewPrice end,
	function() return C.Orange end,
	function()
		resolveSwapEvent:FireServer("sell")
	end
)

local function getSelectedPet(owned)
	if not selectedId then return nil end
	for _, pet in ipairs(owned) do
		if pet.id == selectedId then return pet end
	end
	return nil
end

local function updateBubbleStates()
	local equippedId = player:GetAttribute("EquippedPetId")
	for _, b in ipairs(bubbles) do
		b.ring.Visible = (b.id == selectedId)
		b.badge.Visible = (b.id == equippedId)
	end
end

-- ===== Cartão normal =====
local function showCard()
	if not card.Visible then
		card.Visible = true
		cardScale.Scale = 0.8
	end
	TweenService:Create(cardScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function hideCard()
	if not card.Visible then return end
	TweenService:Create(cardScale, TweenInfo.new(0.1), { Scale = 0.85 }):Play()
	task.delay(0.1, function()
		if selectedId == nil then
			card.Visible = false
		end
	end)
end

-- ===== Cartão de troca =====
local function setSlotPet(slot, template)
	if slot.view then
		slot.view.vf:Destroy()
		slot.view = nil
	end
	if template then
		slot.view = buildViewport(slot.frame, template, 0.8, 3)
	end
	slot.question.Visible = (slot.view == nil)
end

local function showSwapCard()
	if not swapCard.Visible then
		swapCard.Visible = true
		swapScale.Scale = 0.8
	end
	TweenService:Create(swapScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function hideSwapCard()
	swapCard.Visible = false
	setSlotPet(slotNew, nil)
	slotNew.petName = nil
	setSlotPet(slotOld, nil)
	slotOld.petName = nil
end

local function refreshSwapCard(pet)
	if not pending then return end

	local info = PetConfig.getRarityInfo(pending.rarity)
	swapStroke.Color = info and info.color or C.Aqua

	-- pet novo
	if slotNew.petName ~= pending.name then
		setSlotPet(slotNew, petModelsFolder:FindFirstChild(pending.name))
		slotNew.petName = pending.name
	end

	-- pet que sai
	if pet then
		if slotOld.petName ~= pet.name then
			setSlotPet(slotOld, petModelsFolder:FindFirstChild(pet.name))
			slotOld.petName = pet.name
		end
	elseif slotOld.petName ~= nil then
		setSlotPet(slotOld, nil)
		slotOld.petName = nil
	end

	swapNewPrice = getSellPrice(pending.name)
	swapHasSelection = (pet ~= nil)

	if pet then
		local equippedNote = (player:GetAttribute("EquippedPetId") == pet.id) and " (equipped!)" or ""
		swapInfo.Text = "Sell " .. pet.name .. equippedNote .. " for 🪙" .. getSellPrice(pet.name) .. " and keep " .. pending.name
	else
		swapInfo.Text = "Your " .. pending.rarity .. " tab is full! Tap a pet above to replace it."
	end

	resetReplace()
	resetSellNew()
	showSwapCard()
end

local function refreshCard()
	local pet = getSelectedPet(getOwnedPets())
	if selectedId and not pet then
		selectedId = nil
		updateBubbleStates()
	end

	if pending then
		-- modo troca: o cartão normal fica escondido
		card.Visible = false
		refreshSwapCard(pet)
		return
	end

	if swapCard.Visible then
		hideSwapCard()
	end

	if not pet then
		hideCard()
		return
	end

	local rarityName = PetConfig.getRarity(pet.name)
	local ri = PetConfig.getRarityInfo(rarityName)
	local color = ri and ri.color or C.Aqua

	cardName.Text = pet.name
	cardStroke.Color = color
	UIStyle.recolor(chip, color)
	chipLabel.Text = rarityName or ""

	local equipped = player:GetAttribute("EquippedPetId") == pet.id
	UIStyle.setText(equipButton, equipped and "Unequip" or "Equip")
	UIStyle.recolor(equipButton, equipped and C.Coral or C.Mint)

	currentSellPrice = getSellPrice(pet.name)
	resetSell()

	showCard()
end

local function setSelected(id)
	selectedId = id
	updateBubbleStates()
	refreshCard()
end

arenaClick.MouseButton1Click:Connect(function()
	setSelected(nil)
end)
cardClose.MouseButton1Click:Connect(function()
	setSelected(nil)
end)

equipButton.MouseButton1Click:Connect(function()
	if not selectedId then return end
	if player:GetAttribute("EquippedPetId") == selectedId then
		unequipEvent:FireServer()
	else
		equipEvent:FireServer(selectedId)
	end
end)

-- ===== Bolhas =====
local function makeSparkle(parent, angle)
	local s = Instance.new("Frame")
	s.BackgroundTransparency = 1
	s.Size = UDim2.fromOffset(16, 16)
	s.AnchorPoint = Vector2.new(0.5, 0.5)
	s.Position = UDim2.fromScale(0.5 + 0.48 * math.cos(angle), 0.5 + 0.48 * math.sin(angle))
	s.ZIndex = 9
	s.Parent = parent
	for _, size in ipairs({ UDim2.new(1, 0, 0, 3), UDim2.new(0, 3, 1, 0) }) do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = size
		bar.BackgroundColor3 = WHITE
		bar.BorderSizePixel = 0
		bar.ZIndex = 9
		bar.Parent = s
		UIStyle.corner(bar, 2)
	end
	return s
end

local function createBubble(pet, template, rarityName)
	local ri = PetConfig.getRarityInfo(rarityName)
	local color = ri and ri.color or WHITE
	local fx = RARITY_FX[rarityName] or RARITY_FX.Common

	local holder = Instance.new("TextButton")
	holder.Name = "Bubble_" .. pet.id
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(BUBBLE, BUBBLE)
	holder.BackgroundTransparency = 1
	holder.Text = ""
	holder.AutoButtonColor = false
	holder.ZIndex = 5
	holder.Parent = arena

	-- brilho atrás (raridades altas)
	local glow
	if fx.glow > 0 then
		glow = Instance.new("Frame")
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(0.5, 0.5)
		glow.Size = UDim2.fromScale(1.35, 1.35)
		glow.BackgroundColor3 = color
		glow.BackgroundTransparency = fx.glow
		glow.BorderSizePixel = 0
		glow.ZIndex = 1
		glow.Parent = holder
		UIStyle.corner(glow, UDim.new(0.5, 0))
	end

	-- corpo de vidro
	local body = Instance.new("Frame")
	body.Size = UDim2.fromScale(1, 1)
	body.BackgroundColor3 = WHITE
	body.BorderSizePixel = 0
	body.ZIndex = 2
	body.Parent = holder
	UIStyle.corner(body, UDim.new(0.5, 0))

	local bodyGradient = Instance.new("UIGradient")
	bodyGradient.Color = ColorSequence.new(UIStyle.lighten(color, 0.85), UIStyle.lighten(color, 0.4))
	bodyGradient.Transparency = NumberSequence.new(0.35, 0.72)
	bodyGradient.Rotation = 55
	bodyGradient.Parent = body

	-- aro brilhante que gira
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Thickness = 3
	rim.Color = WHITE
	rim.Parent = body

	local rimGradient = Instance.new("UIGradient")
	if fx.rainbow then
		rimGradient.Color = RAINBOW_SEQ
	else
		rimGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, UIStyle.lighten(color, 0.8)),
			ColorSequenceKeypoint.new(1, color),
		})
	end
	rimGradient.Parent = rim

	-- selecionada
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(1.16, 1.16)
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	ring.ZIndex = 4
	ring.Visible = false
	ring.Parent = holder
	UIStyle.corner(ring, UDim.new(0.5, 0))
	UIStyle.stroke(ring, WHITE, 4)

	-- o pet
	local view = buildViewport(holder, template, 0.82, 3)
	if not view then
		holder:Destroy()
		return nil
	end

	-- reflexos de bolha
	local shine = Instance.new("Frame")
	shine.AnchorPoint = Vector2.new(0.5, 0.5)
	shine.Position = UDim2.fromScale(0.3, 0.2)
	shine.Size = UDim2.fromScale(0.3, 0.16)
	shine.Rotation = -35
	shine.BackgroundColor3 = WHITE
	shine.BackgroundTransparency = 0.3
	shine.BorderSizePixel = 0
	shine.ZIndex = 6
	shine.Parent = holder
	UIStyle.corner(shine, UDim.new(0.5, 0))

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.72, 0.8)
	dot.Size = UDim2.fromScale(0.1, 0.1)
	dot.BackgroundColor3 = WHITE
	dot.BackgroundTransparency = 0.45
	dot.BorderSizePixel = 0
	dot.ZIndex = 6
	dot.Parent = holder
	UIStyle.corner(dot, UDim.new(0.5, 0))

	-- visto verde quando está equipado
	local badge = UIStyle.panel(holder, {
		top = C.Mint, bottom = UIStyle.darken(C.Mint, 0.15), radius = 13, border = 2,
		anchor = Vector2.new(0.5, 0.5), position = UDim2.fromScale(0.84, 0.84), size = UDim2.fromOffset(26, 26),
	})
	badge.ZIndex = 8
	badge.Visible = false
	UIStyle.label(badge, { Size = UDim2.fromScale(1, 1), TextSize = 16, Text = "✓", ZIndex = 8 })

	-- faíscas
	local sparkles = {}
	for i = 1, fx.sparkles do
		local angle = (i / fx.sparkles) * math.pi * 2 + rng:NextNumber(0, 1)
		table.insert(sparkles, { frame = makeSparkle(holder, angle), phase = rng:NextNumber(0, math.pi * 2) })
	end

	states[pet.id] = states[pet.id] or { phase = rng:NextNumber(0, math.pi * 2) }

	holder.MouseButton1Click:Connect(function()
		if selectedId == pet.id then
			setSelected(nil)
		else
			setSelected(pet.id)
		end
	end)

	return {
		id = pet.id,
		holder = holder,
		ring = ring,
		badge = badge,
		glow = glow,
		glowBase = fx.glow,
		rimGradient = rimGradient,
		rimSpeed = fx.rimSpeed,
		rimPhase = rng:NextNumber(0, 360),
		sparkles = sparkles,
		view = view,
		state = states[pet.id],
	}
end

-- ===== Abas =====
local function updateTabs(counts)
	local perTab = player:GetAttribute("MoreSpaceOwned") == true and MORE_SPACE_PER_TAB or DEFAULT_PER_TAB
	for i, t in ipairs(tabButtons) do
		local r = RARITIES[i]
		local n = counts[r.name] or 0
		t.label.Text = r.name .. "
" .. n .. "/" .. perTab
		local active = (i == currentTab)
		UIStyle.recolor(t.button, active and r.color or UIStyle.darken(r.color, 0.55))
		t.stroke.Thickness = active and 4 or 2
		t.stroke.Transparency = active and 0 or 0.35
		t.button.Position = UDim2.new((i - 1) / #RARITIES, 2, 0, active and -2 or 3)
end
end

local function render()
	for _, b in ipairs(bubbles) do
		b.holder:Destroy()
	end
	table.clear(bubbles)

	local owned = getOwnedPets()
	local counts = {}
	local currentRarity = RARITIES[currentTab].name
	local ownedIds = {}
	local currentCategoryCount = 0
	currentSellAllTotal = 0

	for _, pet in ipairs(owned) do
		ownedIds[pet.id] = true
		local rarityName = PetConfig.getRarity(pet.name)
		counts[rarityName] = (counts[rarityName] or 0) + 1

		if rarityName == currentRarity then
			currentCategoryCount += 1
			currentSellAllTotal += getSellPrice(pet.name)
			local template = petModelsFolder:FindFirstChild(pet.name)
			if template then
				local b = createBubble(pet, template, rarityName)
				if b then table.insert(bubbles, b) end
			end
		end
	end

	for id in pairs(states) do
		if not ownedIds[id] then states[id] = nil end
	end

	title.Text = string.format("My Bubble Pets  (%d)", #owned)
	emptyLabel.Text = (#bubbles == 0) and ("No " .. currentRarity .. " pets yet!
Blow bubbles to find some!") or ""
	sellAllButton.Visible = currentCategoryCount > 0 and pending == nil
	resetSellAll()

	updateTabs(counts)
	updateBubbleStates()
	refreshCard()
end

for i, r in ipairs(RARITIES) do
	local btn = UIStyle.button(tabBar, {
		color = r.color, text = r.name, textSize = 13,
		position = UDim2.new((i - 1) / #RARITIES, 2, 0, 3),
		size = UDim2.new(1 / #RARITIES, -4, 1, -2),
	})
	local label = btn:FindFirstChild("Label")
	label.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 8
	limit.MaxTextSize = 14
	limit.Parent = label

	table.insert(tabButtons, { button = btn, label = label, stroke = btn:FindFirstChildOfClass("UIStroke") })

	btn.MouseButton1Click:Connect(function()
		if currentTab == i then return end
		if pending then
			showToast("Finish your swap first!", C.Coral)
			return
		end
		currentTab = i
		selectedId = nil
		render()
	end)
end

-- ===== Abrir / fechar =====
local function openPanel()
	if panel.Visible then return end
	panel.Visible = true
	panelScale.Scale = 0.85
	TweenService:Create(panelScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function closePanel()
	selectedId = nil
	updateBubbleStates()
	refreshCard()
	panel.Visible = false
end

openButton.MouseButton1Click:Connect(function()
	if panel.Visible then
		closePanel()
	else
		openPanel()
	end
end)
closeButton.MouseButton1Click:Connect(closePanel)

-- ===== Pet pendente (aba cheia) =====
local function applyPending()
	pending = readPending()
	openBadge.Visible = (pending ~= nil)
	swapHint.Visible = (pending ~= nil)

	if pending then
		for i, r in ipairs(RARITIES) do
			if r.name == pending.rarity then
				currentTab = i
			end
		end
		selectedId = nil
		swapHintLabel.Text = pending.rarity .. " tab is full! Swap a pet or sell the new one."
		openPanel()
		render()
		showToast(pending.rarity .. " tab is full! Pick a pet to swap.", C.Coral)
	else
		hideSwapCard()
		render()
	end
end

-- ===== Ligações =====
render()
player:GetAttributeChangedSignal("OwnedPets"):Connect(render)
player:GetAttributeChangedSignal("MoreSpaceOwned"):Connect(render)
player:GetAttributeChangedSignal("PendingPet"):Connect(applyPending)
player:GetAttributeChangedSignal("EquippedPetId"):Connect(function()
	updateBubbleStates()
	refreshCard()
end)
if readPending() then
	applyPending()
end

local function refreshCoins()
	coinLabel.Text = "🪙 " .. formatNumber(player:GetAttribute("Coins") or 0)
end
refreshCoins()
player:GetAttributeChangedSignal("Coins"):Connect(refreshCoins)

-- ===== Animação (só com o painel aberto) =====
RunService.RenderStepped:Connect(function(dt)
	if not panel.Visible then return end
	dt = math.min(dt, 1 / 20)

	local size = arena.AbsoluteSize
	if size.X < 20 or size.Y < 20 then return end
	local r = BUBBLE / 2
	local t = os.clock()

	-- zona livre para as bolhas (não passam por baixo dos cartões)
	local reserve = 0
	if pending then
		reserve = SWAP_RESERVE
	elseif card.Visible then
		reserve = CARD_RESERVE
	end
	local topLimit = math.max(r + (pending and 40 or 0), sellAllButton.Visible and 50 or 0)
	local bottomLimit = math.max(size.Y - r - reserve, topLimit + 1)

	-- bolhinhas decorativas
	for _, d in ipairs(decor) do
		d.y -= d.speed * dt
		if d.y < -0.05 then
			d.y = 1.05
			d.x = rng:NextNumber(0.05, 0.95)
		end
		d.frame.Position = UDim2.new(d.x, math.sin(t * 1.2 + d.phase) * d.sway, d.y, 0)
	end

	-- posição/velocidade iniciais
	for _, b in ipairs(bubbles) do
		local s = b.state
		if not s.pos then
			s.pos = Vector2.new(
				rng:NextNumber(r, math.max(r, size.X - r)),
				rng:NextNumber(topLimit, bottomLimit)
			)
			local a = rng:NextNumber(0, math.pi * 2)
			s.vel = Vector2.new(math.cos(a), math.sin(a)) * rng:NextNumber(SPEED_MIN, SPEED_MAX)
		end
	end

	-- movimento + paredes (a bolha selecionada pára, para ser fácil de tocar)
	for _, b in ipairs(bubbles) do
		local s = b.state
		if b.id ~= selectedId then
			s.pos += s.vel * dt
		end
		if s.pos.X < r then s.pos = Vector2.new(r, s.pos.Y); s.vel = Vector2.new(math.abs(s.vel.X), s.vel.Y) end
		if s.pos.X > size.X - r then s.pos = Vector2.new(size.X - r, s.pos.Y); s.vel = Vector2.new(-math.abs(s.vel.X), s.vel.Y) end
		if s.pos.Y < topLimit then s.pos = Vector2.new(s.pos.X, topLimit); s.vel = Vector2.new(s.vel.X, math.abs(s.vel.Y)) end
		if s.pos.Y > bottomLimit then
			-- sobe devagar para a zona livre (sem "saltar")
			s.pos = Vector2.new(s.pos.X, math.max(bottomLimit, s.pos.Y - 500 * dt))
			s.vel = Vector2.new(s.vel.X, -math.abs(s.vel.Y))
		end
	end

	-- colisões bolha-bolha
	for i = 1, #bubbles do
		for j = i + 1, #bubbles do
			local a, b = bubbles[i], bubbles[j]
			local sa, sb = a.state, b.state
			local delta = sb.pos - sa.pos
			local d = delta.Magnitude
			if d > 0 and d < BUBBLE then
				local n = delta / d
				local overlap = BUBBLE - d
				local aFixed = (a.id == selectedId)
				local bFixed = (b.id == selectedId)

				if aFixed then
					sb.pos+= n * overlap
					local vn = sb.vel:Dot(n)
					if vn < 0 then sb.vel -= 2 * vn * n end
				elseif bFixed then
					sa.pos -= n * overlap
					local vn = sa.vel:Dot(n)
					if vn > 0 then sa.vel -= 2 * vn * n end
				else
					sa.pos -= n * overlap / 2
					sb.pos += n * overlap / 2
					local vn = (sb.vel - sa.vel):Dot(n)
					if vn < 0 then
						sa.vel += n * vn
						sb.vel -= n * vn
					end
				end
			end
		end
	end

	-- desenhar
	for _, b in ipairs(bubbles) do
		local s = b.state
		local bob = math.sin(t * 2 + s.phase) * 4
		b.holder.Position = UDim2.fromOffset(s.pos.X, s.pos.Y + bob)

		spinView(b.view, dt)

		b.rimGradient.Rotation = (t * b.rimSpeed + b.rimPhase) % 360

		if b.glow then
			b.glow.BackgroundTransparency = b.glowBase + 0.07 * math.sin(t * 2.5 + s.phase)
		end

		for _, sp in ipairs(b.sparkles) do
			local k = 6 + 12 * math.abs(math.sin(t * 2.2 + sp.phase))
			sp.frame.Size = UDim2.fromOffset(k, k)
		end
	end

	-- pets do cartão de troca
	if swapCard.Visible then
		if slotNew.view then spinView(slotNew.view, dt) end
		if slotOld.view then spinView(slotOld.view, dt) end
	end
end)