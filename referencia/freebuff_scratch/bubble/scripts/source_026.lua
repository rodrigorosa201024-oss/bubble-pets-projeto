🔄",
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
local pending = nil          -- pet novo 