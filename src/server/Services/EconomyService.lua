-- EconomyService
-- The ONLY writer of cash. Purchases, collector crediting, rebirth.
-- Anything that gives or takes cash calls this service — the day two
-- scripts write cash directly is the day dupes start.
--
-- Prices are NEVER read from the client. The client names a button id,
-- this service checks the config price and the balance itself.

local EconomyService = {}

function EconomyService:Init()
	-- TODO: hook the purchase remote. Validate: button exists on the
	-- player's own plot, price from Config/BuildOrder, balance covers it,
	-- character is actually near the button.
end

function EconomyService:AddCash(_player, _amount, _reason)
	-- TODO: the single cash-writing function. _reason is a string used
	-- for logging ("collector", "rebirth", "upgrade-refund"...).
end

return EconomyService
