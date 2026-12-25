ões bolha-bolha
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
					sb.pos += n * overlap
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

	-- pets do cart