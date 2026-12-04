-- WorldBuilder (ModuleScript) — ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY V2: the world the tycoon plots sit in.
--
-- V2 is a ground-up quality pass over V1 (owner verdict on V1: too basic, too
-- small, ugly clouds / statue / paths). What changed:
--   · Land and water are real TERRAIN now — smooth voxel coastline and a hill,
--     not flat plastic discs stacked on a cylinder.
--   · Scale: the island is ~560 wide with room for MANY players — a big plaza,
--     promenade paths, three framed FUTURE PLOTS waiting for neighbours.
--   · The landmark is an abstract HERO ARCH with a glowing emblem ring —
--     geometric monuments look premium; box people look cheap. No statue.
--   · No clouds. Paths are promenades: borders, seams, lamps — not slabs.
--
-- Palette (shared with the tycoon building — one place, one colour story):
-- navy / gunmetal / gold / gold-soft / cyan / cream / slate / deep greens /
-- sand / water, cape red used sparingly, warm lamp light.
-- Real materials everywhere; SmoothPlastic only for neon accents.
-- Flicker rule: every overlay / trim sits at least 0.06 above its surface.
--
-- Interactivity lives in WorldSystem (stars / bounce / speed / chest), which
-- finds parts by attribute inside Workspace.World — the attribute contract
-- (BouncePower / SpeedBoost / Chest / ChestLid / StarId) must not change.
--
-- Replace logic: if Workspace.World is already BayVersion 2, return it
-- untouched. Any older world is destroyed (and our terrain cleared) and V2
-- is built fresh.

local WorldBuilder = {}

-- ===== Palette (the ONLY colours in the world) =====
local NAVY = Color3.fromRGB(27, 32, 46)
local GUNMETAL = Color3.fromRGB(45, 50, 66)
local GOLD = Color3.fromRGB(217, 164, 65)
local GOLD_SOFT = Color3.fromRGB(242, 228, 198)
local CYAN = Color3.fromRGB(70, 200, 255)
local CREAM = Color3.fromRGB(236, 232, 225)
local SLATE = Color3.fromRGB(96, 102, 118)
local LEAF = Color3.fromRGB(46, 110, 64)
local LEAF2 = Color3.fromRGB(58, 132, 78)
local LEAF_DARK = Color3.fromRGB(38, 94, 54)
local SAND = Color3.fromRGB(232, 208, 160)
local WATER = Color3.fromRGB(38, 110, 180)
local CAPE_RED = Color3.fromRGB(140, 40, 50)
local ROSE = Color3.fromRGB(227, 145, 159)
local WOOD = Color3.fromRGB(120, 82, 48)
local WOOD_DARK = Color3.fromRGB(74, 54, 36)
local RUBBER = Color3.fromRGB(38, 41, 50)
local PATH_COL = Color3.fromRGB(52, 58, 74)
local WARM = Color3.fromRGB(255, 214, 150)

-- ===== Small builders =====
local function P(parent, name, size, pos, color, mat, trans)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = trans or 0
	p.Anchored = true
	p.CanCollide = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Flat cylinder (disc) lying on the ground: cylinder axis is Y once rotated.
local function disc(parent, name, dia, thick, pos, color, mat, trans)
	local p = P(parent, name, Vector3.new(thick, dia, dia), pos, color, mat, trans)
	p.Shape = Enum.PartType.Cylinder
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	return p
end

-- Standing cylinder (pole / trunk / tower): a Cylinder part's length runs
-- along its local X, so rotate Z 90° to stand it upright, same trick as disc().
local function pole(parent, name, dia, height, pos, color, mat, trans)
	local p = P(parent, name, Vector3.new(height, dia, dia), pos, color, mat, trans)
	p.Shape = Enum.PartType.Cylinder
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	return p
end

local function ball(parent, name, size, pos, color, mat, trans)
	local p = P(parent, name, size, pos, color, mat, trans)
	p.Shape = Enum.PartType.Ball
	return p
end

