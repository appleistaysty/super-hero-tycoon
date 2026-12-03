-- Upgrades
-- The global upgrade board at spawn. Bought with cash, capped levels,
-- exponential cost: Cost = BaseCost * CostGrowth ^ level.
-- PerLevel is a multiplier step (0.05 = +5% per level).

return {
	DropSpeed = { MaxLevel = 10, BaseCost = 250, CostGrowth = 1.8, PerLevel = 0.05 },
	ProductValue = { MaxLevel = 10, BaseCost = 250, CostGrowth = 1.8, PerLevel = 0.05 },
	WalkSpeed = { MaxLevel = 5, BaseCost = 500, CostGrowth = 2.2, PerLevel = 0.04 },
}
