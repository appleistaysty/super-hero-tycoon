-- PlotService
-- Claims and frees plots, owns the build-order state per plot.
-- A plot is one folder in Workspace/Plots, driven by the Plot class.

local PlotService = {}

function PlotService:Init()
	-- TODO: watch PlayerAdded/PlayerRemoving, claim first free plot,
	-- rebuild the player's base from their save, wipe on leave.
end

return PlotService
