local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

local UIStyle = require(ReplicatedStorage:WaitForChild("UIStyle"))
local ShopConfig = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local buyEvent = ReplicatedStorage:WaitForChild("BuyUpgrade")
local resultEvent = ReplicatedStorage:WaitForChild("UpgradePurchaseResult")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local C = UIStyle.Colors
local WHITE = Color3.new(1, 1, 1)

local function formatNumber(value)
	local text = tostring(math.floor(value or 0))
	return (text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function readUpgrades()
	local raw = player:GetAttribute("Upgrades")
	if typeof(raw) ~= "string" then return {} end
	local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
	return (ok and type(data) == "table") and data or {}
end

local gui = Instance.new("ScreenGui")
gui.Name = "BubbleShop"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local openButton = UIStyle.button(gui, {
	color = C.Pink, text = "🛍️", textSize = 34,
	anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -14, 0.58, 0), size = UDim2.fromOffset(76, 76),
})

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

local banner = UIStyle.panel(panel, {
	top = C.Pink, bottom = C.Violet, radius = 22, border = 4,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(0.5, 0, 0, 4), size = UDim2.new(0.58, 0, 0, 44),
})
banner.ZIndex = 10
local title = UIStyle.label(banner, { Size = UDim2.fromScale(1, 1), Text = "Bubble Shop", TextScaled = true, ZIndex = 11 })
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
tabBar.BackgroundTransparency = 1
tabBar.Position = UDim2.fromOffset(12, 38)
tabBar.Size = UDim2.new(1, -24, 0, 42)
tabBar.ZIndex = 3
tabBar.Parent = panel

local content = Instance.new("Frame")
content.Name = "Content"
content.BackgroundTransparency = 1
content.Position = UDim2.fromOffset(12, 88)
content.Size = UDim2.new(1, -24, 1, -100)
content.ClipsDescendants = true
content.Parent = panel

local water = Instance.new("Frame")
water.Name = "Water"
water.Size = UDim2.fromScale(1, 1)
water.BackgroundColor3 = WHITE
water.BorderSizePixel = 0
water.ClipsDescendants = true
water.Parent = content
UIStyle.corner(water, 20)
UIStyle.gradient(water, Color3.fromRGB(70, 175, 255), Color3.fromRGB(28, 88, 215), 90)
UIStyle.stroke(water, WHITE, 3, 0.4)

local rng = Random.new()
local bubbles = {}
for _ = 1, 14 do
	local diameter = rng:NextInteger(8, 22)
	local bubble = Instance.new("Frame")
	bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	bubble.Size = UDim2.fromOffset(diameter, diameter)
	bubble.BackgroundColor3 = WHITE
	bubble.BackgroundTransparency = 0.82
	bubble.BorderSizePixel = 0
	bubble.ZIndex = 1
	bubble.Parent = water
	UIStyle.corner(bubble, UDim.new(0.5, 0))
	UIStyle.stroke(bubble, WHITE, 1.5, 0.45)
	table.insert(bubbles, { frame = bubble, x = rng:NextNumber(0.05, 0.95), y = rng:NextNumber(), speed = rng:NextNumber(0.025, 0.07), phase = rng:NextNumber(0, math.pi * 2), sway = rng:NextNumber(3, 10) })
end

local upgradeGrid = Instance.new("Frame")
upgradeGrid.Name = "UpgradeGrid"
upgradeGrid.BackgroundTransparency = 1
upgradeGrid.Position = UDim2.fromOffset(8, 8)
upgradeGrid.Size = UDim2.new(1, -16, 1, -16)
upgradeGrid.ZIndex = 2
upgradeGrid.Parent = water
local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellPadding = UDim2.fromOffset(8, 8)
gridLayout.CellSize = UDim2.new(0.5, -4, 0.5, -4)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = upgradeGrid

local placeholder = UIStyle.label(water, {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.86, 0, 0.56, 0), TextScaled = true, TextWrapped = true,
	Text = "More bubbly goodies are coming soon!", ZIndex = 5,
})
local placeholderLimit = Instance.new("UITextSizeConstraint")
placeholderLimit.MaxTextSize = 26
placeholderLimit.MinTextSize = 12
placeholderLimit.Parent = placeholder

