-- WorldBuilder (ModuleScript): ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY V5: a hero arena ringed by terrain cliff walls.
--
-- V5 changes, on the owner's orders after the V4 review:
--   - The part-built city towers are GONE. The perimeter is now a
--     ring of TERRAIN CLIFFS (chunky dirt/rock segments with grass
--     caps, stepped heights) built from FillBlocks, with a gated
--     gap in the south cliff. The V4 silhouette skyline row stays
--     behind the cliffs as a distant backdrop.
--   - STRIPPED DOWN to what the owner actually asked for. Deleted:
--     every lamp post and part light, benches, flower beds, hedges,
--     ground trees, braziers. What remains: terrain, cliffs, plaza
--     + arena + fountain, paths, and the four marked house plots.
-- Carried over from V3/V4:
--   - The block statue is GONE (a real hero statue needs a real 3D
--     mesh, not blocks). The arena centre is the tiered fountain
--     monument on its own.
--   - Terrain island is three flat blocks (water / sand rim /
--     grass top), grass decoration off. NO terrain balls, ever.
--   - FOUR superhero house plots are marked out: Plot1 (the live
--     tycoon, north) plus HERO 2 (east), HERO 3 (west), HERO 4
--     (south): slab, lawn, gold frame, corner pillars with glowing
--     orbs, name sign. Houses come later.
--   - Paths are first-class: a pathBetween() helper draws bordered,
--     seamed promenades between any two points, plaza to every plot.
--   - A battle ARENA wraps the fountain: a raised fight platform
--     with ring markings, a low arc wall with four entry gaps
--     facing the paths, and entry steps.
--   - CUT entirely: parkour/obby, collectible stars, lighthouse,
--     pier, boats, beach clutter, clouds, the HERO BAY name board.
--
-- WorldSystem no longer runs any gameplay systems: it only sets
-- the golden-hour lighting. Nothing in this world carries gameplay
-- attributes.
--
-- Palette (one colour story with the tycoon building): navy /
-- gunmetal / gold / gold-soft / cyan / cream / slate / deep greens /
-- sand / water / wood / warm lamp light. Real materials;
-- SmoothPlastic only for neon.
-- Flicker rule: every overlay / trim sits at least 0.06 above its
-- surface.
--
-- Replace logic: if Workspace.World is already BayVersion 5, return
-- it untouched. Any older world is destroyed (and our terrain
-- cleared) and V5 is built fresh.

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
local WOOD = Color3.fromRGB(120, 82, 48)
local WOOD_DARK = Color3.fromRGB(74, 54, 36)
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

-- Promenade path between any two points: dark concrete centre strip, two
-- gold-soft border strips floated above it, darker cross seams every ~14
-- studs. Borders and seams are placed in the segment's local frame, so
-- diagonals come out exactly parallel to the centre strip.
local function pathBetween(parent, ax, az, bx, bz, width)
	local dx, dz = bx - ax, bz - az
	local len = math.sqrt(dx * dx + dz * dz)
	local yaw = -math.atan2(dz, dx)
	local cf = CFrame.new(Vector3.new((ax + bx) / 2, 0, (az + bz) / 2)) * CFrame.Angles(0, yaw, 0)

	local centre = P(parent, "Path", Vector3.new(len, 0.36, width), cf.Position, PATH_COL, Enum.Material.Concrete)
	centre.CFrame = cf
	for _, s in ipairs({-1, 1}) do
		local border = P(parent, "PathBorder", Vector3.new(len, 0.12, 0.8), cf.Position, GOLD_SOFT, Enum.Material.Metal)
		border.CFrame = cf * CFrame.new(0, 0.34, s * (width / 2 - 0.4))
	end
	for off = -len / 2 + 7, len / 2 - 3.5, 14 do
		local seam = P(parent, "PathSeam", Vector3.new(0.6, 0.12, width - 1.7), cf.Position, NAVY, Enum.Material.Concrete)
		seam.CFrame = cf * CFrame.new(off, 0.31, 0)
	end
end

