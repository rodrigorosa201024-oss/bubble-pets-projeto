óximo sopro).
function PrecisionUI.showResult(quality)
	local token = sessionToken

	local text, color
	if quality == "perfect" then
		text, color = "PERFECT!", C.Mint
	elseif quality == "good" then
		text, color = "GOOD!", C.Sun
	elseif quality == "miss" then
		text, color = "MISS!", C.Coral
	end

	if text then
		resultLabel.Text = text
		resultLabel.TextColor3 = color
		resultLabel.Visible = true
	end

	task.delay(0.6, function()
		if token ~= sessionToken then return end
		resultLabel.Visible = false
	end)
end

return PrecisionUIO