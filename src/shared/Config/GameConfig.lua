-- GameConfig
-- Global tuning. If a number gets balanced more than once, it lives here.

return {
	BeltSpeed = 14, -- studs/s. One speed for the whole game — merges never desync.
	MaxProductPerPlot = 60, -- live product cap. Past this it's physics cost for nothing.
	AutosaveSeconds = 60,

	Rebirth = {
		MultiplierPerRebirth = 0.5, -- +0.5x cash per rebirth, stacking
	},
}
