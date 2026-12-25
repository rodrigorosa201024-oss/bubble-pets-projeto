íticas)
	if style.sparkle and (not isViewer or style.flash >= 4) then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Rate = 10 + style.flash * 2
		emitter.Lifetime = NumberRange.new(0.6, 1)
		emitter.Speed = NumberRange.new(0.5, 1.5)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Shape = Enum.ParticleEmitterShape.Sphere
		emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter.LightEmission = 1
		emitter.Color = sequenceFor(style)
		emitter.Parent = shell
	end

	local startTime = os.clock()
	local finished = false
	local connection
	local lastCenter = tip.WorldPosition

	local function finish(completed)
		if finished then return end
		finished = true
		if connection then connection:Disconnect() end
		container:Destroy()
		if completed then
			if onDone then onDone(lastCenter) end
		else
			if onCancel then onCancel() end
		end
	end

	-- rebenta a bolha onde ela estiver (com efeitos de quem soprou)
	local function popNow()
		if finished then return end
		local center = lastCenter
		finish(true)
		if not isViewer then
			BubbleFX.playPop(center, rarityName, true)
		end
	end

	connection = RunService.RenderStepped:Connect(function()
		if not tip:IsDescendantOf(workspace) then
			finish(false)
			return
		end

		local elapsed = os.clock() - startTime
		local p = math.clamp(elapsed / growTime, 0, 1)
		local eased = 1 - (1 - p) ^ 3

		-- tremor: aumenta 