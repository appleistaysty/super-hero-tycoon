-- ProductionService
-- Droppers, conveyors, collector crediting.
-- Product parts are created, moved, destroyed and VALUED on the server.
-- Crediting goes through EconomyService:AddCash — never write cash here.

local ProductionService = {}

function ProductionService:Init()
	-- TODO: start/stop a plot's production when PlotService claims/frees it.
	-- Live product is capped per plot (see Config/GameConfig).
end

return ProductionService
