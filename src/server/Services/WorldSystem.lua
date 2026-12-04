-- WorldSystem (ModuleScript) — ServerScriptService > Services > WorldSystem
-- As of Hero Bay V3 this system does ONE thing: the golden-hour lighting
-- polish (clock time, atmosphere, sun rays, bloom — each added only if
-- missing, so a designer's own Lighting setup is never overridden).
--
-- Everything else that used to live here is CUT by owner order in V3:
-- leaderstats Stars, collectible stars, bounce pads, speed pads and the
-- parkour treasure chest are all gone from the world, so their systems
-- went with them. If a feature ever comes back, it gets a fresh system —
-- nothing here waits around unused.

local Lighting = game:GetService("Lighting")

local WorldSystem = {}

function WorldSystem.start()
	Lighting.ClockTime = 17.3
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmo = Instance.new("Atmosphere", Lighting)
		atmo.Density = 0.28
		atmo.Color = Color3.fromRGB(242, 228, 198)
		atmo.Decay = Color3.fromRGB(27, 32, 46)
	end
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
	print("[World] Hero Bay systems live: golden-hour lighting set.")
end

return WorldSystem