local toast = UIStyle.panel(gui, {
	top = WHITE, bottom = Color3.fromRGB(205, 238, 255), radius = 20, border = 4,
	anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 14), size = UDim2.new(0.82, 0, 0, 46),
})
toast.Visible = false
toast.ZIndex = 30
local toastLimit = Instance.new("UISizeConstraint")
toastLimit.MaxSize = Vector2.new(360, 46)
toastLimit.Parent = toast
local toastLabel = UIStyle.label(toast, { Size = UDim2.fromScale(1, 1), TextScaled = true, TextSize = 18, ZIndex = 31 })
local toastTextLimit = Instance.new("UITextSizeConstraint")
toastTextLimit.MaxTextSize = 20
toastTextLimit.MinTextSize = 10
toastTextLimit.Parent = toastLabel
local toastId = 0
local function showToast(text, color)
	toastId += 1
	local current = toastId
	toastLabel.Text = text
	toastLabel.TextColor3 = color or C.Deep
	local stroke = toast:FindFirstChildOfClass("UIStroke")
	if stroke then stroke.Color = color or C.Aqua end
	toast.Visible = true
local scale = toast:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = toast
	scale.Scale = 0.8
	TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(2.5, function()
		if toastId == current then toast.Visible = false end
	end)
end

local tabNames = { "Upgrades", "Decor", "Robux" }
local currentTab = "Upgrades"
local tabButtons = {}
local cards = {}
local statusTexts = {
	Decor = "Decor is coming soon!
Unlock bubble trails and other ways to personalize your bubble world.",
}

local UPGRADE_COLORS = {
	Luck = C.Mint,
	PerfectZone = C.Orange,
	CoinBoost = C.Sun,
	StreakPatience = C.Aqua,
}

local function makeBubbleDots(parent, maxLevel, color)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Position = UDim2.new(0, 9, 0, 91)
	row.Size = UDim2.new(1, -18, 0, 18)
	row.ZIndex = 6
	row.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 5)
	layout.Parent = row
	local dots = {}
	for i = 1, maxLevel do
		local dot = Instance.new("Frame")
		dot.Name = "Level" .. i
		dot.Size = UDim2.fromOffset(13, 13)
		dot.BackgroundColor3 = WHITE
		dot.BackgroundTransparency = 0.18
		dot.BorderSizePixel = 0
		dot.ZIndex = 7
		dot.Parent = row
		UIStyle.corner(dot, UDim.new(0.5, 0))
		UIStyle.gradient(dot, UIStyle.lighten(color, 0.55), color, 90)
		UIStyle.stroke(dot, WHITE, 1.5, 0.05)
		UIStyle.gloss(dot)
		table.insert(dots, dot)
	end
	return dots
end

for index, upgradeId in ipairs({ "Luck", "PerfectZone", "CoinBoost", "StreakPatience" }) do
	local definition = ShopConfig.Upgrades[upgradeId]
	local accent = UPGRADE_COLORS[upgradeId] or C.Aqua
	local card = UIStyle.panel(upgradeGrid, {
		top = UIStyle.lighten(accent, 0.72), bottom = UIStyle.lighten(accent, 0.25), radius = 18, border = 3,
		borderColor = WHITE,
	})
	card.BackgroundTransparency = 0.08
	UIStyle.gloss(card)
	card.Name = "Upgrade_" .. upgradeId
	card.LayoutOrder = index
	card.ZIndex = 4
	local icon = UIStyle.label(card, { Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(36, 34), Text = definition.icon, TextSize = 25, ZIndex = 6 }, false)
	local name = UIStyle.label(card, { Position = UDim2.new(0, 40, 0, 6), Size = UDim2.new(1, -46, 0, 27), Text = definition.name, TextSize = 18, TextColor3 = C.Deep, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6 }, false)
	local levelLabel = UIStyle.label(card, { Position = UDim2.new(0, 8, 0, 39), Size = UDim2.new(1, -16, 0, 22), Text = "Level 0/" .. definition.maxLevel, TextSize = 15, TextColor3 = C.Deep, ZIndex = 6 }, false)
	local description = UIStyle.label(card, { Position = UDim2.new(0, 8, 0, 62), Size = UDim2.new(1, -16, 0, 29), Text = definition.description, TextSize = 12, TextWrapped = true, TextColor3 = C.Deep, ZIndex = 6 }, false)
	local dots = makeBubbleDots(card, definition.maxLevel, accent)
	local buyButton = UIStyle.button(card, {
		color = accent, text = "", textSize = 15,
		anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -7), size = UDim2.new(0.9, 0, 0, 34),
	})
	buyButton.ZIndex = 8
	cards[upgradeId] = { card = card, definition = definition, levelLabel = levelLabel, dots = dots, buyButton = buyButton }
	buyButton.MouseButton1Click:Connect(function()
		local levels = readUpgrades()
		local level = tonumber(levels[upgradeId]) or 0
		if level >= definition.maxLevel then return end
		UIStyle.setText(buyButton, "Buying...")
		buyButton.Active = false
		buyEvent:FireServer(upgradeId)
	end)
