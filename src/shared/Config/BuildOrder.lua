-- BuildOrder
-- Every purchase button in the base, in order.
-- A button appears only when `Requires` is bought. Prices are tuned HERE,
-- never in scripts. `Unlocks` names what appears (model key in the plot
-- template / production config id).
--
-- Shape per entry:
-- { Id = "...", Price = 0, Requires = "..." or nil, Unlocks = "..." }

return {
	{ Id = "collector", Price = 0, Requires = nil, Unlocks = "Collector" },
	{ Id = "dropper1", Price = 50, Requires = "collector", Unlocks = "Dropper1" },
	-- TODO: the full ~40-button order (see the structure doc, section 7)
}