-- Sign board. Text faces +Z (south, toward the reader) — per project rule that
-- means the SurfaceGui goes on Enum.NormalId.Back.
local function sign(parent, name, size, pos, text, textColor)
	local board = P(parent, name, size, pos, NAVY, Enum.Material.Metal)
	local sg = Instance.new("SurfaceGui", board)
	sg.Face = Enum.NormalId.Back
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	local t = Instance.new("TextLabel", sg)
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextColor3 = textColor
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	return board
end

-- One lamp post: gunmetal pole, warm glowing bulb, real light.
local function lamp(parent, x, z)
	pole(parent, "LampPost", 0.7, 5.5, Vector3.new(x, 3.0, z), GUNMETAL, Enum.Material.Metal)
	local bulb = ball(parent, "LampBulb", Vector3.new(1.4, 1.4, 1.4), Vector3.new(x, 6.1, z), GOLD_SOFT, Enum.Material.Neon)
	bulb.CanCollide = false
	local light = Instance.new("PointLight", bulb)
	light.Color = WARM
	light.Brightness = 1
	light.Range = 18
end

-- Promenade path: dark concrete centre, two gold-soft border strips floating
-- 0.1 above it, darker cross seams every 12 studs. alongX = runs east-west.
local function path(parent, cx, cz, length, width, alongX)
	if alongX then
		P(parent, "Path", Vector3.new(length, 0.36, width), Vector3.new(cx, 0, cz), PATH_COL, Enum.Material.Concrete)
		for _, s in ipairs({-1, 1}) do
			P(parent, "PathBorder", Vector3.new(length, 0.12, 0.8), Vector3.new(cx, 0.34, cz + s * (width / 2 - 0.4)), GOLD_SOFT, Enum.Material.Metal)
		end
		for off = -length / 2 + 6, length / 2 - 3, 12 do
			P(parent, "PathSeam", Vector3.new(0.6, 0.12, width - 1.7), Vector3.new(cx + off, 0.31, cz), NAVY, Enum.Material.Concrete)
		end
	else
		P(parent, "Path", Vector3.new(width, 0.36, length), Vector3.new(cx, 0, cz), PATH_COL, Enum.Material.Concrete)
		for _, s in ipairs({-1, 1}) do
			P(parent, "PathBorder", Vector3.new(0.8, 0.12, length), Vector3.new(cx + s * (width / 2 - 0.4), 0.34, cz), GOLD_SOFT, Enum.Material.Metal)
		end
		for off = -length / 2 + 6, length / 2 - 3, 12 do
			P(parent, "PathSeam", Vector3.new(width - 1.7, 0.12, 0.6), Vector3.new(cx, 0.31, cz + off), NAVY, Enum.Material.Concrete)
		end
	end
end

-- Gold trim frame around a square lawn (future plots + reuse).
local function goldFrame(parent, cx, cz, half)
	P(parent, "TrimN", Vector3.new(half * 2 + 1.2, 0.24, 1.2), Vector3.new(cx, 0.3, cz - half), GOLD, Enum.Material.Metal)
	P(parent, "TrimS", Vector3.new(half * 2 + 1.2, 0.24, 1.2), Vector3.new(cx, 0.3, cz + half), GOLD, Enum.Material.Metal)
	P(parent, "TrimW", Vector3.new(1.2, 0.24, half * 2 - 1.2), Vector3.new(cx - half, 0.3, cz), GOLD, Enum.Material.Metal)
	P(parent, "TrimE", Vector3.new(1.2, 0.24, half * 2 - 1.2), Vector3.new(cx + half, 0.3, cz), GOLD, Enum.Material.Metal)
end

