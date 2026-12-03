-- Droppers
-- Dropper lines and their tiers. Rate = seconds between drops.
-- Value = cash the collector credits per product part.
-- Tier upgrades REPLACE the model — they never stack a second dropper.

return {
	Dropper1 = {
		Tiers = {
			{ Rate = 2.5, Value = 5, UpgradePrice = 0 },
			{ Rate = 2.2, Value = 8, UpgradePrice = 400 },
			{ Rate = 1.9, Value = 12, UpgradePrice = 1500 },
			{ Rate = 1.6, Value = 18, UpgradePrice = 5000 },
			{ Rate = 1.3, Value = 26, UpgradePrice = 15000 },
		},
	},
	-- TODO: Dropper2..5 as floors unlock
}
