-- UIController
-- The one HUD ScreenGui. Cash label, panel open/close, button wiring.
-- Panels are built from the same Config tables the server uses, so a
-- price change in config changes the UI with it.

local UIController = {}

function UIController:Init()
	-- TODO: build HUD, listen for cash-changed remote, tween the label
end

return UIController
