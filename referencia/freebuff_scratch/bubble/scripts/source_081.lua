ão nas outras
		if style.rainbow then
			shell.Color = hueColor(0.7)
			film.Color = hueColor(0.7, 0.15)
		else
			local isCommon = (style == STYLES.Common)
			film.Color = style.color:Lerp(hueColor(0.35), isCommon and 0.85 or 0.3)
		end

		-- reflexo virado para a c