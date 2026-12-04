-- WorldBuilder (ModuleScript) — ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY V3: a walled hero arena at stadium scale.
--
-- V3 is a full redesign on the owner's orders after the V2 review:
--   · NO terrain balls — the V2 FillBall domes read as giant ugly blobs.
--     Terrain is three flat blocks (water / sand rim / grass top) and the
--     grass decoration is switched off so the ground reads smooth.
--   · BIG perimeter walls, TSB-style but bigger: navy arena walls with a
--     gold cap, a cyan light strip, battlements, corner towers, and a
--     gated opening in the south wall. Inside is ~640x640 of arena floor.
--   · The landmark is a REAL statue this time: a cream-marble hero figure
--     (stone reads as monument; coloured boxes read as toy) with gold
--     accents, standing on a tiered fountain pedestal in the plaza.
--   · FOUR superhero house plots are marked out: Plot1 (the live tycoon,
--     north) plus HERO 2 (east), HERO 3 (west), HERO 4 (south) — slab,
--     lawn, gold frame, corner pillars, name sign. Houses come later.
--   · Paths are first-class: a pathBetween() helper draws bordered,
--     seamed promenades between any two points, plaza to every plot.
--   · A battle ARENA wraps the statue: a raised fight platform with
--     ring markings, a low arc wall with four entry gaps facing the
--     paths, braziers, and spectator benches — the statue on its
--     fountain is the arena's centre monument.
--   · CUT entirely: parkour/obby, collectible stars, lighthouse, pier,
--     boats, beach clutter, clouds, the HERO BAY name board.
--
-- WorldSystem no longer runs any gameplay systems — it only sets the
-- golden-hour lighting. Nothing in this world carries gameplay attributes.
--
-- Palette (one colour story with the tycoon building): navy / gunmetal /
-- gold / gold-soft / cyan / cream / slate / deep greens / sand / water /
-- wood / warm lamp light. Real materials; SmoothPlastic only for neon.
-- Flicker rule: every overlay / trim sits at least 0.06 above its surface.
--
-- Replace logic: if Workspace.World is already BayVersion 3, return it
-- untouched. Any older world is destroyed (and our terrain cleared) and
-- V3 is built fresh.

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

local function wedge(parent, name, size, pos, color, mat)
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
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

-- One lamp post standing on ground of height groundY: gunmetal pole,
-- warm glowing bulb, real light.
local function lamp(parent, x, z, groundY)
	groundY = groundY or 0
	pole(parent, "LampPost", 0.7, 5.5, Vector3.new(x, groundY + 2.5, z), GUNMETAL, Enum.Material.Metal)
	local bulb = ball(parent, "LampBulb", Vector3.new(1.4, 1.4, 1.4), Vector3.new(x, groundY + 5.6, z), GOLD_SOFT, Enum.Material.Neon)
	bulb.CanCollide = false
	local light = Instance.new("PointLight", bulb)
	light.Color = WARM
	light.Brightness = 1
	light.Range = 18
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

-- One tree: wood trunk, three canopy balls in rotating greens, size-varied.
local function tree(parent, x, z, s, greens)
	local g = greens or {LEAF, LEAF2, LEAF_DARK}
	pole(parent, "TreeTrunk", 1.7, 7 * s, Vector3.new(x, 3.5 * s, z), WOOD, Enum.Material.Wood)
	ball(parent, "Canopy", Vector3.new(7.5 * s, 7.5 * s, 7.5 * s), Vector3.new(x, 9 * s, z), g[1], Enum.Material.Grass)
	ball(parent, "Canopy", Vector3.new(5.5 * s, 5.5 * s, 5.5 * s), Vector3.new(x + 1.5 * s, 11.5 * s, z), g[2], Enum.Material.Grass)
	ball(parent, "Canopy", Vector3.new(4.5 * s, 4.5 * s, 4.5 * s), Vector3.new(x - 2 * s, 11 * s, z + 1 * s), g[3], Enum.Material.Grass)