end

-- Optional Robux offers. Prices are fetched from MarketplaceService; IDs are configured in ShopConfig.
local robuxPage = Instance.new("ScrollingFrame")
robuxPage.Name = "RobuxOffers"
robuxPage.Size = UDim2.fromScale(1, 1)
robuxPage.BackgroundTransparency = 1
robuxPage.BorderSizePixel = 0
robuxPage.ScrollBarThickness = 6
robuxPage.ScrollingDirection = Enum.ScrollingDirection.Y
robuxPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
robuxPage.CanvasSize = UDim2.new()
robuxPage.Visible = false
robuxPage.ZIndex = 3
robuxPage.Parent = water
local offerLayout = Instance.new("UIListLayout")
offerLayout.Padding = UDim.new(0, 8)
offerLayout.SortOrder = Enum.SortOrder.LayoutOrder
offerLayout.Parent = robuxPage
local offerPadding = Instance.new("UIPadding")
offerPadding.PaddingTop = UDim.new(0, 6)
offerPadding.PaddingBottom = UDim.new(0, 8)
offerPadding.PaddingLeft = UDim.new(0, 6)
offerPadding.PaddingRight = UDim.new(0, 6)
offerPadding.Parent = robuxPage

local function makeSectionLabel(text, order)
	local label = UIStyle.label(robuxPage, { Size = UDim2.new(1, -12, 0, 24), Text = text, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	label.LayoutOrder = order
	return label
end

makeSectionLabel("🪙 Coin Packs", 1)
local productRow = Instance.new("Frame")
productRow.Name = "CoinPacks"
productRow.BackgroundTransparency = 1
productRow.Size = UDim2.new(1, -12, 0, 112)
productRow.LayoutOrder = 2
productRow.ZIndex = 4
productRow.Parent = robuxPage
local productRowLayout = Instance.new("UIListLayout")
productRowLayout.FillDirection = Enum.FillDirection.Horizontal
productRowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
productRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
productRowLayout.Padding = UDim.new(0, 6)
productRowLayout.Parent = productRow

local productPriceLabels = {}
local function makeOfferCard(parent, name, color, size)
	local card = UIStyle.panel(parent, { top = UIStyle.lighten(color, 0.7), bottom = UIStyle.lighten(color, 0.2), radius = 16, border = 3, size = size, borderColor = WHITE })
	card.BackgroundTransparency = 0.06
	UIStyle.gloss(card)
	card.ZIndex = 4
	local titleLabel = UIStyle.label(card, { Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1, -8, 0, 22), Text = name, TextSize = 15, TextColor3 = C.Deep, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6 }, false)
	return card, titleLabel
end

local productDefinitions = ShopConfig.Robux and ShopConfig.Robux.Products or {}
local productCardEntries = {}
for index, key in ipairs({ "SmallPack", "MediumPack", "LargePack" }) do
	local offer = productDefinitions[key]
	if offer then
		local card = makeOfferCard(productRow, offer.name, C.Sun, UDim2.new(1 / 3, -5, 1, -4))
		card.LayoutOrder = index
		UIStyle.label(card, { Position = UDim2.new(0, 2, 0, 26), Size = UDim2.new(1, -4, 0, 24), Text = "💰", TextSize = 22, ZIndex = 6 }, false)
		UIStyle.label(card, { Position = UDim2.new(0, 2, 0, 49), Size = UDim2.new(1, -4, 0, 18), Text = formatNumber(offer.coins) .. " coins", TextSize = 11, TextColor3 = C.Deep, TextScaled = true, ZIndex = 6 }, false)
		local price = UIStyle.label(card, { Position = UDim2.new(0, 2, 0, 66), Size = UDim2.new(1, -4, 0, 16), Text = "R$ —", TextSize = 11, TextColor3 = C.Deep, ZIndex = 6 }, false)
		local buy = UIStyle.button(card, { color = C.Mint, text = "Buy", textSize = 12, position = UDim2.new(0.5, 0, 1, -3), anchor = Vector2.new(0.5, 1), size = UDim2.new(0.88, 0, 0, 27) })
		buy.ZIndex = 8
		local id = tonumber(offer.productId) or 0
		local configured = id > 0
		buy.Active = configured
		if not configured then UIStyle.setText(buy, "Unavailable") end
		buy.MouseButton1Click:Connect(function()
			if configured then MarketplaceService:PromptProductPurchase(player, id) end
		end)
		productCardEntries[key] = { id = id, price = price, buy = buy }
		if configured then table.insert(productPriceLabels, { id = id, label = price, infoType = Enum.InfoType.Product }) end
	end
end

makeSectionLabel("✨ Gamepasses", 3)
local passDefinitions = ShopConfig.Robux and ShopConfig.Robux.Gamepasses or {}
local passEntries = {}
local function createPassCard(key, offer, color, order, benefits)
	if not offer then return end
	local card = makeOfferCard(robuxPage, offer.name, color, UDim2.new(1, -12, 0, key == "VIP" and 136 or 112))
	card.LayoutOrder = order
	local details = UIStyle.label(card, {
		Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, key == "VIP" and 64 or 42),
		Text = benefits, TextSize = 13, TextColor3 = C.Deep, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 6,
	}, false)
	local price = UIStyle.label(card, { Position = UDim2.new(0, 12, 1, -36), Size = UDim2.new(0.42, -8, 0, 26), Text = "R$ —", TextSize = 15, TextColor3 = C.Deep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 }, false)
	local buy = UIStyle.button(card, { color = color, text = key == "VIP" and "Buy VIP" or "Buy", textSize = 15, anchor = Vector2.new(1, 1), position = UDim2.new(1, -10, 1, -6), size = UDim2.new(0.48, 0, 0, 32) })
	buy.ZIndex = 8
	local id = tonumber(offer.gamePassId) or 0
	local configured = id > 0
	if not configured then
		buy.Active = false
		UIStyle.setText(buy, "Unavailable")
	end
	local function updateOwnership()
		local owned = player:GetAttribute(key .. "Owned") == true
		buy.Visible = not owned
		price.Visible = not owned
		local seal = card:FindFirstChild("OwnedSeal")
		if owned and not seal then
			seal = UIStyle.panel(card, { top = C.Mint, bottom = UIStyle.darken(C.Mint, 0.2), radius = 14, border = 2, anchor = Vector2.new(1, 0), position = UDim2.new(1, -10, 0, 7), size = UDim2.fromOffset(72, 24) })
			seal.Name = "OwnedSeal"
			seal.ZIndex = 9
			UIStyle.label(seal, { Size = UDim2.fromScale(1, 1), Text = "Owned", TextSize = 13, ZIndex = 10 })
		elseif not owned and seal then
			seal:Destroy()
		end
	end
	updateOwnership()
	player:GetAttributeChangedSignal(key .. "Owned"):Connect(updateOwnership)
	buy.MouseButton1Click:Connect(function()
		if configured and player:GetAttribute(key .. "Owned") ~= true then
			MarketplaceService:PromptGamePassPurchase(player, id)
		end
	end)
	passEntries[key] = { id = id, price = price }
	if configured then table.insert(productPriceLabels, { id = id, label = price, infoType = Enum.InfoType.GamePass }) end
