local function esc(s) return (s:gsub('[%c"\\]', function(c) if c == '"' then return '\\"' elseif c == '\\' then return '\\\\' else return string.format('\\u%04x', c:byte()) end end)) end
local function enc(v)
  local t = type(v)
  if t == 'table' then
    if #v > 0 then
      local out = {}
      for _, x in ipairs(v) do out[#out + 1] = enc(x) end
      return '[' .. table.concat(out, ',') .. ']'
    else
      local out = {}
      for k, x in pairs(v) do out[#out + 1] = '"' .. esc(tostring(k)) .. '":' .. enc(x) end
      return '{' .. table.concat(out, ',') .. '}'
    end
  elseif t == 'string' then
    return '"' .. esc(v) .. '"'
  elseif t == 'number' or t == 'boolean' then
    return tostring(v)
  else
    return '"' .. esc(tostring(v)) .. '"'
  end
end
local function w(o)
  local e = {n = o.Name, c = o.ClassName}
  if o:IsA('BasePart') or o:IsA('Model') then
    local ok, p = pcall(function() return o:GetPivot().Position end)
    if ok then e.p = math.floor(p.X * 10) / 10 .. ',' .. math.floor(p.Y * 10) / 10 .. ',' .. math.floor(p.Z * 10) / 10 end
  end
  if o:IsA('BasePart') then
    local s = o.Size
    e.s = math.floor(s.X * 10) / 10 .. ',' .. math.floor(s.Y * 10) / 10 .. ',' .. math.floor(s.Z * 10) / 10
  end
  if o:IsA('Model') or o:IsA('Folder') then
    local ok, m = pcall(function() return #o:GetDescendants() end)
    if ok then e.d = m end
  end
  local okA, at = pcall(function() return o:GetAttributes() end)
  if okA and next(at) then
    e.a = {}
    for k, v in pairs(at) do
      local ok, t = pcall(tostring, v)
      e.a[k] = ok and t or '?'
    end
  end
  if o:IsA('Script') or o:IsA('LocalScript') or o:IsA('ModuleScript') then
    e.src = #(o.Source or '')
  end
  local ks = {}
  for _, k in ipairs(o:GetChildren()) do
    local r = w(k)
    if r then table.insert(ks, r) end
  end
  if #ks > 0 then e.k = ks end
  return e
end
local r = {}
for _, s in ipairs({workspace, game:GetService('ReplicatedStorage'), game:GetService('ServerScriptService'), game:GetService('ServerStorage'), game:GetService('StarterGui'), game:GetService('StarterPlayer'), game:GetService('Lighting'), game:GetService('SoundService'), game:GetService('StarterPack'), game:GetService('Teams'), game:GetService('Chat')}) do
  table.insert(r, w(s))
end
local s = enc(r)
local i = 1
local n = 0
while i <= #s do
  print('@@T|' .. n .. '|' .. s:sub(i, i + 3999))
  n = n + 1
  i = i + 4000
end
print('@@TEND|' .. n .. '|' .. #s)
