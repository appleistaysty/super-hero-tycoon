-- Format
-- Small shared helpers. Cash formatting is used by the HUD, the collector
-- display and button labels — one implementation, everywhere.

local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }

-- 12500 -> "12.5K", 900 -> "900"
function Format.Cash(amount)
	amount = math.floor(amount)
	local tier = 1
	while amount >= 1000 and tier < #SUFFIXES do
		amount = amount / 1000
		tier += 1
	end
	if tier == 1 then
		return tostring(amount)
	end
	return string.format("%.1f%s", amount, SUFFIXES[tier]):gsub("%.0", "")
end

return Format
