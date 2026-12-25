ão com o MESMO tempo que animou o marcador
	task.spawn(function()
		local ok, result = pcall(function()
			return releaseFunction:InvokeServer(elapsed)
		end)
		if ok and typeof(result) == "table" then
			PrecisionUI.showResult(result.quality)
		end
	end)
end

-- Premir: a bolha come