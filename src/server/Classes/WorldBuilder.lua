-- WorldBuilder (ModuleScript): ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY V7: closed cliff walls, bigger bay.
--
-- V7 changes, on the owner's orders after the V6 playtest (the
-- cliffs read pale grey-tan, not his reference's rich dirt brown,
-- and the ground looked like dark blue-grey mud):
--   - WALL COLOURS go rich warm dirt: body (148,94,55), darker band
--     (112,76,48), lighter warm cap (172,122,74) — all Rock.
--   - GROUND IS PARTS NOW: the sand + dirt terrain layers are gone
--     (terrain material colours can't be controlled). A 9x9 grid of
--     102-stud dirt tiles — Sand material tinted warm dirt brown,
--     with a deterministic per-tile shade variation — covers the
--     bay. Only the water stays terrain. WorldSystem brightens the
--     scene to match (bright afternoon, thinner atmosphere) so the
--     colours read true instead of washed blue.
-- V6 changes, on the owner's orders after the V5 playtest (his
-- screenshots showed the OLD baked world still in his place — the
-- version-gated replace never cleared it):
--   - NUCLEAR CLEAN, ALWAYS: build() clears ALL terrain and
--     destroys any existing World folder before building, whatever
--     version it claims to be. Only a folder already stamped
--     BayVersion 6 is left untouched. Terrain decoration (the long
--     spiky grass blades) is forced off as the first statement.
--   - CLIFFS ARE PARTS NOW: smooth terrain rounded the V5 cliffs
--     into wavy mounds; the owner's reference shows crisp blocky
--     cubes. Each side is a run of stacked segment boxes (dirt
--     body / rock band / lighter dirt cap — NO green on the walls
--     at all), stepped 100-132 tall, depth 36, on centre lines
--     +-400 — a FULLY CLOSED ring: no gate, no gap. The cliffs
--     tower over everything inside ("more than 100, very tall").
--   - BIGGER BAY, DIRT GROUND: the island grows with the ring
--     and the top layer is DIRT, not grass. (V7: the ground is a
--     grid of dirt tile parts over terrain water — see above.)
--     Grass survives only as the four plot lawns — the minimal
--     grass the owner wants. The plots spread out for more free
--     space — HERO 2 (260,-30), HERO 3 (-260,-30), HERO 4 (0,275).
--     Plot1 is untouched.
--   - BUILDINGS GONE: the silhouette skyline row is deleted.
--     Nothing stands outside the cliffs but water.
--   - PATHS THAT READ: promenades widened to 14 and surfaced in
--     slate Cobblestone; the plaza ring path matches.
--   - CLEAN PAVED CENTRE: a 220x220 stone-block apron (seamed
--     warm-grey slab + gold-soft frame) paves the ground around
--     the plaza/arena — dirt only outside it, and the promenades
--     start at the apron edge.
-- Carried over from V5:
--   - STRIPPED SCOPE: no lamps, benches, trees, flower beds,
--     hedges or braziers anywhere. No PointLights. The arena
--     centre is the tiered fountain (the block statue stays gone —
--     a real hero statue needs a real 3D mesh, not blocks).
--   - FOUR superhero house plots are marked out: Plot1 (the live
--     tycoon, north) plus HERO 2 / 3 / 4: slab, lawn, gold frame,
--     corner pillars with glowing orbs, name sign.
--   - A battle ARENA wraps the fountain: raised fight platform,
--     ring markings, low arc wall with four entry gaps facing the
--     paths, entry steps.
--   - CUT entirely: parkour/obby, collectible stars, lighthouse,
--     pier, boats, beach clutter, clouds, the HERO BAY name board.
--
-- WorldSystem no longer runs any gameplay systems: it only sets
-- the lighting (bright afternoon as of V7). Nothing in this world
-- carries gameplay attributes.
--
-- Palette (one colour story with the tycoon building): navy /
-- gunmetal / gold / gold-soft / cyan / cream / slate / deep greens /
-- sand / water / wood / dirt brown. Real materials;
-- SmoothPlastic only for neon.
-- Flicker rule: every overlay / trim sits at least 0.06 above its
-- surface.
--
-- Replace logic: a World folder already stamped BayVersion 7 is
-- returned untouched. Anything else: terrain is cleared and the
-- folder destroyed, then V7 is built fresh.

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
local DIRT = Color3.fromRGB(148, 94, 55) -- V7: rich warm dirt (V6 read pale grey-tan)
local ROCK_BAND = Color3.fromRGB(112, 76, 48) -- V7: darker warm band
local DIRT_LIGHT = Color3.fromRGB(172, 122, 74) -- V7: lighter warm dirt cap
local DIRT_GROUND = Color3.fromRGB(136, 90, 56) -- V7: ground tile base (packed dirt)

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

