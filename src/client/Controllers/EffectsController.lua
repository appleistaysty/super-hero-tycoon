-- EffectsController
-- Client-side juice only: build pops, collect bursts, hover motion.
-- The server announces events ("purchase happened"); effects play here.
-- The server never waits on an effect, and no effect runs on the server.

local EffectsController = {}

function EffectsController:Init()
	-- TODO: listen for effect remotes (purchase, collect, rebirth)
end

return EffectsController
