local roots = {workspace, game:GetService('ReplicatedStorage'), game:GetService('ServerScriptService'), game:GetService('ServerStorage'), game:GetService('StarterGui'), game:GetService('StarterPlayer'), game:GetService('StarterPack')}
local list = {}
local function scan(o, path)
  if o:IsA('LuaSourceContainer') then
    table.insert(list, {path = path, src = o.Source or ''})
  end
  for _, k in ipairs(o:GetChildren()) do
    scan(k, path .. '/' .. k.Name)
  end
end
for _, r in ipairs(roots) do scan(r, r.Name) end
local n = 0
local total = 0
for _, it in ipairs(list) do
  local s = it.src:gsub('\r', '')
  local i = 1
  while i <= #s + 1 do
    local c = s:sub(i, i + 2999)
    print('@@S|' .. it.path .. '|' .. n .. '|' .. c:gsub('\n', '\\n'))
    n = n + 1
    i = i + 3000
    total = total + 1
  end
  print('@@SEND|' .. it.path .. '|' .. #s)
end
print('@@DONE|' .. #list .. '|' .. total)
