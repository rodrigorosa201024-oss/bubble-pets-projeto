ó ouvem um POP baixinho, sem efeitos
	BubbleFX.spawnBubble(tip, visual, BubbleFX.GROW_TIME, function(position)
		BubbleFX.playPop(position, visual, false)
	end, nil, true)
end)