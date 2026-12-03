-- WorldBuilder (ModuleScript) — ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY: the world the tycoon plot sits in.
--
-- One place, one palette — it has to feel like it belongs to the same game as the
-- dark gunmetal + gold + cyan hero-tech building on the plot: deep navy, gunmetal,
-- gold, cream, slate stone, deep green, sand, open water. No rainbow, no toy colours.
--
-- Layout:
--   · The tycoon plot (x -61..61, z -66..26) stays clear — only a lawn frame + gold trim.
--   · South: spawn plaza with the hero statue, lamps, benches, flower beds.
--   · East:  training grounds — bounce pads, parkour spiral, treasure chest.
--   · West:  a long pier over the water, two boats, and the lighthouse.
--   · Rim:   trees, beach corner, clouds, two far silhouette islets, 15 stars to collect.
--
-- Interactivity lives in WorldSystem (stars / bounce / speed / chest). This file only builds.
-- Builds ONLY new instances; if Workspace.World already exists it returns it untouched.
-- Flicker rule: every overlay / trim / thin part sits at least 0.06 above the surface under it.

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

-- Standing cylinder (pole / trunk / tower): a Cylinder part's length runs along
-- its local X, so rotate Z 90° to stand it upright, same trick as disc().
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

function WorldBuilder.build()
	local Workspace = game:GetService("Workspace")
	if Workspace:FindFirstChild("World") then
		return Workspace.World
	end
	local world = Instance.new("Folder", Workspace)
	world.Name = "World"
	local m = Instance.new("Model", world)
	m.Name = "HeroBay"

	-- ===== Ocean + island body =====
	local ocean = P(m, "Ocean", Vector3.new(1600, 1, 1600), Vector3.new(60, -7, -10), WATER, Enum.Material.SmoothPlastic, 0.25)
	ocean.CanCollide = false
	disc(m, "IslandRock", 250, 26, Vector3.new(0, -16, -10), SLATE, Enum.Material.Rock)
	disc(m, "IslandSand", 390, 3, Vector3.new(0, -3.4, -10), SAND, Enum.Material.Sand)
	disc(m, "IslandGrass", 350, 4, Vector3.new(0, -2, -10), LEAF2, Enum.Material.Grass)

	-- ===== Plot lawn frame + gold trim (the plot rectangle itself stays clear) =====
	disc(m, "PlotLawn", 155, 0.35, Vector3.new(0, 0, -20), LEAF, Enum.Material.Grass)
	-- 4 thin gold bars framing x -61..61, z -66..26. Tops at 0.42, lawn top is 0.18 — no coplanar faces.
	P(m, "TrimNorth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.3, -66), GOLD, Enum.Material.Metal)
	P(m, "TrimSouth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.3, 26), GOLD, Enum.Material.Metal)
	P(m, "TrimWest", Vector3.new(1.2, 0.24, 90.8), Vector3.new(-61, 0.3, -20), GOLD, Enum.Material.Metal)
	P(m, "TrimEast", Vector3.new(1.2, 0.24, 90.8), Vector3.new(61, 0.3, -20), GOLD, Enum.Material.Metal)

	-- ===== Spawn plaza (south) =====
	disc(m, "Plaza", 66, 0.6, Vector3.new(0, 0, 82), SLATE, Enum.Material.Concrete) -- top y 0.3

	local spawn = Instance.new("SpawnLocation", m)
	spawn.Name = "WorldSpawn"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = Vector3.new(0, 0.6, 112)
	spawn.Color = CYAN
	spawn.Material = Enum.Material.Neon
	spawn.Transparency = 0.35
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0

	-- Reflecting pool ring around the statue pedestal (glass, sits 0.14 above plaza top)
	disc(m, "StatuePool", 20, 0.25, Vector3.new(0, 0.32, 82), CYAN, Enum.Material.Glass, 0.4)

	-- Hero statue — abstract figure from primitives, ~14 studs tall on its pedestal
	local statue = Instance.new("Model", m)
	statue.Name = "HeroStatue"
	disc(statue, "PedestalBase", 10, 1.4, Vector3.new(0, 1.0, 82), CREAM, Enum.Material.Marble)
	disc(statue, "PedestalTop", 6.5, 1.1, Vector3.new(0, 2.25, 82), CREAM, Enum.Material.Marble)
	P(statue, "LegL", Vector3.new(1.1, 3.2, 1.3), Vector3.new(-0.75, 4.4, 82), NAVY, Enum.Material.Metal)
	P(statue, "LegR", Vector3.new(1.1, 3.2, 1.3), Vector3.new(0.75, 4.4, 82), NAVY, Enum.Material.Metal)
	P(statue, "Torso", Vector3.new(3.4, 3.8, 1.9), Vector3.new(0, 7.9, 82), NAVY, Enum.Material.Metal)
	local emblem = ball(statue, "Emblem", Vector3.new(1.3, 1.3, 1.3), Vector3.new(0, 8.4, 83.15), GOLD, Enum.Material.Neon)
	emblem.CanCollide = false
	ball(statue, "Head", Vector3.new(1.9, 1.9, 1.9), Vector3.new(0, 10.75, 82), GOLD, Enum.Material.Metal)
	P(statue, "ArmL", Vector3.new(1.0, 3.4, 1.0), Vector3.new(-2.25, 7.5, 82), NAVY, Enum.Material.Metal)
	local armR = P(statue, "ArmRaised", Vector3.new(1.0, 4.4, 1.0), Vector3.new(2.75, 9.9, 82), NAVY, Enum.Material.Metal)
	armR.CFrame = CFrame.new(armR.Position) * CFrame.Angles(0, 0, math.rad(-28))
	local cape = Instance.new("WedgePart", statue)
	cape.Name = "Cape"
	cape.Size = Vector3.new(3.6, 5.6, 1.1)
	cape.Position = Vector3.new(0, 7.2, 80.6)
	cape.Color = CAPE_RED
	cape.Material = Enum.Material.SmoothPlastic
	cape.Anchored = true
	cape.CFrame = CFrame.new(cape.Position) * CFrame.Angles(math.rad(-8), 0, 0)

	-- Ring of 8 lamp posts around the plaza (offset 22.5° so none blocks the spawn pad)
	for i = 0, 7 do
		local a = math.rad(22.5 + i * 45)
		local x = math.cos(a) * 26
		local z = 82 + math.sin(a) * 26
		local lampPost = pole(m, "LampPost", 0.7, 5.5, Vector3.new(x, 3.0, z), GUNMETAL, Enum.Material.Metal)
		lampPost.Shape = Enum.PartType.Cylinder
		local bulb = ball(m, "LampBulb", Vector3.new(1.4, 1.4, 1.4), Vector3.new(x, 6.1, z), GOLD_SOFT, Enum.Material.Neon)
		bulb.CanCollide = false
		local light = Instance.new("PointLight", bulb)
		light.Color = WARM
		light.Brightness = 1
		light.Range = 18
	end

	-- 4 benches facing the statue
	for _, bp in ipairs({{-16, 66}, {16, 66}, {-16, 98}, {16, 98}}) do
		local bx, bz = bp[1], bp[2]
		for s = -1, 1 do
			P(m, "BenchSlat", Vector3.new(4.4, 0.22, 0.7), Vector3.new(bx, 1.05, bz + s * 0.78), WOOD, Enum.Material.Wood)
		end
		P(m, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(bx - 1.8, 0.5, bz), GUNMETAL, Enum.Material.Metal)
		P(m, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(bx + 1.8, 0.5, bz), GUNMETAL, Enum.Material.Metal)
	end

	-- Signs
	sign(m, "WelcomeSign", Vector3.new(20, 3, 0.4), Vector3.new(0, 4.2, 56), "HERO BAY", GOLD)
	P(m, "SignPost", Vector3.new(0.55, 4.2, 0.55), Vector3.new(-8.5, 2.1, 56), GUNMETAL, Enum.Material.Metal)
	P(m, "SignPost", Vector3.new(0.55, 4.2, 0.55), Vector3.new(8.5, 2.1, 56), GUNMETAL, Enum.Material.Metal)
	sign(m, "TrainingSign", Vector3.new(17, 2.4, 0.4), Vector3.new(30, 3.6, 60), "TRAINING GROUNDS", CYAN)
	P(m, "SignPost", Vector3.new(0.55, 3.6, 0.55), Vector3.new(30, 1.8, 60), GUNMETAL, Enum.Material.Metal)
	-- small gold arrow beside the training sign, pointing east
	P(m, "ArrowShaft", Vector3.new(3.2, 0.5, 0.5), Vector3.new(40.6, 3.6, 60), GOLD, Enum.Material.Metal)
	local arrowHead = Instance.new("WedgePart", m)
	arrowHead.Name = "ArrowHead"
	arrowHead.Size = Vector3.new(1.8, 1.8, 0.5)
	arrowHead.Position = Vector3.new(43.1, 3.6, 60)
	arrowHead.Color = GOLD
	arrowHead.Material = Enum.Material.Metal
	arrowHead.Anchored = true
	arrowHead.CFrame = CFrame.new(arrowHead.Position) * CFrame.Angles(0, math.rad(-90), math.rad(90))

	-- ===== Paths (tops at y 0.16, tucked just under the plaza edge — different heights, no coplanar) =====
	P(m, "PathMain", Vector3.new(10, 0.32, 23), Vector3.new(0, 0, 38.5), PATH_COL, Enum.Material.Concrete)
	P(m, "PathEast", Vector3.new(90, 0.32, 8), Vector3.new(77, 0, 82), PATH_COL, Enum.Material.Concrete)
	P(m, "PathWest", Vector3.new(90, 0.32, 8), Vector3.new(-77, 0, 82), PATH_COL, Enum.Material.Concrete)

	-- ===== Training grounds (east) =====
	disc(m, "TrainingGround", 95, 0.5, Vector3.new(130, 0, 30), RUBBER, Enum.Material.Concrete) -- top y 0.25
	for _, bp in ipairs({{105, 12}, {150, 52}, {148, 8}}) do
		local pad = disc(m, "BouncePad", 8, 0.6, Vector3.new(bp[1], 0.55, bp[2]), CYAN, Enum.Material.Neon)
		pad:SetAttribute("BouncePower", 68)
	end
	local speedPad = P(m, "SpeedPad", Vector3.new(12, 0.35, 8), Vector3.new(60, 0.35, 82), CYAN, Enum.Material.Neon, 0.15)
	speedPad.CanCollide = false
	speedPad:SetAttribute("SpeedBoost", true)

	-- Parkour spiral around (150, 30): 8 platforms climbing to the chest platform
	for i = 0, 7 do
		local a = math.rad(i * 45)
		local x = 150 + math.cos(a) * 17
		local z = 30 + math.sin(a) * 17
		local y = 2 + i * 2.3
		P(m, "ParkourStep", Vector3.new(6.5, 0.7, 6.5), Vector3.new(x, y, z), NAVY, Enum.Material.Metal)
		-- gold top plate, floating the regulation 0.06 above the platform top
		P(m, "ParkourTrim", Vector3.new(6.9, 0.12, 6.9), Vector3.new(x, y + 0.47, z), GOLD, Enum.Material.Metal)
	end
	P(m, "PeakPlatform", Vector3.new(12, 0.9, 12), Vector3.new(150, 20.8, 30), GOLD, Enum.Material.Metal) -- top y 21.25
	-- Treasure chest on the peak
	P(m, "ChestBase", Vector3.new(4.4, 2.4, 3.2), Vector3.new(150, 22.45, 28.5), WOOD, Enum.Material.Wood)
	local lid = P(m, "ChestLid", Vector3.new(4.4, 1.1, 3.2), Vector3.new(150, 24.2, 28.5), WOOD_DARK, Enum.Material.Wood)
	lid:SetAttribute("ChestLid", true)
	P(m, "ChestLock", Vector3.new(1, 1.4, 0.4), Vector3.new(150, 23.5, 30.2), GOLD, Enum.Material.Metal)
	local chestPad = disc(m, "ChestPad", 6, 0.5, Vector3.new(150, 21.56, 34), GOLD, Enum.Material.Neon, 0.2)
	chestPad:SetAttribute("Chest", true)

	-- ===== Dock + lighthouse (west) =====
	-- NOTE: the sand ring (r 195) puts the real waterline near x -188 at z 40, so the
	-- pier runs further west than a first sketch suggested — a dock has to reach water.
	P(m, "DockDeck", Vector3.new(78, 0.6, 9), Vector3.new(-158, 0.6, 40), WOOD, Enum.Material.Wood) -- x -197..-119, top y 0.9
	for _, px in ipairs({-124, -143, -162, -181, -194}) do
		for _, pz in ipairs({36.5, 43.5}) do
			local post = pole(m, "DockPost", 0.8, 7, Vector3.new(px, -2.2, pz), WOOD_DARK, Enum.Material.Wood)
			post.Shape = Enum.PartType.Cylinder
		end
	end
	-- Two simple boats floating beside the pier (hull box + cabin + mast, navy/white/gold)
	for _, bt in ipairs({{-186, 57, 0}, {-200, 24, 12}}) do
		local bx, bz, tilt = bt[1], bt[2], bt[3]
		local boat = Instance.new("Model", m)
		boat.Name = "Boat"
		local hull = P(boat, "Hull", Vector3.new(13, 2.2, 4.6), Vector3.new(bx, -4.6, bz), NAVY, Enum.Material.Metal)
		hull.CFrame = CFrame.new(hull.Position) * CFrame.Angles(0, math.rad(tilt), 0)
		local trim = P(boat, "HullTrim", Vector3.new(13.4, 0.5, 5.0), Vector3.new(bx, -3.4, bz), GOLD, Enum.Material.Metal)
		trim.CFrame = CFrame.new(trim.Position) * CFrame.Angles(0, math.rad(tilt), 0)
		local cabin = P(boat, "Cabin", Vector3.new(4.5, 2.2, 3.4), Vector3.new(bx - 1, -2.2, bz), CREAM, Enum.Material.SmoothPlastic)
		cabin.CFrame = CFrame.new(cabin.Position) * CFrame.Angles(0, math.rad(tilt), 0)
		local mast = pole(boat, "Mast", 0.35, 7, Vector3.new(bx + 2.5, 0.5, bz), WOOD_DARK, Enum.Material.Wood)
		mast.Shape = Enum.PartType.Cylinder
	end
	-- Lighthouse at (-140, -30): white tower, navy stripes, gold lamp
	disc(m, "LighthouseBase", 16, 0.6, Vector3.new(-140, 0.3, -30), SLATE, Enum.Material.Concrete)
	local tower = pole(m, "LighthouseTower", 8, 24, Vector3.new(-140, 12.6, -30), CREAM, Enum.Material.SmoothPlastic)
	tower.Shape = Enum.PartType.Cylinder
	for _, sy in ipairs({8.5, 16.5}) do
		disc(m, "LighthouseStripe", 8.5, 2.5, Vector3.new(-140, sy, -30), NAVY, Enum.Material.SmoothPlastic)
	end
	disc(m, "LighthouseRim", 9, 0.7, Vector3.new(-140, 24.9, -30), GUNMETAL, Enum.Material.Metal)
	local lampGlass = pole(m, "LampGlass", 5.5, 2.6, Vector3.new(-140, 26.4, -30), CYAN, Enum.Material.Glass, 0.4)
	lampGlass.Shape = Enum.PartType.Cylinder
	lampGlass.CanCollide = false
	local lampBall = ball(m, "LighthouseLamp", Vector3.new(2.2, 2.2, 2.2), Vector3.new(-140, 26.4, -30), GOLD, Enum.Material.Neon)
	lampBall.CanCollide = false
	local lampLight = Instance.new("PointLight", lampBall)
	lampLight.Color = WARM
	lampLight.Brightness = 1.6
	lampLight.Range = 42
	disc(m, "LighthouseRoof", 7.5, 0.6, Vector3.new(-140, 28, -30), NAVY, Enum.Material.Metal)

	-- ===== Beach corner (south-east, on the sand ring) =====
	for _, ub in ipairs({{105, 132}, {120, 135}, {138, 118}}) do
		local ux, uz = ub[1], ub[2]
		local upole = pole(m, "UmbrellaPole", 0.35, 5.5, Vector3.new(ux, 0.85, uz), WOOD_DARK, Enum.Material.Wood)
		upole.Shape = Enum.PartType.Cylinder
		local hat = ball(m, "UmbrellaHat", Vector3.new(7.5, 2, 7.5), Vector3.new(ux, 3.9, uz), GOLD_SOFT, Enum.Material.SmoothPlastic)
		hat.CanCollide = false
	end
	for _, lg in ipairs({{112, 138}, {130, 124}}) do
		local lx, lz = lg[1], lg[2]
		P(m, "Lounger", Vector3.new(2.2, 0.4, 5), Vector3.new(lx, -1.55, lz), CREAM, Enum.Material.Wood)
		local back = P(m, "LoungerBack", Vector3.new(2.2, 0.35, 2.4), Vector3.new(lx, -0.95, lz - 3.2), CREAM, Enum.Material.Wood)
		back.CFrame = CFrame.new(back.Position) * CFrame.Angles(math.rad(-35), 0, 0)
	end

	-- ===== Nature: trees around the rim =====
	local treePos = {
		{-90, -70}, {-40, -110}, {30, -120}, {90, -95}, {140, -60}, {140, 80}, {-140, 85},
		{-100, 130}, {-45, 140}, {45, 140}, {55, 148}, {-155, -70}, {60, -140}, {-80, -130},
	}
	for _, tp in ipairs(treePos) do
		local x, z = tp[1], tp[2]
		local trunk = pole(m, "TreeTrunk", 1.7, 7, Vector3.new(x, 3.5, z), WOOD, Enum.Material.Wood)
		trunk.Shape = Enum.PartType.Cylinder
		ball(m, "Canopy", Vector3.new(7.5, 7.5, 7.5), Vector3.new(x, 9, z), LEAF, Enum.Material.Grass)
		ball(m, "Canopy", Vector3.new(5.5, 5.5, 5.5), Vector3.new(x + 1.5, 11.5, z), LEAF2, Enum.Material.Grass)
		ball(m, "Canopy", Vector3.new(4.5, 4.5, 4.5), Vector3.new(x - 2, 11, z + 1), LEAF, Enum.Material.Grass)
	end

	-- Flower beds at the plaza corners: bordered soil rectangles, 6 blooms each
	local bloomCols = {GOLD, CREAM, ROSE}
	for _, fb in ipairs({{-24, 58}, {24, 58}, {-24, 106}, {24, 106}}) do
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

	-- Clouds: 5 soft clusters, high up, never colliding
	for i = 1, 5 do
		local cx = -150 + i * 55
		local cz = -110 + (i % 3) * 60
		local cy = 56 + (i % 4) * 5
		for j = 0, 2 do
			local c = ball(m, "Cloud", Vector3.new(10 - j * 2.2, 6 - j, 10 - j * 2.2), Vector3.new(cx + j * 6.5 - 6.5, cy + (j % 2) * 1.2, cz), CREAM, Enum.Material.SmoothPlastic, 0.25)
			c.CanCollide = false
		end
	end

	-- Two distant silhouette islets — just shapes on the horizon
	for _, isl in ipairs({{420, -160}, {-380, 190}}) do
		local ix, iz = isl[1], isl[2]
		local rockBall = ball(m, "IsletRock", Vector3.new(36, 13, 36), Vector3.new(ix, -5, iz), GUNMETAL, Enum.Material.Rock)
		rockBall.CanCollide = false
		local isletSand = disc(m, "IsletSand", 30, 2, Vector3.new(ix, -1.6, iz), SAND, Enum.Material.Sand)
		isletSand.CanCollide = false
	end

	-- ===== Collectible stars (WorldSystem spins + collects them) =====
	-- All three parts of a star are centred on the core, so the model can pivot around it.
	local starPos = {
		{0, 3.2, 62}, {10, 3.2, 82}, {-60, 3.2, 82}, {60, 3.2, 82}, {120, 3.2, 128},
		{-192, 3.2, 40}, {-140, 10, -36.5}, {130, 3.2, 10}, {112, 3.2, 48}, {133, 13.4, 30},
		{150, 23.5, 22}, {-70, 3.2, 30}, {70, 3.2, 30}, {-110, 4, -60}, {95, 4, -80},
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

	m.PrimaryPart = ocean
	print("[World] Hero Bay built: statue plaza, training grounds, pier + lighthouse, beach, " .. #starPos .. " stars.")
	return world
end

return WorldBuilder
