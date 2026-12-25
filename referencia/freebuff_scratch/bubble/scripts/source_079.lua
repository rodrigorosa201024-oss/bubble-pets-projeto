à medida que se aproxima do rebentar
		local wobble = math.sin(elapsed * (10 + 14 * p)) * (0.02 + 0.07 * p * p)
		local diameter = math.max(style.size * eased * (1 + wobble), 0.05)

		-- o centro fica logo acima da ponta, na dire