-- Promenade path between any two points: slate cobblestone centre
-- strip, two gold-soft border strips floated above it, darker cross
-- seams every ~14 studs. Borders and seams are placed in the
-- segment's local frame, so diagonals come out exactly parallel to
-- the centre strip.
local function pathBetween(parent, ax, az, bx, bz, width)
	local dx, dz = bx - ax, bz - az
	local len = math.sqrt(dx * dx + dz * dz)
	local yaw = -math.atan2(dz, dx)
	local cf = CFrame.new(Vector3.new((ax + bx) / 2, 0, (az + bz) / 2)) * CFrame.Angles(0, yaw, 0)

	local centre = P(parent, "Path", Vector3.new(len, 0.36, width), cf.Position, SLATE, Enum.Material.Cobblestone)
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
	-- The long spiky grass-blade decoration must never appear:
	-- forced off before anything else happens.
	pcall(function()
		game:GetService("Workspace").Terrain.Decoration = false
	end)
	local Workspace = game:GetService("Workspace")

	-- ===== Replace logic: NUCLEAR CLEAN, ALWAYS =====
	-- The owner's place still held a baked legacy world (lamps, wavy
	-- terrain rim, long grass) because the old version gate let it
	-- survive. So: unless the existing folder is already V7, wipe
	-- ALL terrain and destroy the folder — whatever version it
	-- claims to be — then build fresh.
	local existing = Workspace:FindFirstChild("World")
	if existing and existing:GetAttribute("BayVersion") == 7 then
		return existing
	end
	Workspace.Terrain:Clear()
	if existing then
		existing:Destroy()
	end

	-- ===== Terrain: WATER ONLY (V7) =====
	-- Terrain material colours can't be controlled, and the old
	-- sand/dirt terrain layers read pale and blue-washed — so the
	-- ground itself is parts now (dirt tiles, below). Terrain keeps
	-- only the sea: one flat water block (no balls — owner order).
	-- Terrain:Clear() above still runs first, for the water and
	-- any legacy terrain.
	local terrain = Workspace.Terrain
	terrain:FillBlock(CFrame.new(0, -9, -10), Vector3.new(880, 10, 880), Enum.Material.Water) -- top y -4

	local world = Instance.new("Folder", Workspace)
	world.Name = "World"
	world:SetAttribute("BayVersion", 7)
	local m = Instance.new("Model", world)
	m.Name = "HeroBay"

	-- ===== GROUND: dirt tile parts (V7) =====
	-- A 9x9 grid of 102-stud tiles (918 across, centred (0,-10)) so
	-- the dirt runs under and past the cliff ring (outer face at
	-- 418) with no water-level gap showing at the cliff base; the
	-- tiles hidden inside the cliffs are wasted but invisible, and
	-- the seal is guaranteed. Sand material tinted warm dirt brown
	-- reads grainy like packed dirt (parts have no Ground
	-- material). The per-tile shade variation is a fixed formula,
	-- so every server builds the identical bay. Tile tops sit
	-- exactly at y 0 — the height every plaza, path and plot
	-- measurement was already computed against.
	for tz = 0, 8 do
		for tx = 0, 8 do
			local shade = ((tx * 3 + tz * 5) % 3 - 1) * 6
			local tileCol = Color3.fromRGB(136 + shade, 90 + shade, 56 + shade)
			P(m, "GroundTile", Vector3.new(102, 0.6, 102), Vector3.new(-408 + tx * 102, -0.3, -418 + tz * 102), tileCol, Enum.Material.Sand)
		end
	end

	-- ===== Plot1 marking (the live tycoon builds its own base on top) =====
	disc(m, "PlotLawn", 155, 0.24, Vector3.new(0, 0, -20), LEAF, Enum.Material.Grass) -- top y 0.12
	P(m, "TrimNorth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.24, -66), GOLD, Enum.Material.Metal)
	P(m, "TrimSouth", Vector3.new(123.2, 0.24, 1.2), Vector3.new(0, 0.24, 26), GOLD, Enum.Material.Metal)
	P(m, "TrimWest", Vector3.new(1.2, 0.24, 90.8), Vector3.new(-61, 0.24, -20), GOLD, Enum.Material.Metal)
	P(m, "TrimEast", Vector3.new(1.2, 0.24, 90.8), Vector3.new(61, 0.24, -20), GOLD, Enum.Material.Metal)

	-- ===== CLIFF RING: crisp part cliffs are the wall =====
	-- Smooth terrain rounded the V5 cliffs into wavy mounds, so the
	-- ring is parts now: each side is a run of 40-stud segments, and
	-- each segment is three stacked boxes — a rich warm-dirt Rock
	-- body, a darker warm Rock band, and a lighter warm-dirt cap
	-- (V7 colours, matched to the owner's dirt-cliff reference). NO green
	-- on the walls at all. Depth 36 on centre lines x = +-400 and
	-- z = 390 / -410 around island centre (0,-10), so the inner
	-- face lands at 382 and every plot, path and the plaza stay
	-- clear. Heights step deterministically between 100 and 132
	-- (formula, never random), so every server builds the identical
	-- bay — and the cliffs tower over everything inside, as ordered.
	-- Segments overlap their neighbours by 2 studs and the layers
	-- overlap by 1, so no two faces ever sit exactly coplanar.
	-- FULLY CLOSED ring: no gate, no gap, nothing outside but water.
	local function cliffSegment(cx, cz, alongZ, h)
		local function layer(cy, sy, color)
			if alongZ then
				P(m, "Cliff", Vector3.new(36, sy, 42), Vector3.new(cx, cy, cz), color, Enum.Material.Rock)
			else
				P(m, "Cliff", Vector3.new(42, sy, 36), Vector3.new(cx, cy, cz), color, Enum.Material.Rock)
			end
		end
		layer((h - 11) / 2, h - 7, DIRT) -- dirt body: y -2 .. h-9
		layer(h - 6.5, 7, ROCK_BAND) -- rock band: y h-10 .. h-3
		layer(h - 2, 4, DIRT_LIGHT) -- dirt cap: y h-4 .. h
	end

	-- sideIndex: 0 north, 1 south, 2 east, 3 west. Every side runs
	-- the full 800 studs; corners overlap volumetrically (the four
	-- corner height pairs all differ, so no cap faces coincide).
	local function cliffSide(sideIndex, fixed, alongZ)
		for seg = 0, 19 do
			local h = 100 + ((seg * 7 + sideIndex * 13) % 5) * 8
			if alongZ then
				cliffSegment(fixed, -390 + seg * 40, true, h)
			else
				cliffSegment(-380 + seg * 40, fixed, false, h)
			end
		end
	end
	cliffSide(0, -410, false) -- north
	cliffSide(1, 390, false) -- south
	cliffSide(2, 400, true) -- east
	cliffSide(3, -400, true) -- west

	-- ===== PLAZA (centre (0, 95)) =====
	local plazaOuter = disc(m, "Plaza", 100, 0.6, Vector3.new(0, 0, 95), SLATE, Enum.Material.Concrete) -- top y 0.3
	disc(m, "PlazaInner", 76, 0.46, Vector3.new(0, 0.15, 95), PATH_COL, Enum.Material.Concrete) -- top y 0.38
	-- Ring path around the plaza centre + its gold edge line
	disc(m, "PlazaRing", 84, 0.36, Vector3.new(0, 0.26, 95), SLATE, Enum.Material.Cobblestone) -- top y 0.44
	disc(m, "PlazaRingTrim", 86.5, 0.12, Vector3.new(0, 0.35, 95), GOLD, Enum.Material.Metal) -- top y 0.41

	-- ===== CENTRE APRON: clean paved blocks around the plaza =====
	-- A 220x220 stone-paved square centred on the plaza (0,95): the
	-- neat, clean centre for fights, like TSB. One big warm-grey
	-- Concrete slab (top y 0.28 — a small step DOWN from the plaza
	-- disc's 0.3 edge), a grid of darker seam strips every 20 studs
	-- (tops 0.31) so it reads as large stone blocks, and a gold-soft
	-- frame around the edge. Dirt begins only outside the apron.
	-- Seam strips split around the plaza disc (r 50, top 0.3) so
	-- nothing ever pokes through it.
	P(m, "CentreApron", Vector3.new(220, 0.56, 220), Vector3.new(0, 0, 95), Color3.fromRGB(168, 164, 156), Enum.Material.Concrete) -- top y 0.28
	local SEAM_COL = Color3.fromRGB(120, 116, 110)
	local function seamRun(horizontal, off)
		local function strip(c, len)
			if horizontal then
				P(m, "ApronSeam", Vector3.new(len, 0.06, 0.8), Vector3.new(c, 0.28, 95 + off), SEAM_COL, Enum.Material.Concrete)
			else
				P(m, "ApronSeam", Vector3.new(0.8, 0.06, len), Vector3.new(off, 0.28, 95 + c), SEAM_COL, Enum.Material.Concrete)
			end
		end
		if math.abs(off) < 51 then
			local hc = math.sqrt(51 * 51 - off * off)
			local len = 110 - hc
			strip(-(hc + len / 2), len)
			strip(hc + len / 2, len)
		else
			strip(0, 220)
		end
	end
	for off = -100, 100, 20 do
		seamRun(true, off)
		seamRun(false, off)
	end
	-- gold-soft frame around the apron edge (E/W sides fit between
	-- the N/S sides so the corner tops never coincide)
	P(m, "ApronFrame", Vector3.new(220, 0.12, 1.2), Vector3.new(0, 0.34, 95 - 109.4), GOLD_SOFT, Enum.Material.Metal)
	P(m, "ApronFrame", Vector3.new(220, 0.12, 1.2), Vector3.new(0, 0.34, 95 + 109.4), GOLD_SOFT, Enum.Material.Metal)
	P(m, "ApronFrame", Vector3.new(1.2, 0.12, 217.6), Vector3.new(-109.4, 0.34, 95), GOLD_SOFT, Enum.Material.Metal)
	P(m, "ApronFrame", Vector3.new(1.2, 0.12, 217.6), Vector3.new(109.4, 0.34, 95), GOLD_SOFT, Enum.Material.Metal)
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
	local gapTargets = {{0, 30}, {0, 275}, {260, -30}, {-260, -30}} -- Plot1, HERO 4, HERO 2, HERO 3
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
	-- ===== PATHS — apron edge to the outer house plots =====
	-- Paths start at the apron boundary now (their gold borders and
	-- seams ride at 0.37-0.40, above the apron's 0.28, so running
	-- them under the apron would poke through). No Plot1 path: the
	-- apron runs straight into Plot1's lawn.
	pathBetween(m, 110, 42.1, 260, -30, 14) -- apron edge -> HERO 2 (east, diagonal)
	pathBetween(m, -110, 42.1, -260, -30, 14) -- apron edge -> HERO 3 (west, diagonal)
	pathBetween(m, 0, 205, 0, 275, 14) -- apron edge -> HERO 4 (south)

	-- ===== The other three superhero house plots =====
	heroPlot(m, 260, -30, "HERO 2")
	heroPlot(m, -260, -30, "HERO 3")
	heroPlot(m, 0, 275, "HERO 4")

	m.PrimaryPart = plazaOuter
	print("[World] Hero Bay V7 built: 100+ stud rich dirt cliff walls, clean paved centre, bigger dirt bay, fountain battle arena, 4 house plots.")
	return world
end

return WorldBuilder