end

createPassCard("VIP", passDefinitions.VIP, C.Sun, 4, "🛟 Recover 1 stolen pet, once ever
✨ Permanent golden bubble ring
🏠 +1 pet display at home")
createPassCard("MoreSpace", passDefinitions.MoreSpace, C.Aqua, 5, "🐾 Carry up to 8 pets in each rarity tab")

for _, priceEntry in ipairs(productPriceLabels) do
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(priceEntry.id, priceEntry.infoType)
		end)
		if ok and info and info.PriceInRobux then
			priceEntry.label.Text = "R$ " .. tostring(info.PriceInRobux)
		end
	end)
end

local function refreshCards()
	local levels = readUpgrades()
	for upgradeId, entry in pairs(cards) do
		local level = math.clamp(math.floor(tonumber(levels[upgradeId]) or 0), 0, entry.definition.maxLevel)
		entry.levelLabel.Text = string.format("Level %d/%d", level, entry.definition.maxLevel)
		for i, dot in ipairs(entry.dots) do
			dot.BackgroundTransparency = i <= level and 0.02 or 0.32
			local gradient = dot:FindFirstChildOfClass("UIGradient")
			if gradient then
				local accent = UPGRADE_COLORS[upgradeId] or C.Aqua
				gradient.Color = ColorSequence.new(UIStyle.lighten(accent, i <= level and 0.25 or 0.62), i <= level and accent or UIStyle.lighten(accent, 0.35))
			end
		end
		local button = entry.buyButton
		button.Active = true
		if level >= entry.definition.maxLevel then
			UIStyle.setText(button, "MAX LEVEL")
			UIStyle.recolor(button, UPGRADE_COLORS[upgradeId] or C.Aqua)
		else
			UIStyle.setText(button, "🪙 " .. formatNumber(entry.definition.costs[level + 1]))
			UIStyle.recolor(button, UPGRADE_COLORS[upgradeId] or C.Aqua)
		end
	end
