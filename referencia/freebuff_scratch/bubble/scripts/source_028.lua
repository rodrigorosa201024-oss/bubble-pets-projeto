õe no estado inicial.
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
	function() return "Sell 