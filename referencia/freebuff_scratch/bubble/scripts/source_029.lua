🪙" .. currentSellPrice end,
	function() return C.Orange end,
	function()
		if selectedId then
			sellEvent:FireServer(selectedId)
		end
	end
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
	function() return "Sell new 