-- Marking for one future superhero house plot: lawn, foundation slab,
-- gold frame, four corner pillars with glowing orbs, and a name sign.
-- Same 122x92 footprint as Plot1 so all four houses match.
local function heroPlot(parent, cx, cz, label)
	P(parent, "PlotLawn", Vector3.new(134, 0.24, 104), Vector3.new(cx, 0, cz), LEAF, Enum.Material.Grass)
	P(parent, "FoundationSlab", Vector3.new(122, 2, 92), Vector3.new(cx, 0, cz), GUNMETAL, Enum.Material.Metal)
	-- gold frame on the lawn, ringing the slab
	P(parent, "TrimN", Vector3.new(124.4, 0.24, 1.2), Vector3.new(cx, 0.36, cz - 46.6), GOLD, Enum.Material.Metal)
	P(parent, "TrimS", Vector3.new(124.4, 0.24, 1.2), Vector3.new(cx, 0.36, cz + 46.6), GOLD, Enum.Material.Metal)
	P(parent, "TrimW", Vector3.new(1.2, 0.24, 94.4), Vector3.new(cx - 61.6, 0.36, cz), GOLD, Enum.Material.Metal)
	P(parent, "TrimE", Vector3.new(1.2, 0.24, 94.4), Vector3.new(cx + 61.6, 0.36, cz), GOLD, Enum.Material.Metal)
	-- corner pillars with glowing orbs
	for _, px in ipairs({-56, 56}) do
		for _, pz in ipairs({-41, 41}) do
			pole(parent, "CornerPillar", 1.6, 7, Vector3.new(cx + px, 4.5, cz + pz), GUNMETAL, Enum.Material.Metal)
			local orb = ball(parent, "PillarOrb", Vector3.new(1.8, 1.8, 1.8), Vector3.new(cx + px, 8.9, cz + pz), GOLD, Enum.Material.Neon)
			orb.CanCollide = false
		end
	end
	-- name sign on the south edge, facing the approaching player
	sign(parent, "PlotSign", Vector3.new(16, 2.6, 0.4), Vector3.new(cx, 3.4, cz + 53.5), label, GOLD)
	P(parent, "SignPost", Vector3.new(0.5, 3.4, 0.5), Vector3.new(cx - 6.5, 1.7, cz + 53.5), GUNMETAL, Enum.Material.Metal)
	P(parent, "SignPost", Vector3.new(0.5, 3.4, 0.5), Vector3.new(cx + 6.5, 1.7, cz + 53.5), GUNMETAL, Enum.Material.Metal)
end

