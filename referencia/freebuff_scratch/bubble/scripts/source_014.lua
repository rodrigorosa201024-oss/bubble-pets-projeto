ão (aba cheia): { name, rarity } ou nil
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

-- n