end

-- A bench on ground of height groundY (V2 pattern: 3 slats, 2 legs).
local function bench(parent, x, z, groundY)
	for s = -1, 1 do
		P(parent, "BenchSlat", Vector3.new(4.4, 0.22, 0.7), Vector3.new(x, groundY + 1.05, z + s * 0.78), WOOD, Enum.Material.Wood)
	end
	P(parent, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(x - 1.8, groundY + 0.5, z), GUNMETAL, Enum.Material.Metal)
	P(parent, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(x + 1.8, groundY + 0.5, z), GUNMETAL, Enum.Material.Metal)
end

-- A bench built in a Model at the origin (same slats/legs as bench()),
-- then swung to (x, z) at ground height groundY, facing the plaza centre.
local function spectatorBench(parent, x, z, groundY)
	local bm = Instance.new("Model", parent)
	bm.Name = "SpectatorBench"
	for s = -1, 1 do
		P(bm, "BenchSlat", Vector3.new(4.4, 0.22, 0.7), Vector3.new(0, 1.05, s * 0.78), WOOD, Enum.Material.Wood)
	end
	P(bm, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(-1.8, 0.5, 0), GUNMETAL, Enum.Material.Metal)
	P(bm, "BenchLeg", Vector3.new(0.3, 1.0, 1.9), Vector3.new(1.8, 0.5, 0), GUNMETAL, Enum.Material.Metal)
	local yaw = math.atan2(-x, 95 - z)
	-- PivotTo(T * currentPivot) applies exactly the rigid transform T to
	-- every part, wherever the model's own pivot happens to sit.
	bm:PivotTo(CFrame.new(x, groundY, z) * CFrame.Angles(0, yaw, 0) * bm:GetPivot())
end

-- A flower bed on ground of height groundY: bordered soil, 6 blooms.
local function flowerBed(parent, x, z, groundY)
	local bloomCols = {GOLD, CREAM, GOLD_SOFT}
	P(parent, "BedSoil", Vector3.new(7, 0.5, 4), Vector3.new(x, groundY + 0.28, z), WOOD_DARK, Enum.Material.SmoothPlastic)
	P(parent, "BedEdge", Vector3.new(7.6, 0.7, 0.4), Vector3.new(x, groundY + 0.35, z - 2.0), WOOD, Enum.Material.Wood)
	P(parent, "BedEdge", Vector3.new(7.6, 0.7, 0.4), Vector3.new(x, groundY + 0.35, z + 2.0), WOOD, Enum.Material.Wood)
	P(parent, "BedEdge", Vector3.new(0.4, 0.7, 3.6), Vector3.new(x - 3.6, groundY + 0.35, z), WOOD, Enum.Material.Wood)
	P(parent, "BedEdge", Vector3.new(0.4, 0.7, 3.6), Vector3.new(x + 3.6, groundY + 0.35, z), WOOD, Enum.Material.Wood)
	for i = 0, 5 do
		local bx = x - 2.2 + (i % 3) * 2.2
		local bz = z - 0.9 + math.floor(i / 3) * 1.8
		local bloom = ball(parent, "Bloom", Vector3.new(0.85, 0.85, 0.85), Vector3.new(bx, groundY + 0.95, bz), bloomCols[(i % 3) + 1], Enum.Material.Neon)
		bloom.CanCollide = false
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

