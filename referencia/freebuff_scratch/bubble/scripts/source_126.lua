á!)
local releaseFunction = getOrCreate("RemoteFunction", "BubbleRelease") -- cliente -> servidor: "larguei agora"
local showEvent = getOrCreate("RemoteEvent", "BubbleShow")             -- servidor -> outros: "est