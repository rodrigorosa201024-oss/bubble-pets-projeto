ço)
			local target = root.CFrame * BASE_OFFSET

			-- suaviza o seguimento
			local current = smoothed[player]
			if not current then
				current = target
			else
				current = current:Lerp(target, alpha)
			end
			smoothed[player] = current

			-- balan