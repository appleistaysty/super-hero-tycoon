-- Plot (class)
-- One instance per claimed plot. Holds the plot folder, the buttons the
-- player has bought this run, and the production objects on it.
-- Rebuilt from the save on claim; destroyed on free.

local Plot = {}
Plot.__index = Plot

function Plot.new(_plotFolder, _player)
	local self = setmetatable({}, Plot)
	-- TODO: store folder + owner, build nothing yet
	return self
end

function Plot:Destroy()
	-- TODO: wipe Build/Production children, free the plot
end

return Plot