-- ===== THE STATUE — cream marble hero on the fountain pedestal =====
-- All stone, gold accents only. Built in relative heights above baseY
-- (the pedestal top) so the pose arithmetic stays readable. Faces +Z.
local function statue(parent, cx, cz, baseY)
	local s = Instance.new("Model", parent)
	s.Name = "HeroStatue"
	local M = Enum.Material.Marble
	local function at(name, size, rx, ry, rz)
		return P(s, name, size, Vector3.new(cx + rx, baseY + ry, cz + rz), CREAM, M)
	end

	-- Legs: boots, wedge shins sweeping down to the foot, thigh boxes.
	at("BootL", Vector3.new(1.3, 1.0, 2.4), -0.85, 0.5, 0.15)
	at("BootR", Vector3.new(1.3, 1.0, 2.4), 0.85, 0.5, 0.15)
	local shinL = wedge(s, "ShinL", Vector3.new(1.4, 2.6, 2.2), Vector3.new(cx - 0.85, baseY + 2.3, cz + 0.25), CREAM, M)
	local shinR = wedge(s, "ShinR", Vector3.new(1.4, 2.6, 2.2), Vector3.new(cx + 0.85, baseY + 2.3, cz + 0.25), CREAM, M)
	at("ThighL", Vector3.new(1.6, 2.8, 2.0), -0.85, 4.6, 0)
	at("ThighR", Vector3.new(1.6, 2.8, 2.0), 0.85, 4.6, 0)
	-- Hips + gold belt
	at("Hips", Vector3.new(3.6, 1.7, 2.1), 0, 6.6, 0)
	P(s, "Belt", Vector3.new(3.8, 0.65, 2.3), Vector3.new(cx, baseY + 7.6, cz), GOLD, Enum.Material.Metal)
	-- Torso, chest plate, gold emblem medallion
	at("Torso", Vector3.new(4.4, 5.2, 2.3), 0, 10.4, 0)
	at("ChestPlate", Vector3.new(3.5, 3.3, 0.35), 0, 11.1, 1.42)
	local emblem = ball(s, "Emblem", Vector3.new(1.9, 1.9, 0.55), Vector3.new(cx, baseY + 11.3, cz + 1.62), GOLD, Enum.Material.Neon)
	emblem.CanCollide = false
	-- Shoulder pads
	ball(s, "ShoulderL", Vector3.new(3.1, 2.1, 3.1), Vector3.new(cx - 2.75, baseY + 12.6, cz), CREAM, M)
	ball(s, "ShoulderR", Vector3.new(3.1, 2.1, 3.1), Vector3.new(cx + 2.75, baseY + 12.6, cz), CREAM, M)
	-- Left arm resting down
	local armL = at("ArmUpperL", Vector3.new(1.25, 3.6, 1.25), -3.15, 11.3, 0)
	armL.CFrame = CFrame.new(armL.Position) * CFrame.Angles(0, 0, math.rad(7))
	local foreL = at("ArmForeL", Vector3.new(1.15, 3.3, 1.15), -3.6, 8.2, 0.15)
	foreL.CFrame = CFrame.new(foreL.Position) * CFrame.Angles(0, 0, math.rad(-5))
	ball(s, "FistL", Vector3.new(1.35, 1.35, 1.35), Vector3.new(cx - 3.75, baseY + 6.3, cz + 0.15), CREAM, M)
	-- Right arm raised, holding the gold energy orb
	local armR = at("ArmUpperR", Vector3.new(1.25, 3.8, 1.25), 4.16, 13.87, 0)
	armR.CFrame = CFrame.new(armR.Position) * CFrame.Angles(0, 0, math.rad(-48))
	local foreR = at("ArmForeR", Vector3.new(1.15, 3.5, 1.15), 5.93, 16.85, 0)
	foreR.CFrame = CFrame.new(foreR.Position) * CFrame.Angles(0, 0, math.rad(-12))
	ball(s, "FistR", Vector3.new(1.35, 1.35, 1.35), Vector3.new(cx + 6.3, baseY + 18.56, cz), CREAM, M)
	local orb = ball(s, "EnergyOrb", Vector3.new(2.1, 2.1, 2.1), Vector3.new(cx + 6.3, baseY + 20.1, cz), GOLD, Enum.Material.Neon)
	orb.CanCollide = false
	local orbLight = Instance.new("PointLight", orb)
	orbLight.Color = GOLD
	orbLight.Brightness = 1.4
	orbLight.Range = 20
	-- Neck, head, gold laurel band (8 tiny boxes in a ring on the head)
	at("Neck", Vector3.new(1.3, 0.9, 1.3), 0, 13.4, 0)
	ball(s, "Head", Vector3.new(2.2, 2.2, 2.2), Vector3.new(cx, baseY + 14.6, cz), CREAM, M)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		local band = P(s, "Laurel", Vector3.new(0.55, 0.3, 0.3), Vector3.new(cx + math.cos(a) * 1.0, baseY + 15.35, cz + math.sin(a) * 1.0), GOLD, Enum.Material.Metal)
		band.CFrame = CFrame.new(band.Position) * CFrame.Angles(0, -a, 0)
	end
	-- Cape: three marble wedges fanning down the back — stone drapery.
	local capeC = wedge(s, "CapeCentre", Vector3.new(3.8, 9.5, 1.1), Vector3.new(cx, baseY + 8.3, cz - 1.85), CREAM, M)
	capeC.CFrame = CFrame.new(capeC.Position) * CFrame.Angles(math.rad(10), 0, 0)
	local capeL = wedge(s, "CapeL", Vector3.new(2.3, 8.5, 1.0), Vector3.new(cx - 2.3, baseY + 8.0, cz - 1.8), CREAM, M)
	capeL.CFrame = CFrame.new(capeL.Position) * CFrame.Angles(math.rad(12), 0, math.rad(12))
	local capeR = wedge(s, "CapeR", Vector3.new(2.3, 8.5, 1.0), Vector3.new(cx + 2.3, baseY + 8.0, cz - 1.8), CREAM, M)
	capeR.CFrame = CFrame.new(capeR.Position) * CFrame.Angles(math.rad(12), 0, math.rad(-12))
	return s
