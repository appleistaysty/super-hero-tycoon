-- DataService
-- Profiles, saving, session locking. The ONLY service that touches DataStore.
-- leaderstats is a view of the profile written by this service — nothing
-- else writes it, and no logic reads it back.

local DataService = {}

function DataService:Init()
	-- TODO: profile load on PlayerAdded, release on PlayerRemoving,
	-- autosave loop (60s). Session-locked profiles only.
end

function DataService:GetProfile(_player)
	-- TODO: return the player's loaded profile table (nil if not loaded yet)
	return nil
end

return DataService