end

local function setTab(tabName)
	currentTab = tabName
	upgradeGrid.Visible = tabName == "Upgrades"
	robuxPage.Visible = tabName == "Robux"
	placeholder.Visible = tabName == "Decor"
	placeholder.Text = statusTexts[tabName] or "More bubbly goodies are coming soon!"
	for name, entry in pairs(tabButtons) do
		local active = name == tabName
		UIStyle.recolor(entry.button, active and C.Pink or UIStyle.darken(C.Aqua, 0.28))
		entry.stroke.Thickness = active and 4 or 2
		entry.stroke.Transparency = active and 0 or 0.3
	end
end

for index, tabName in ipairs(tabNames) do
	local button = UIStyle.button(tabBar, {
		color = C.Aqua, text = tabName, textSize = 15,
		position = UDim2.new((index - 1) / #tabNames, 3, 0, 3),
		size = UDim2.new(1 / #tabNames, -6, 1, -4),
	})
	button.ZIndex = 5
	local label = button:FindFirstChild("Label")
	if label then
		label.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MinTextSize = 10
		limit.MaxTextSize = 16
		limit.Parent = label
	end
	tabButtons[tabName] = { button = button, stroke = button:FindFirstChildOfClass("UIStroke") }
	button.MouseButton1Click:Connect(function() setTab(tabName) end)
end

local function openPanel()
	if panel.Visible then return end
	panel.Visible = true
	panelScale.Scale = 0.85
	TweenService:Create(panelScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end
local function closePanel()
	panel.Visible = false
end
openButton.MouseButton1Click:Connect(function()
	if panel.Visible then closePanel() else openPanel() end
end)
closeButton.MouseButton1Click:Connect(closePanel)

resultEvent.OnClientEvent:Connect(function(ok, message, upgradeId, newLevel)
	local entry = upgradeId and cards[upgradeId]
	if entry then entry.buyButton.Active = true end
	if ok then
		refreshCards()
		showToast("Upgrade unlocked!", C.Mint)
	else
		refreshCards()
		local messages = {
			["not enough coins"] = "Not enough coins yet!",
			["max level"] = "Already at max level!",
			["data not ready"] = "Your data is still loading.",
		}
		showToast(messages[message] or tostring(message or "Purchase failed"), C.Coral)
	end
end)

player:GetAttributeChangedSignal("Upgrades"):Connect(refreshCards)
refreshCards()
setTab("Upgrades")

RunService.RenderStepped:Connect(function(dt)
	if not panel.Visible then return end
	local t = os.clock()
	for _, bubble in ipairs(bubbles) do
		bubble.y -= bubble.speed * math.min(dt, 1 / 20)
		if bubble.y < -0.05 then
			bubble.y = 1.05
			bubble.x = rng:NextNumber(0.05, 0.95)
		end
		bubble.frame.Position = UDim2.new(bubble.x, math.sin(t * 1.2 + bubble.phase) * bubble.sway, bubble.y, 0)
	end
end)