function WorldBuilder.build()
	local Workspace = game:GetService("Workspace")

	-- ===== Replace logic =====
	local existing = Workspace:FindFirstChild("World")
	if existing then
		if existing:GetAttribute("BayVersion") == 2 then
			return existing
		end
		-- Older bay (V1): only our generated content lives in this place,
		-- so wiping the folder + terrain and rebuilding fresh is safe.
		existing:Destroy()
		Workspace.Terrain:Clear()
	end

	-- ===== Terrain: water, island, soft coastline, one hill =====
	local terrain = Workspace.Terrain
	terrain:FillBlock(CFrame.new(60, -9, -10), Vector3.new(1200, 10, 1200), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(0, -7, -10), Vector3.new(560, 14, 560), Enum.Material.Grass)
	-- Rounded rim: overlapping balls soften the block edge into coastline.
	-- (They read as smooth coastal headlands where they rise above y=0.)
	for i = 0, 9 do
		local a = math.rad(i * 36)
		local cx = math.cos(a) * 265
		local cz = -10 + math.sin(a) * 265
		local mat = (i % 2 == 0) and Enum.Material.Grass or Enum.Material.Sand
		terrain:FillBall(Vector3.new(cx, -12, cz), 55, mat)
	end
	-- Extra sand biased to the south / south-east beach side.
	for _, deg in ipairs({35, 60, 85, 110}) do
		local a = math.rad(deg)
		terrain:FillBall(Vector3.new(math.cos(a) * 265, -12, -10 + math.sin(a) * 265), 48, Enum.Material.Sand)
	end
	-- One gentle hill in the far north-west, behind the plots: silhouette + a star.
	terrain:FillBall(Vector3.new(-190, -8, -190), 60, Enum.Material.Grass)
	terrain:FillBall(Vector3.new(-190, 2, -190), 45, Enum.Material.Grass)
	terrain:FillBall(Vector3.new(-190, 10, -190), 30, Enum.Material.Grass)

	local world = Instance.new("Folder", Workspace)
	world.Name = "World"
	world:SetAttribute("BayVersion", 2)
	local m = Instance.new("Model", world)
	m.Name = "HeroBay"

	-- ===== Plot1 lawn frame + gold trim (the plot rectangle itself stays clear) =====
	disc(m, "PlotLawn", 155, 0.35, Vector3.new(0, 0, -20), LEAF, Enum.Material.Grass)
	P(m, "TrimNorth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.3, -66), GOLD, Enum.Material.Metal)
	P(m, "TrimSouth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.3, 26), GOLD, Enum.Material.Metal)
	P(m, "TrimWest", Vector3.new(1.2, 0.24, 90.8), Vector3.new(-61, 0.3, -20), GOLD, Enum.Material.Metal)
	P(m, "TrimEast", Vector3.new(1.2, 0.24, 90.8), Vector3.new(61, 0.3, -20), GOLD, Enum.Material.Metal)

	-- ===== Spawn plaza (south, centre (0, 95), radius ~48) =====
	-- Two concentric stone discs — a pattern, not one flat disc.
	local plazaOuter = disc(m, "Plaza", 96, 0.6, Vector3.new(0, 0, 95), SLATE, Enum.Material.Concrete) -- top y 0.3
	disc(m, "PlazaInner", 70, 0.46, Vector3.new(0, 0.15, 95), PATH_COL, Enum.Material.Concrete) -- top y 0.38
	-- Reflecting pool under the arch (glass, top ~0.46).
	disc(m, "ArchPool", 26, 0.3, Vector3.new(0, 0.31, 95), CYAN, Enum.Material.Glass, 0.4)
	-- Medallion ring of gold trim boxes around the pool, tangent-rotated.
	-- (r 15.5, not 12: the pool is r 13, so a r-12 ring would hide under the glass.)
	for i = 0, 15 do
		local a = math.rad(i * 22.5)
		local px = math.cos(a) * 15.5
		local pz = 95 + math.sin(a) * 15.5
		local trim = P(m, "MedallionTrim", Vector3.new(2.4, 0.18, 0.9), Vector3.new(px, 0.47, pz), GOLD, Enum.Material.Metal)
		trim.CFrame = CFrame.new(trim.Position) * CFrame.Angles(0, -a, 0)
	end

	local spawn = Instance.new("SpawnLocation", m)
	spawn.Name = "WorldSpawn"
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.Position = Vector3.new(0, 0.6, 128)
	spawn.Color = CYAN
	spawn.Material = Enum.Material.Neon
	spawn.Transparency = 0.35
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0

	-- ===== THE HERO ARCH — the landmark. No statue, no box person. =====
	-- Two tapered-look pillars leaning inward, gold bases / caps / inlays,
	-- a gold beam across the top, and the emblem ring floating in the middle.
	local arch = Instance.new("Model", m)
	arch.Name = "HeroArch"
	for _, s in ipairs({-1, 1}) do
		local tilt = math.rad(12 * s)
		local pillar = P(arch, "ArchPillar", Vector3.new(3.5, 17, 3.5), Vector3.new(7.2 * s, 8.3, 95), NAVY, Enum.Material.Metal)
		pillar.CFrame = CFrame.new(pillar.Position) * CFrame.Angles(0, 0, tilt)
		-- gold inlay strip down the front face (z is untouched by the Z-tilt)
		local inlay = P(arch, "ArchInlay", Vector3.new(0.7, 14.5, 0.14), Vector3.new(7.2 * s, 8.3, 96.83), GOLD, Enum.Material.Metal)
		inlay.CFrame = CFrame.new(inlay.Position) * CFrame.Angles(0, 0, tilt)
		-- gold cap where the pillar meets the beam
		local capPos = Vector3.new(5.56 * s, 16.0, 95)
		local cap = P(arch, "ArchCap", Vector3.new(4.3, 1.3, 4.3), capPos, GOLD, Enum.Material.Metal)
		cap.CFrame = CFrame.new(capPos) * CFrame.Angles(0, 0, tilt)
		-- gold base plinth (pillars rise out of the pool)
		P(arch, "ArchBase", Vector3.new(4.6, 1.5, 4.6), Vector3.new(8.6 * s, 0.75, 95), GOLD, Enum.Material.Metal)
	end
	P(arch, "ArchBeam", Vector3.new(17, 2.2, 4.4), Vector3.new(0, 17.7, 95), GOLD, Enum.Material.Metal)
	P(arch, "ArchBeamUnder", Vector3.new(14.5, 0.7, 3.6), Vector3.new(0, 16.25, 95), NAVY, Enum.Material.Metal)
	-- Emblem ring: 14 gold neon spheres in a circle facing south + cyan core.
	for i = 0, 13 do
		local a = math.rad(i * (360 / 14))
		local dot = ball(arch, "EmblemDot", Vector3.new(1.1, 1.1, 1.1), Vector3.new(math.cos(a) * 4.5, 11.9 + math.sin(a) * 4.5, 95), GOLD, Enum.Material.Neon)
		dot.CanCollide = false
	end
	local core = ball(arch, "EmblemCore", Vector3.new(1.6, 1.6, 1.6), Vector3.new(0, 11.9, 95), CYAN, Enum.Material.Neon)
	core.CanCollide = false
	local coreLight = Instance.new("PointLight", core)
	coreLight.Color = CYAN
	coreLight.Brightness = 1.2
	coreLight.Range = 26

	-- Lamps: 8 around the plaza, 2 flanking the main path, 1 on each side path.
	for i = 0, 7 do
		local a = math.rad(22.5 + i * 45)
		lamp(m, math.cos(a) * 40, 95 + math.sin(a) * 40)
	end
	lamp(m, -9.5, 38)
	lamp(m, 9.5, 38)
	lamp(m, 100, 101)
	lamp(m, -100, 89)

	-- 6 benches facing the arch
	for _, bp in ipairs({{-18, 72}, {18, 72}, {-18, 118}, {18, 118}, {-30, 95}, {30, 95}}) do
		local bx, bz = bp[1], bp[2]
		for s = -1, 1 do
			P(m, "BenchSlat", Vector3.new(4.4, 0.22, 0.7), Vector3.new(bx, 1.05, bz + s * 0.78), WOOD, Enum.Material.Wood)
		end
		P(m, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(bx - 1.8, 0.5, bz), GUNMETAL, Enum.Material.Metal)
		P(m, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(bx + 1.8, 0.5, bz), GUNMETAL, Enum.Material.Metal)
	end

	-- Flower beds at the plaza corners: bordered soil rectangles, 6 blooms each
	local bloomCols = {GOLD, CREAM, ROSE}
	for _, fb in ipairs({{-26, 64}, {26, 64}, {-26, 126}, {26, 126}}) do
		local fx, fz = fb[1], fb[2]
		P(m, "BedSoil", Vector3.new(7, 0.5, 4), Vector3.new(fx, 0.28, fz), WOOD_DARK, Enum.Material.SmoothPlastic)
		P(m, "BedEdge", Vector3.new(7.6, 0.7, 0.4), Vector3.new(fx, 0.35, fz - 2.0), WOOD, Enum.Material.Wood)
		P(m, "BedEdge", Vector3.new(7.6, 0.7, 0.4), Vector3.new(fx, 0.35, fz + 2.0), WOOD, Enum.Material.Wood)
		P(m, "BedEdge", Vector3.new(0.4, 0.7, 3.6), Vector3.new(fx - 3.6, 0.35, fz), WOOD, Enum.Material.Wood)
		P(m, "BedEdge", Vector3.new(0.4, 0.7, 3.6), Vector3.new(fx + 3.6, 0.35, fz), WOOD, Enum.Material.Wood)
		for i = 0, 5 do
			local bx = fx - 2.2 + (i % 3) * 2.2
			local bz = fz - 0.9 + math.floor(i / 3) * 1.8
			local bloom = ball(m, "Bloom", Vector3.new(0.85, 0.85, 0.85), Vector3.new(bx, 0.95, bz), bloomCols[(i % 3) + 1], Enum.Material.Neon)
			bloom.CanCollide = false
		end
	end

	-- Welcome sign where the main path leaves the plaza
	sign(m, "WelcomeSign", Vector3.new(22, 3.2, 0.4), Vector3.new(0, 4.4, 50), "HERO BAY", GOLD)
	P(m, "SignPost", Vector3.new(0.55, 4.4, 0.55), Vector3.new(-9.5, 2.2, 50), GUNMETAL, Enum.Material.Metal)
	P(m, "SignPost", Vector3.new(0.55, 4.4, 0.55), Vector3.new(9.5, 2.2, 50), GUNMETAL, Enum.Material.Metal)

	-- ===== Promenade paths =====
	path(m, 0, 36.5, 25, 14, false) -- plaza -> Plot1
	path(m, 95, 95, 110, 10, true) -- plaza -> training grounds
	path(m, -95, 95, 110, 10, true) -- plaza -> west
	path(m, -145, 75, 40, 10, false) -- west path -> pier connector

	-- Hedges flanking the main path (trimmed rows, gaps at both ends)
	for _, hx in ipairs({-8.6, 8.6}) do
		for _, hz in ipairs({31, 43}) do
			P(m, "Hedge", Vector3.new(1.2, 0.9, 9), Vector3.new(hx, 0.5, hz), LEAF_DARK, Enum.Material.Grass)
		end
	end

	-- ===== Future plots — framed empty lawns, so the bay feels multiplayer-big =====
	for _, fp in ipairs({{-175, -30}, {180, -40}, {0, -185}}) do
		local fx, fz = fp[1], fp[2]
		disc(m, "FutureLawn", 120, 0.35, Vector3.new(fx, 0, fz), LEAF, Enum.Material.Grass)
		goldFrame(m, fx, fz, 60)
		sign(m, "FutureSign", Vector3.new(18, 2.6, 0.4), Vector3.new(fx, 3.4, fz + 52), "FUTURE HERO PLOT", GOLD)
		P(m, "SignPost", Vector3.new(0.5, 3.4, 0.5), Vector3.new(fx - 7.5, 1.7, fz + 52), GUNMETAL, Enum.Material.Metal)
		P(m, "SignPost", Vector3.new(0.5, 3.4, 0.5), Vector3.new(fx + 7.5, 1.7, fz + 52), GUNMETAL, Enum.Material.Metal)
	end

	-- ===== Training grounds (east, centre (150, 35)) =====
	disc(m, "TrainingGround", 120, 0.5, Vector3.new(150, 0, 35), RUBBER, Enum.Material.Concrete) -- top y 0.25
	for _, bp in ipairs({{120, 10}, {178, 60}, {128, 62}}) do
		local pad = disc(m, "BouncePad", 9, 0.6, Vector3.new(bp[1], 0.55, bp[2]), CYAN, Enum.Material.Neon)
		pad:SetAttribute("BouncePower", 68)
	end
	-- Speed pad ON the east path
	local speedPad = P(m, "SpeedPad", Vector3.new(14, 0.35, 9), Vector3.new(70, 0.4, 95), CYAN, Enum.Material.Neon, 0.15)
	speedPad.CanCollide = false
	speedPad:SetAttribute("SpeedBoost", true)

	-- Parkour spiral around (168, 35): 9 steps climbing to the chest platform
	for i = 0, 8 do
		local a = math.rad(i * 45)
		local x = 168 + math.cos(a) * 19
		local z = 35 + math.sin(a) * 19
		local y = 2 + i * 2.3
		P(m, "ParkourStep", Vector3.new(7, 0.7, 7), Vector3.new(x, y, z), NAVY, Enum.Material.Metal)
		P(m, "ParkourTrim", Vector3.new(7.4, 0.12, 7.4), Vector3.new(x, y + 0.47, z), GOLD, Enum.Material.Metal)
	end
	P(m, "PeakPlatform", Vector3.new(13, 0.9, 13), Vector3.new(168, 22.4, 35), GOLD, Enum.Material.Metal) -- top y 22.85
	-- Treasure chest on the peak (WorldSystem listens for the Chest pad)
	P(m, "ChestBase", Vector3.new(4.4, 2.4, 3.2), Vector3.new(168, 24.05, 32.5), WOOD, Enum.Material.Wood)
	local lid = P(m, "ChestLid", Vector3.new(4.4, 1.1, 3.2), Vector3.new(168, 25.8, 32.5), WOOD_DARK, Enum.Material.Wood)
	lid:SetAttribute("ChestLid", true)
	P(m, "ChestLock", Vector3.new(1, 1.4, 0.4), Vector3.new(168, 23.5, 34.25), GOLD, Enum.Material.Metal)
	local chestPad = disc(m, "ChestPad", 6, 0.5, Vector3.new(168, 23.1, 38.5), GOLD, Enum.Material.Neon, 0.2)
	chestPad:SetAttribute("Chest", true)

	-- ===== Pier + lighthouse (west) =====
	-- The pier is individual planks with gaps — crafted, not one slab.
	-- Terrain water top is y ~-4; the deck rides at top y 1.0.
	for i = 0, 11 do
		local px = -152.6 - i * 5.35
		P(m, "PierPlank", Vector3.new(5.2, 0.5, 9.6), Vector3.new(px, 0.75, 55), WOOD, Enum.Material.Wood)
	end
	for _, px in ipairs({-155, -180, -205}) do
		for _, pz in ipairs({51, 59}) do
			pole(m, "PierPost", 0.9, 8, Vector3.new(px, -2.5, pz), WOOD_DARK, Enum.Material.Wood)
		end
	end
	-- Two simple boats floating beside the pier (hull + trim + cabin + mast)
	for _, bt in ipairs({{-185, 68, 0}, {-200, 40, 12}}) do
		local bx, bz, tilt = bt[1], bt[2], bt[3]
		local boat = Instance.new("Model", m)
		boat.Name = "Boat"
		local hull = P(boat, "Hull", Vector3.new(13, 2.2, 4.6), Vector3.new(bx, -5.2, bz), NAVY, Enum.Material.Metal)
		hull.CFrame = CFrame.new(hull.Position) * CFrame.Angles(0, math.rad(tilt), 0)
		local trim = P(boat, "HullTrim", Vector3.new(13.4, 0.5, 5.0), Vector3.new(bx, -4.05, bz), GOLD, Enum.Material.Metal)
		trim.CFrame = CFrame.new(trim.Position) * CFrame.Angles(0, math.rad(tilt), 0)
		local cabin = P(boat, "Cabin", Vector3.new(4.5, 2.2, 3.4), Vector3.new(bx - 1, -2.9, bz), CREAM, Enum.Material.SmoothPlastic)
		cabin.CFrame = CFrame.new(cabin.Position) * CFrame.Angles(0, math.rad(tilt), 0)
		pole(boat, "Mast", 0.35, 7, Vector3.new(bx + 2.5, -0.2, bz), WOOD_DARK, Enum.Material.Wood)
	end
	-- Lighthouse at (-165, -55): stone base, white tower, navy stripes, gold lamp
	disc(m, "LighthouseBase", 17, 0.6, Vector3.new(-165, 0, -55), SLATE, Enum.Material.Concrete) -- top y 0.3
	pole(m, "LighthouseTower", 9, 26, Vector3.new(-165, 13.3, -55), CREAM, Enum.Material.SmoothPlastic)
	for _, sy in ipairs({9, 17}) do
		disc(m, "LighthouseStripe", 9.6, 2.5, Vector3.new(-165, sy, -55), NAVY, Enum.Material.SmoothPlastic)
	end
	disc(m, "LighthouseRim", 10, 0.7, Vector3.new(-165, 26.6, -55), GUNMETAL, Enum.Material.Metal)
	local lampGlass = pole(m, "LampGlass", 5.5, 2.6, Vector3.new(-165, 28.2, -55), CYAN, Enum.Material.Glass, 0.4)
	lampGlass.CanCollide = false
	local lampBall = ball(m, "LighthouseLamp", Vector3.new(2.2, 2.2, 2.2), Vector3.new(-165, 28.2, -55), GOLD, Enum.Material.Neon)
	lampBall.CanCollide = false
	local lampLight = Instance.new("PointLight", lampBall)
	lampLight.Color = WARM
	lampLight.Brightness = 1.6
	lampLight.Range = 42
	disc(m, "LighthouseRoof", 8, 0.6, Vector3.new(-165, 29.9, -55), NAVY, Enum.Material.Metal)

	-- ===== Beach (south-east, on the sand rim) =====
	for _, ub in ipairs({{120, 132}, {140, 150}, {165, 138}, {185, 158}}) do
		local ux, uz = ub[1], ub[2]
		pole(m, "UmbrellaPole", 0.35, 5.5, Vector3.new(ux, 2.6, uz), WOOD_DARK, Enum.Material.Wood)
		local hat = ball(m, "UmbrellaHat", Vector3.new(7.5, 2, 7.5), Vector3.new(ux, 5.6, uz), GOLD_SOFT, Enum.Material.SmoothPlastic)
		hat.CanCollide = false
	end
	for _, lg in ipairs({{128, 142}, {152, 160}, {172, 148}}) do
		local lx, lz = lg[1], lg[2]
		P(m, "Lounger", Vector3.new(2.2, 0.4, 5), Vector3.new(lx, 0.5, lz), CREAM, Enum.Material.Wood)
		local back = P(m, "LoungerBack", Vector3.new(2.2, 0.35, 2.4), Vector3.new(lx, 1.1, lz - 3.2), CREAM, Enum.Material.Wood)
		back.CFrame = CFrame.new(back.Position) * CFrame.Angles(math.rad(-35), 0, 0)
	end
	-- Beach volleyball net
	pole(m, "NetPole", 0.3, 6, Vector3.new(145, 3, 150), GUNMETAL, Enum.Material.Metal)
	pole(m, "NetPole", 0.3, 6, Vector3.new(155, 3, 150), GUNMETAL, Enum.Material.Metal)
	local net = P(m, "VolleyNet", Vector3.new(10, 3, 0.2), Vector3.new(150, 3.8, 150), CREAM, Enum.Material.SmoothPlastic, 0.35)
	net.CanCollide = false

	-- ===== Nature: trees, coastal rocks =====
	-- Canopy uses three greens for depth; sizes vary ±30% so it doesn't look stamped.
	local treePos = {
		{-95, -75}, {-45, -115}, {35, -125}, {95, -100}, {145, -70},
		{-150, -120}, {-95, -160}, {60, -165}, {120, -150}, {-230, -40},
		{235, -90}, {90, 150}, {-90, 150}, {-75, -45}, {75, -40},
		{215, 60}, {-235, 120}, {-215, -150}, {-90, -215}, {100, -215},
	}
	local treeScale = {1, 0.8, 1.25, 1.1, 0.9}
	for i, tp in ipairs(treePos) do
		local x, z = tp[1], tp[2]
		local s = treeScale[(i % #treeScale) + 1]
		pole(m, "TreeTrunk", 1.7 * s, 7 * s, Vector3.new(x, 3.5 * s, z), WOOD, Enum.Material.Wood)
		ball(m, "Canopy", Vector3.new(7.5 * s, 7.5 * s, 7.5 * s), Vector3.new(x, 9 * s, z), LEAF, Enum.Material.Grass)
		ball(m, "Canopy", Vector3.new(5.5 * s, 5.5 * s, 5.5 * s), Vector3.new(x + 1.5 * s, 11.5 * s, z), LEAF2, Enum.Material.Grass)
		ball(m, "Canopy", Vector3.new(4.5 * s, 4.5 * s, 4.5 * s), Vector3.new(x - 2 * s, 11 * s, z + 1), LEAF_DARK, Enum.Material.Grass)
	end
	-- Rock clusters around the coastline: squashed grey balls, half-buried.
	local rockPos = {
		{240, 30}, {170, 190}, {60, 255}, {-80, 250}, {-200, 160},
		{-255, 20}, {-230, -110}, {-130, -225}, {10, -262}, {150, -215},
	}
	for _, rp in ipairs(rockPos) do
		local rx, rz = rp[1], rp[2]
		ball(m, "Rock", Vector3.new(7, 4, 6), Vector3.new(rx, 0.2, rz), SLATE, Enum.Material.Rock)
		ball(m, "Rock", Vector3.new(5, 3, 4.5), Vector3.new(rx + 4.5, 0.1, rz + 2), SLATE, Enum.Material.Rock)
		ball(m, "Rock", Vector3.new(4, 2.5, 3.5), Vector3.new(rx - 4, 0.1, rz + 3), SLATE, Enum.Material.Rock)
	end

	-- ===== Collectible stars (WorldSystem spins + collects them) =====
	-- All three parts of a star are centred on the core, so the model can pivot around it.
	-- Hill star sits on the NW hill's south-east slope: the stacked terrain balls
	-- put the surface at ~y 18 there (the hilltop itself is ~40, too steep to use).
	local starPos = {
		{0, 3.4, 70}, {8, 3.4, 95}, {0, 3.4, 45}, {-136, 20.5, -190}, {-175, 3.2, -30},
		{180, 3.2, -40}, {0, 3.2, -185}, {-210, 3.4, 55}, {-165, 11, -48}, {160, 3.4, 150},
		{150, 3.4, 5}, {154.6, 15.7, 21.6}, {168, 25.8, 26}, {-70, 3.2, 30}, {70, 3.2, 30},
		{120, 4, -110}, {-120, 4, -120}, {-205, 3.4, 38},
	}
	for i, sp in ipairs(starPos) do
		local star = Instance.new("Model", m)
		star.Name = "Star"
		local core = ball(star, "StarCore", Vector3.new(1.7, 1.7, 1.7), Vector3.new(sp[1], sp[2], sp[3]), GOLD, Enum.Material.Neon)
		core.CanCollide = false
		core:SetAttribute("StarId", i)
		local armH = P(star, "StarArmH", Vector3.new(3.6, 0.7, 0.7), core.Position, GOLD, Enum.Material.Neon)
		armH.CanCollide = false
		local armV = P(star, "StarArmV", Vector3.new(0.7, 3.6, 0.7), core.Position, GOLD, Enum.Material.Neon)
		armV.CanCollide = false
		star.PrimaryPart = core
	end

	m.PrimaryPart = plazaOuter
	print("[World] Hero Bay V2 built: terrain island + hill, arch plaza, 3 future plots, training grounds, pier + lighthouse, beach, " .. #starPos .. " stars.")
	return world
end

return WorldBuilder