function WorldBuilder.build()
	local Workspace = game:GetService("Workspace")

	-- ===== Replace logic =====
	local existing = Workspace:FindFirstChild("World")
	if existing then
		if existing:GetAttribute("BayVersion") == 5 then
			return existing
		end
		-- Older bay: only our generated content lives in this place,
		-- so wiping the folder + terrain and rebuilding fresh is safe.
		existing:Destroy()
		Workspace.Terrain:Clear()
	end

	-- ===== Terrain: three flat blocks ONLY (no balls — owner order) =====
	local terrain = Workspace.Terrain
	-- Smooth ground: the 3D grass-blade decoration reads as long spikes.
	pcall(function()
		terrain.Decoration = false
	end)
	terrain:FillBlock(CFrame.new(60, -9, -10), Vector3.new(1300, 10, 1300), Enum.Material.Water) -- top y -4
	terrain:FillBlock(CFrame.new(0, -4.5, -10), Vector3.new(680, 5, 680), Enum.Material.Sand) -- top y -2
	terrain:FillBlock(CFrame.new(0, -5, -10), Vector3.new(648, 10, 648), Enum.Material.Grass) -- top y 0

	local world = Instance.new("Folder", Workspace)
	world.Name = "World"
	world:SetAttribute("BayVersion", 5)
	local m = Instance.new("Model", world)
	m.Name = "HeroBay"

	-- ===== Plot1 marking (the live tycoon builds its own base on top) =====
	disc(m, "PlotLawn", 155, 0.24, Vector3.new(0, 0, -20), LEAF, Enum.Material.Grass) -- top y 0.12
	P(m, "TrimNorth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.24, -66), GOLD, Enum.Material.Metal)
	P(m, "TrimSouth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.24, 26), GOLD, Enum.Material.Metal)
	P(m, "TrimWest", Vector3.new(1.2, 0.24, 90.8), Vector3.new(-61, 0.24, -20), GOLD, Enum.Material.Metal)
	P(m, "TrimEast", Vector3.new(1.2, 0.24, 90.8), Vector3.new(61, 0.24, -20), GOLD, Enum.Material.Metal)

	-- ===== CLIFF RING: terrain cliffs are the wall =====
	-- Chunky stepped cliffs built from Terrain FillBlocks on the old
	-- wall lines (centres on x = +-318 and z = 308 / -328, island
	-- centre (0,-10)), depth 26, so the inner face lands ~305 from
	-- the centre lines and the plots, paths and plaza stay clear.
	-- Each 40-stud segment is three stacked blocks: a dirt (Ground)
	-- body, a Rock band, and a Grass cap. Heights step
	-- deterministically between 24 and 38 (formula, never random),
	-- so every server builds the identical bay. The south cliff
	-- leaves a gated gap at x = 0. Behind the cliffs, the V4
	-- silhouette skyline row stays on as a distant backdrop.
	math.randomseed(7) -- silhouette windows only
	local CITY_DARK = Color3.fromRGB(20, 24, 36)

	local function cliffSegment(cx, cz, alongZ, h)
		local function layer(cy, sy, mat)
			if alongZ then
				terrain:FillBlock(CFrame.new(cx, cy, cz), Vector3.new(26, sy, 42), mat)
			else
				terrain:FillBlock(CFrame.new(cx, cy, cz), Vector3.new(42, sy, 26), mat)
			end
		end
		layer((h - 7) / 2, h - 3, Enum.Material.Ground) -- y -2 .. h-5
		layer(h - 3.5, 3, Enum.Material.Rock) -- y h-5 .. h-2
		layer(h - 1, 2, Enum.Material.Grass) -- y h-2 .. h
	end

	-- sideIndex: 0 north, 1 south, 2 east, 3 west. Segments run
	-- corner to corner and overlap at the corners; terrain rewrites
	-- the same voxels, so the overlaps are harmless.
	local function cliffSide(sideIndex, fixed, alongZ)
		for seg = 0, 15 do
			local h = 24 + ((seg * 7 + sideIndex * 13) % 5) * 3.5
			if alongZ then
				cliffSegment(fixed, -310 + seg * 40, true, h)
			else
				local cx = -300 + seg * 40
				-- South gate: skip the two segments centred at
				-- x = -20 and +20, leaving an 80-wide gap at x = 0.
				if not (sideIndex == 1 and math.abs(cx) < 30) then
					cliffSegment(cx, fixed, false, h)
				end
			end
		end
	end
	cliffSide(0, -328, false) -- north
	cliffSide(1, 308, false) -- south (gate gap at x = 0)
	cliffSide(2, 318, true) -- east
	cliffSide(3, -318, true) -- west

	-- South gate dressing: navy pillars with gold caps flank the
	-- gap, gold-trimmed beam across the top. Purely visual — the
	-- gate is the world exit.
	for _, gx in ipairs({-42, 42}) do
		P(m, "GatePillar", Vector3.new(4, 16, 4), Vector3.new(gx, 8, 308), NAVY, Enum.Material.Metal)
		P(m, "GatePillarCap", Vector3.new(4.6, 1, 4.6), Vector3.new(gx, 16.5, 308), GOLD, Enum.Material.Metal)
	end
	P(m, "GateBeam", Vector3.new(88, 2.5, 4), Vector3.new(0, 17, 308), NAVY, Enum.Material.Metal)
	P(m, "GateBeamTrim", Vector3.new(88, 0.7, 4.5), Vector3.new(0, 18.6, 308), GOLD, Enum.Material.Metal)

	-- Second skyline row: taller, darker silhouettes behind the
	-- cliffs, bases sunk to y -6 so they root into the sand/water
	-- edge instead of floating. A matching gap stays behind the gate.
	local function silhouette(cx, cz, fx, fz)
		local w = math.random(30, 42)
		local d = math.random(24, 30)
		local h = math.random(60, 90)
		local size = (fx == 0) and Vector3.new(w, h + 6, d) or Vector3.new(d, h + 6, w)
		P(m, "SkylineTower", size, Vector3.new(cx, (h + 6) / 2 - 6, cz), CITY_DARK, Enum.Material.Concrete)
		for _ = 1, 4 do
			local off = (math.random() - 0.5) * (w - 10)
			local wy = 12 + math.random() * (h - 24)
			local px = cx + fx * (d / 2 + 0.08) + (-fz) * off
			local pz = cz + fz * (d / 2 + 0.08) + fx * off
			local wsize = (fx == 0) and Vector3.new(1.8, 2.4, 0.15) or Vector3.new(0.15, 2.4, 1.8)
			local win = P(m, "SkylineWindow", wsize, Vector3.new(px, wy, pz), (math.random() < 0.7) and WARM or CYAN, Enum.Material.Neon)
			win.CanCollide = false
		end
	end
	for _, sx in ipairs({-290, -200, -110, -20, 70, 160, 250}) do
		silhouette(sx, -358, 0, 1)
		if sx ~= -20 then
			silhouette(sx, 338, 0, -1)
		end
	end
	for _, sz in ipairs({-300, -210, -120, -30, 60, 150, 240}) do
		silhouette(-348, sz, 1, 0)
		silhouette(348, sz, -1, 0)
	end

	-- ===== PLAZA (centre (0, 95)) =====
	local plazaOuter = disc(m, "Plaza", 100, 0.6, Vector3.new(0, 0, 95), SLATE, Enum.Material.Concrete) -- top y 0.3
	disc(m, "PlazaInner", 76, 0.46, Vector3.new(0, 0.15, 95), PATH_COL, Enum.Material.Concrete) -- top y 0.38
	-- Ring path around the plaza centre + its gold edge line
	disc(m, "PlazaRing", 84, 0.36, Vector3.new(0, 0.26, 95), PATH_COL, Enum.Material.Concrete) -- top y 0.44
	disc(m, "PlazaRingTrim", 86.5, 0.12, Vector3.new(0, 0.35, 95), GOLD, Enum.Material.Metal) -- top y 0.41
	-- ===== BATTLE ARENA — a fight ring wrapping the fountain =====
	-- Raised gunmetal platform (top y 0.9). Inside r 34 it swallows the
	-- lower plaza discs; the fountain group rides FOUNTAIN_LIFT
	-- (see below) so the pedestal stands on the platform, not the plaza.
	disc(m, "ArenaPlatform", 68, 1.2, Vector3.new(0, 0.3, 95), GUNMETAL, Enum.Material.Metal) -- top y 0.9
	-- Gold medallion ring ON the platform, ringing the pedestal
	for i = 0, 17 do
		local a = math.rad(i * 20)
		local px = math.cos(a) * 30
		local pz = 95 + math.sin(a) * 30
		local trim = P(m, "MedallionTrim", Vector3.new(2.6, 0.18, 0.95), Vector3.new(px, 0.97, pz), GOLD, Enum.Material.Metal)
		trim.CFrame = CFrame.new(trim.Position) * CFrame.Angles(0, -a, 0)
	end
	-- Arena floor markings: gold + cyan dashed rings, diagonal ticks
	for i = 0, 15 do
		local a = math.rad(i * 22.5)
		local gr = P(m, "ArenaGoldRing", Vector3.new(2.6, 0.13, 0.9), Vector3.new(math.cos(a) * 24, 0.965, 95 + math.sin(a) * 24), GOLD, Enum.Material.Metal)
		gr.CFrame = CFrame.new(gr.Position) * CFrame.Angles(0, -a, 0)
		local cr = P(m, "ArenaCyanRing", Vector3.new(2.6, 0.1, 0.7), Vector3.new(math.cos(a) * 29, 0.95, 95 + math.sin(a) * 29), CYAN, Enum.Material.Neon)
		cr.CFrame = CFrame.new(cr.Position) * CFrame.Angles(0, -a, 0)
	end
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local line = P(m, "ArenaLine", Vector3.new(3.6, 0.1, 0.5), Vector3.new(math.cos(a) * 31.8, 0.95, 95 + math.sin(a) * 31.8), GOLD, Enum.Material.Metal)
		line.CFrame = CFrame.new(line.Position) * CFrame.Angles(0, -a, 0)
	end

	local spawn = Instance.new("SpawnLocation", m)
	spawn.Name = "WorldSpawn"
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.Position = Vector3.new(0, 0.6, 140)
	spawn.Color = CYAN
	spawn.Material = Enum.Material.Neon
	spawn.Transparency = 0.35
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0

	-- ===== Fountain pedestal: the arena's centre monument =====
	-- The block statue that stood on this pedestal is removed on the
	-- owner's order: a real hero statue needs a real 3D mesh, not
	-- blocks. The tiered fountain stays as the centrepiece.
	-- The fountain rides FOUNTAIN_LIFT above its old plaza heights:
	-- the arena platform top (0.9) sits 0.46 above the plaza ring top
	-- (0.44), and the pedestal stands on the platform.
	local FOUNTAIN_LIFT = 0.46
	-- Three marble tiers; a glass water ring sits on tier 1 around tier 2.
	disc(m, "FountainTier1", 30, 1.2, Vector3.new(0, 1.04 + FOUNTAIN_LIFT, 95), CREAM, Enum.Material.Marble) -- top y 2.10
	local water = disc(m, "FountainWater", 26, 0.2, Vector3.new(0, 1.64 + FOUNTAIN_LIFT, 95), CYAN, Enum.Material.Glass, 0.45) -- top y 2.20
	water.CanCollide = false
	disc(m, "FountainTier2", 22, 1.2, Vector3.new(0, 2.24 + FOUNTAIN_LIFT, 95), CREAM, Enum.Material.Marble) -- top y 3.30
	disc(m, "FountainTier3", 15, 1.4, Vector3.new(0, 3.54 + FOUNTAIN_LIFT, 95), CREAM, Enum.Material.Marble) -- top y 4.70
	-- ===== Arena ring wall and entry steps =====
	-- The wall rings the platform at r 35.5, standing on the plaza ring
	-- (top 0.44). Four entry gaps face the four path targets; their
	-- centre angles are computed from the targets themselves, so the
	-- gaps always line up with the paths.
	local gapTargets = {{0, 30}, {0, 190}, {195, -20}, {-195, -20}} -- Plot1, HERO 4, HERO 2, HERO 3
	local gapAngles = {}
	for _, t in ipairs(gapTargets) do
		table.insert(gapAngles, math.atan2(t[2] - 95, t[1]))
	end
	local function angDiff(a, b)
		local d = (a - b) % (math.pi * 2)
		if d > math.pi then d = d - math.pi * 2 end
		if d < -math.pi then d = d + math.pi * 2 end
		return d
	end
	local gapHalf = math.atan(7 / 35.5) -- ~14-stud opening at the wall
	for step = 0, 89 do
		local a = math.rad(step * 4)
		local inGap = false
		for _, g in ipairs(gapAngles) do
			if math.abs(angDiff(a, g)) < gapHalf then
				inGap = true
				break
			end
		end
		if not inGap then
			local wx = math.cos(a) * 35.5
			local wz = 95 + math.sin(a) * 35.5
			local yaw = math.pi / 2 - a -- box length runs along the tangent
			local seg = P(m, "ArenaWall", Vector3.new(6, 2.6, 0.8), Vector3.new(wx, 1.74, wz), NAVY, Enum.Material.Metal)
			seg.CFrame = CFrame.new(seg.Position) * CFrame.Angles(0, yaw, 0)
			local trim = P(m, "ArenaWallTrim", Vector3.new(6, 0.3, 0.95), Vector3.new(wx, 3.19, wz), GOLD, Enum.Material.Metal)
			trim.CFrame = CFrame.new(trim.Position) * CFrame.Angles(0, yaw, 0)
		end
	end
	-- Two shallow steps in each gap: plaza ring (0.44) up to the
	-- platform top (0.9), passing through the wall opening.
	for _, g in ipairs(gapAngles) do
		local dx, dz = math.cos(g), math.sin(g)
		local yaw = math.pi / 2 - g
		local s2 = P(m, "ArenaStep", Vector3.new(10, 0.46, 2.2), Vector3.new(dx * 35, 0.67, 95 + dz * 35), SLATE, Enum.Material.Concrete)
		s2.CFrame = CFrame.new(s2.Position) * CFrame.Angles(0, yaw, 0)
		local s1 = P(m, "ArenaStep", Vector3.new(10, 0.21, 2.2), Vector3.new(dx * 37.2, 0.545, 95 + dz * 37.2), SLATE, Enum.Material.Concrete)
		s1.CFrame = CFrame.new(s1.Position) * CFrame.Angles(0, yaw, 0)
	end
	-- ===== PATHS — plaza to every house plot =====
	pathBetween(m, 0, 95, 0, 30, 14) -- plaza -> Plot1 (north)
	pathBetween(m, 0, 95, 195, -20, 10) -- plaza -> HERO 2 (east, diagonal)
	pathBetween(m, 0, 95, -195, -20, 10) -- plaza -> HERO 3 (west, diagonal)
	pathBetween(m, 0, 95, 0, 190, 10) -- plaza -> HERO 4 (south)

	-- ===== The other three superhero house plots =====
	heroPlot(m, 195, -20, "HERO 2")
	heroPlot(m, -195, -20, "HERO 3")
	heroPlot(m, 0, 205, "HERO 4")

	m.PrimaryPart = plazaOuter
	print("[World] Hero Bay V5 built: terrain cliff walls, fountain battle arena, 4 house plots, skyline backdrop.")
	return world
end

return WorldBuilder
