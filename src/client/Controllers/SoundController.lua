-- SoundController
-- All game sounds go through here. Settings (Music/SFX toggles) come
-- from the player's profile via a remote, never a local guess.

local SoundController = {}

function SoundController:Init()
	-- TODO
end

function SoundController:Play(_soundName, _parent)
	-- TODO: pooled playback — clone, play, clean up on Ended
end

return SoundController