end

function WorldBuilder.build()
	local Workspace = game:GetService("Workspace")

	-- ===== Replace logic =====
	local existing = Workspace:FindFirstChild("World")
	if existing then
		if existing:GetAttribute("BayVersion") == 3 then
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
	world:SetAttribute("BayVersion", 3)
	local m = Instance.new("Model", world)
	m.Name = "HeroBay"

	-- ===== Plot1 marking (the live tycoon builds its own base on top) =====
	disc(m, "PlotLawn", 155, 0.24, Vector3.new(0, 0, -20), LEAF, Enum.Material.Grass) -- top y 0.12
	P(m, "TrimNorth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.24, -66), GOLD, Enum.Material.Metal)
	P(m, "TrimSouth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.24, 26), GOLD, Enum.Material.Metal)
	P(m, "TrimWest", Vector3.new(1.2, 0.24, 90.8), Vector3.new(-61, 0.24, -20), GOLD, Enum.Material.Metal)
	P(m, "TrimEast", Vector3.new(1.2, 0.24, 90.8), Vector3.new(61, 0.24, -20), GOLD, Enum.Material.Metal)

	-- ===== ARENA WALLS — big TSB-style perimeter at +-318 =====
	-- Island centre is (0,-10), so the south wall sits at z 308, north at -328.
	local WALL_TOP = 26
	-- Main boxes (south wall is split for the gate)
	P(m, "WallNorth", Vector3.new(640, WALL_TOP, 5), Vector3.new(0, 13, -328), NAVY, Enum.Material.Metal)
	P(m, "WallEast", Vector3.new(5, WALL_TOP, 640), Vector3.new(318, 13, -10), NAVY, Enum.Material.Metal)
	P(m, "WallWest", Vector3.new(5, WALL_TOP, 640), Vector3.new(-318, 13, -10), NAVY, Enum.Material.Metal)
	P(m, "WallSouthL", Vector3.new(305, WALL_TOP, 5), Vector3.new(-167.5, 13, 308), NAVY, Enum.Material.Metal)
	P(m, "WallSouthR", Vector3.new(305, WALL_TOP, 5), Vector3.new(167.5, 13, 308), NAVY, Enum.Material.Metal)
	-- South gate: gold lintel across the 30-wide opening + gold edge pillars
	P(m, "GateLintel", Vector3.new(36, 6, 5), Vector3.new(0, 23, 308), GOLD, Enum.Material.Metal)
	P(m, "GatePillar", Vector3.new(1.6, 20, 6.5), Vector3.new(-15.8, 10, 308), GOLD, Enum.Material.Metal)
	P(m, "GatePillar", Vector3.new(1.6, 20, 6.5), Vector3.new(15.8, 10, 308), GOLD, Enum.Material.Metal)
	-- Gold cap trim along the top of every wall
	P(m, "WallTrimN", Vector3.new(640, 1.2, 6.5), Vector3.new(0, 26.6, -328), GOLD, Enum.Material.Metal)
	P(m, "WallTrimE", Vector3.new(6.5, 1.2, 640), Vector3.new(318, 26.6, -10), GOLD, Enum.Material.Metal)
	P(m, "WallTrimW", Vector3.new(6.5, 1.2, 640), Vector3.new(-318, 26.6, -10), GOLD, Enum.Material.Metal)
	P(m, "WallTrimSL", Vector3.new(305, 1.2, 6.5), Vector3.new(-167.5, 26.6, 308), GOLD, Enum.Material.Metal)
	P(m, "WallTrimSR", Vector3.new(305, 1.2, 6.5), Vector3.new(167.5, 26.6, 308), GOLD, Enum.Material.Metal)
	P(m, "WallTrimGate", Vector3.new(36, 1.2, 6.5), Vector3.new(0, 26.6, 308), GOLD, Enum.Material.Metal)
	-- Cyan light strip on the INNER face at height 19
	P(m, "WallStripN", Vector3.new(640, 0.5, 0.3), Vector3.new(0, 19, -325.35), CYAN, Enum.Material.Neon)
	P(m, "WallStripE", Vector3.new(0.3, 0.5, 640), Vector3.new(315.35, 19, -10), CYAN, Enum.Material.Neon)
	P(m, "WallStripW", Vector3.new(0.3, 0.5, 640), Vector3.new(-315.35, 19, -10), CYAN, Enum.Material.Neon)
	P(m, "WallStripSL", Vector3.new(305, 0.5, 0.3), Vector3.new(-167.5, 19, 305.35), CYAN, Enum.Material.Neon)
	P(m, "WallStripSR", Vector3.new(305, 0.5, 0.3), Vector3.new(167.5, 19, 305.35), CYAN, Enum.Material.Neon)
	-- Battlements on top of the gold cap, every 16 studs (kept clear of corners)
	for t = -296, 296, 16 do
		P(m, "Battlement", Vector3.new(4, 3, 4.6), Vector3.new(t, 28.7, -328), NAVY, Enum.Material.Metal)
		P(m, "Battlement", Vector3.new(4, 3, 4.6), Vector3.new(t, 28.7, 308), NAVY, Enum.Material.Metal)
		P(m, "Battlement", Vector3.new(4.6, 3, 4), Vector3.new(318, 28.7, -10 + t), NAVY, Enum.Material.Metal)
		P(m, "Battlement", Vector3.new(4.6, 3, 4), Vector3.new(-318, 28.7, -10 + t), NAVY, Enum.Material.Metal)
	end
	-- Corner towers: gunmetal drum, gold cap, cyan lamp on top
	for _, c in ipairs({{318, 308}, {318, -328}, {-318, 308}, {-318, -328}}) do
		local tx, tz = c[1], c[2]
		pole(m, "CornerTower", 16, 38, Vector3.new(tx, 19, tz), GUNMETAL, Enum.Material.Metal)
		pole(m, "TowerCap", 18, 2.5, Vector3.new(tx, 39.25, tz), GOLD, Enum.Material.Metal)
		local lampBall = ball(m, "TowerLamp", Vector3.new(2.4, 2.4, 2.4), Vector3.new(tx, 41.6, tz), CYAN, Enum.Material.Neon)
		lampBall.CanCollide = false
		local tl = Instance.new("PointLight", lampBall)
		tl.Color = CYAN
		tl.Brightness = 1.2
		tl.Range = 30
	end

	-- ===== PLAZA (centre (0, 95)) =====
	local plazaOuter = disc(m, "Plaza", 100, 0.6, Vector3.new(0, 0, 95), SLATE, Enum.Material.Concrete) -- top y 0.3
	disc(m, "PlazaInner", 76, 0.46, Vector3.new(0, 0.15, 95), PATH_COL, Enum.Material.Concrete) -- top y 0.38
	-- Ring path around the plaza centre + its gold edge line
	disc(m, "PlazaRing", 84, 0.36, Vector3.new(0, 0.26, 95), PATH_COL, Enum.Material.Concrete) -- top y 0.44
	disc(m, "PlazaRingTrim", 86.5, 0.12, Vector3.new(0, 0.35, 95), GOLD, Enum.Material.Metal) -- top y 0.41
	-- ===== BATTLE ARENA — a fight ring wrapping the statue =====
	-- Raised gunmetal platform (top y 0.9). Inside r 34 it swallows the
	-- lower plaza discs; the fountain + statue group rides STATUE_LIFT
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

	-- ===== Fountain pedestal + THE STATUE =====
	-- The whole group rides STATUE_LIFT above its old plaza heights:
	-- the arena platform top (0.9) sits 0.46 above the plaza ring top
	-- (0.44), and the pedestal stands on the platform.
	local STATUE_LIFT = 0.46
	-- Three marble tiers; a glass water ring sits on tier 1 around tier 2.
	disc(m, "FountainTier1", 30, 1.2, Vector3.new(0, 1.04 + STATUE_LIFT, 95), CREAM, Enum.Material.Marble) -- top y 2.10
	local water = disc(m, "FountainWater", 26, 0.2, Vector3.new(0, 1.64 + STATUE_LIFT, 95), CYAN, Enum.Material.Glass, 0.45) -- top y 2.20
	water.CanCollide = false
	disc(m, "FountainTier2", 22, 1.2, Vector3.new(0, 2.24 + STATUE_LIFT, 95), CREAM, Enum.Material.Marble) -- top y 3.30
	disc(m, "FountainTier3", 15, 1.4, Vector3.new(0, 3.54 + STATUE_LIFT, 95), CREAM, Enum.Material.Marble) -- top y 4.70
	-- Four gold lamp balls on marble posts around the pool rim
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local lx = math.cos(a) * 17.5
		local lz = 95 + math.sin(a) * 17.5
		pole(m, "PoolPost", 0.5, 1.6, Vector3.new(lx, 1.24 + STATUE_LIFT, lz), CREAM, Enum.Material.Marble)
		local pb = ball(m, "PoolLamp", Vector3.new(1.3, 1.3, 1.3), Vector3.new(lx, 2.59 + STATUE_LIFT, lz), GOLD_SOFT, Enum.Material.Neon)
		pb.CanCollide = false
		local pl = Instance.new("PointLight", pb)
		pl.Color = WARM
		pl.Brightness = 0.9
		pl.Range = 14
	end
	statue(m, 0, 95, 4.24 + STATUE_LIFT)

	-- Plaza dressing: lamp ring, benches, flower beds
	for i = 0, 7 do
		local a = math.rad(22.5 + i * 45)
		lamp(m, math.cos(a) * 44, 95 + math.sin(a) * 44, 0.3)
	end
	-- (These four stand at r ~31 from the centre — inside the arena
	-- platform — so they sit on the platform top, 0.9, not the plaza.)
	for _, bp in ipairs({{-18, 70}, {18, 70}, {-18, 120}, {18, 120}}) do
		bench(m, bp[1], bp[2], 0.9)
	end
	for _, fb in ipairs({{-26, 62}, {26, 62}, {-26, 128}, {26, 128}}) do
		flowerBed(m, fb[1], fb[2], 0.3)
	end

	-- ===== Arena ring wall, entry steps, braziers, spectator benches =====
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
	-- Braziers just outside the wall, on the diagonals between the gaps
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local bx = math.cos(a) * 40
		local bz = 95 + math.sin(a) * 40
		pole(m, "BrazierPole", 0.8, 3.4, Vector3.new(bx, 0.44 + 1.7, bz), GUNMETAL, Enum.Material.Metal)
		ball(m, "BrazierBowl", Vector3.new(2.6, 1.3, 2.6), Vector3.new(bx, 0.44 + 3.75, bz), GOLD, Enum.Material.Metal)
		local flame = ball(m, "BrazierFlame", Vector3.new(1.5, 1.5, 1.5), Vector3.new(bx, 0.44 + 4.45, bz), GOLD, Enum.Material.Neon)
		flame.CanCollide = false
		local fl = Instance.new("PointLight", flame)
		fl.Color = Color3.fromRGB(255, 180, 90)
		fl.Brightness = 1.2
		fl.Range = 16
	end
	-- Spectator benches in an arc outside the wall, south half, facing
	-- the arena. At r 46 they stand on the plaza outer disc (top 0.3).
	for _, deg in ipairs({28, 56, 78, 102, 124, 152}) do
		local a = math.rad(deg)
		spectatorBench(m, math.cos(a) * 46, 95 + math.sin(a) * 46, 0.3)
	end

	-- ===== PATHS — plaza to every house plot =====
	pathBetween(m, 0, 95, 0, 30, 14) -- plaza -> Plot1 (north)
	pathBetween(m, 0, 95, 195, -20, 10) -- plaza -> HERO 2 (east, diagonal)
	pathBetween(m, 0, 95, -195, -20, 10) -- plaza -> HERO 3 (west, diagonal)
	pathBetween(m, 0, 95, 0, 190, 10) -- plaza -> HERO 4 (south)

	-- Hedges flanking the main north path
	for _, hx in ipairs({-8.6, 8.6}) do
		for _, hz in ipairs({33, 42}) do
			P(m, "Hedge", Vector3.new(1.2, 0.9, 7), Vector3.new(hx, 0.55, hz), LEAF_DARK, Enum.Material.Grass)
		end
	end
	-- Path-side lamps: main path pair, HERO 4 path pair, one per diagonal
	lamp(m, -9.5, 58, 0)
	lamp(m, 9.5, 58, 0)
	lamp(m, -9, 168, 0)
	lamp(m, 9, 168, 0)
	lamp(m, 102, 44, 0)
	lamp(m, -102, 44, 0)

	-- ===== The other three superhero house plots =====
	heroPlot(m, 195, -20, "HERO 2")
	heroPlot(m, -195, -20, "HERO 3")
	heroPlot(m, 0, 205, "HERO 4")

	-- ===== Trees — along the walls and between the plots =====
	local treeSpots = {
		{-115, 70}, {115, 70}, {90, 130}, {-90, 130}, {150, 120}, {-150, 120},
		{60, -120}, {-60, -120}, {140, -140}, {-140, -140}, {230, 90}, {-230, 90},
		{230, -130}, {-230, -130}, {110, 230}, {-110, 230}, {0, -180}, {90, -190},
	}
	local greenSets = {
		{LEAF, LEAF2, LEAF_DARK}, {LEAF2, LEAF_DARK, LEAF}, {LEAF_DARK, LEAF, LEAF2},
	}
	for i, tp in ipairs(treeSpots) do
		local s = 0.85 + (i % 3) * 0.15
		tree(m, tp[1], tp[2], s, greenSets[(i % 3) + 1])
	end

	m.PrimaryPart = plazaOuter
	print("[World] Hero Bay V3 built: walled hero arena, battle arena around the statue, 4 house plots.")
	return world
end

return WorldBuilder
