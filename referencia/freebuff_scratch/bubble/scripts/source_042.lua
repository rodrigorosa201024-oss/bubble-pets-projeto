ácil de tocar)
	for _, b in ipairs(bubbles) do
		local s = b.state
		if b.id ~= selectedId then
			s.pos += s.vel * dt
		end
		if s.pos.X < r then s.pos = Vector2.new(r, s.pos.Y); s.vel = Vector2.new(math.abs(s.vel.X), s.vel.Y) end
		if s.pos.X > size.X - r then s.pos = Vector2.new(size.X - r, s.pos.Y); s.vel = Vector2.new(-math.abs(s.vel.X), s.vel.Y) end
		if s.pos.Y < topLimit then s.pos = Vector2.new(s.pos.X, topLimit); s.vel = Vector2.new(s.vel.X, math.abs(s.vel.Y)) end
		if s.pos.Y > bottomLimit then
			-- sobe devagar para a zona livre (sem "saltar")
			s.pos = Vector2.new(s.pos.X, math.max(bottomLimit, s.pos.Y - 500 * dt))
			s.vel = Vector2.new(s.vel.X, -math.abs(s.vel.Y))
		end
	end

	-- colis