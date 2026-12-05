-- WorldSystem (ModuleScript) — ServerScriptService > Services > WorldSystem
-- As of Hero Bay V3 this system does ONE thing: the lighting polish
-- (clock time, atmosphere, sun rays, bloom — effects added only if
-- missing, so a designer's own Lighting setup is never overridden).
-- V7: bright afternoon instead of golden hour. The evening light +
-- atmosphere were washing the world's colours blue, so ClockTime
-- (14.2) and Atmosphere Density (0.22) are now SET unconditionally —
-- those two only — so colours read true. Sun rays and bloom stay
-- mild polish (0.08 / 0.25, unchanged).
-- V8: Atmosphere Color and Decay are set unconditionally too — the
-- place's saved Atmosphere was pinkish and the only-if-missing
-- creation values never overrode it; that was the pink wash over
-- the dirt in the owner's editor and Play views.
-- V12: midday sun. The 100–132-stud cliffs threw a giant shadow
-- across most of the map at ClockTime 14.2 (owner: "no shadow" —
-- the whole field sat in murky shade and the sky read pink/evening).
-- ClockTime is now 12.6 (near-overhead sun, so cliff shadows shrink
-- to thin strips at the wall bases) and Brightness / Ambient /
-- OutdoorAmbient / GlobalShadows are set unconditionally alongside
-- it, so an old saved place picks the whole midday setup up. Real
-- shadows stay ON (GlobalShadows true) — they just become short.
--
-- Everything else that used to live here is CUT by owner order in V3:
-- leaderstats Stars, collectible stars, bounce pads, speed pads and the
-- parkour treasure chest are all gone from the world, so their systems
-- went with them. If a feature ever comes back, it gets a fresh system —
-- nothing here waits around unused.

local Lighting = game:GetService("Lighting")

local WorldSystem = {}

function WorldSystem.start()
	-- V12: midday, set unconditionally — near-overhead sun so the
	-- cliffs stop shadowing the whole map; bright, even light.
	Lighting.ClockTime = 12.6
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(155, 155, 168)
	Lighting.OutdoorAmbient = Color3.fromRGB(185, 190, 205)
	Lighting.GlobalShadows = true -- keep real shadows; at noon they are short
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmo then
		atmo = Instance.new("Atmosphere", Lighting)
	end
	-- V8: colour/decay set unconditionally — a saved pinkish
	-- Atmosphere in the place was washing the dirt pale pink.
	atmo.Color = Color3.fromRGB(205, 218, 235)
	atmo.Decay = Color3.fromRGB(140, 160, 185)
	atmo.Density = 0.22 -- V7: thinner air, set unconditionally — colours read true
	if not Lighting:FindFirstChildOfClass("SunRaysEffect") then
		local rays = Instance.new("SunRaysEffect", Lighting)
		rays.Intensity = 0.08
	end
	if not Lighting:FindFirstChildOfClass("BloomEffect") then
		local bloom = Instance.new("BloomEffect", Lighting)
		bloom.Intensity = 0.25
		bloom.Size = 24
		bloom.Threshold = 1.2
	end
	print("[World] Hero Bay systems live: midday lighting set.")
end

return WorldSystem
