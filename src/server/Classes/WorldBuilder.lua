-- WorldBuilder (ModuleScript): ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY V8: true-centre layout, creative dirt cliffs.
--
-- V8 changes, on the owner's orders after the V7 bake (the fight
-- centre sat off-centre in the bay, the fountain monument was
-- unwanted, the dirt washed out pale pink, and the walls were
-- plain):
--   - TRUE CENTRE: the fight centre (apron, plaza, arena) moves to
--     C = (0,-10), the exact island centre, and the four plots sit
--     symmetric at the compass points, 230 from C: Plot1 N (0,-240),
--     HERO 2 E (230,-10), HERO 3 W (-230,-10), HERO 4 S (0,220).
--     Plot1's tycoon base moves with its marking (PlotBuilder
--     origin shift — see Main). Paths run apron-edge to plot-edge
--     on all four compass lines; spawn sits on the south path.
--   - CENTREPIECE REMOVED: the fountain pedestal, tiers and water
--     ring are deleted. The arena centre is open floor — only the
--     flat ring markings remain.
--   - WALLS GET CREATIVITY + DEEPER DIRT: body (152,96,52), band
--     (104,66,38), cap (178,128,78); two dark strata seams wrap
--     every segment at 1/3 and 2/3 height; segment lengths
--     alternate 36/44 for a width rhythm; grey boulders and dirt
--     ledges dress the inner face. Apron warms to (160,146,126).
--   - WorldSystem now forces the Atmosphere colour/decay too —
--     the place's saved pinkish atmosphere was the pink wash.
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
--     centre is OPEN (V8 removed the fountain; the block statue
--     stays gone — a real hero statue needs a real 3D mesh, not
--     blocks).
--   - FOUR superhero house plots are marked out: Plot1 (the live
--     tycoon, north) plus HERO 2 / 3 / 4: slab, lawn, gold frame,
--     corner pillars with glowing orbs, name sign.
--   - A battle ARENA at the centre: raised fight platform, ring
--     markings, low arc wall with four entry gaps facing the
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
-- Replace logic: a World folder already stamped BayVersion 8 is
-- returned untouched. Anything else: terrain is cleared and the
-- folder destroyed, then V8 is built fresh.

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
local DIRT = Color3.fromRGB(152, 96, 52) -- V8: deeper dirt body (V7 still washed out)
local ROCK_BAND = Color3.fromRGB(104, 66, 38) -- V8: deeper band
local DIRT_LIGHT = Color3.fromRGB(178, 128, 78) -- V8: warm dirt cap
local STRATA = Color3.fromRGB(92, 60, 34) -- V8: dark strata seams in the cliff faces
local BOULDER = Color3.fromRGB(108, 102, 96) -- V8: grey rock outcrops on the inner face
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

-- Marking for one superhero house plot: lawn, foundation slab,
-- gold frame, four corner pillars with glowing orbs, and a name sign.
-- ALL FOUR plots use this (V8) so every plot is dressed identically.
-- withSlab = false drops the marking slab: Plot1 passes false because
-- PlotBuilder's own FoundationSlab has the identical 122x92 footprint
-- and top height (y 1) and would coincide with the marking slab
-- exactly — PlotBuilder's slab serves as Plot1's slab instead.
local function heroPlot(parent, cx, cz, label, withSlab)
	P(parent, "PlotLawn", Vector3.new(134, 0.24, 104), Vector3.new(cx, 0, cz), LEAF, Enum.Material.Grass)
	if withSlab ~= false then
		P(parent, "FoundationSlab", Vector3.new(122, 2, 92), Vector3.new(cx, 0, cz), GUNMETAL, Enum.Material.Metal)
	end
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
	-- survive. So: unless the existing folder is already V8, wipe
	-- ALL terrain and destroy the folder — whatever version it
	-- claims to be — then build fresh.
	local existing = Workspace:FindFirstChild("World")
	if existing and existing:GetAttribute("BayVersion") == 8 then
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
	world:SetAttribute("BayVersion", 8)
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

	-- ===== Plot1 marking: REMOVED (V8) =====
	-- Plot1 used to get a special round lawn-disc marking here,
	-- which made it look different from the other three plots. All
	-- four plots now share the identical heroPlot marking — HERO 1
	-- is called with the other plots at the end of build().

	-- ===== CLIFF RING: crisp part cliffs are the wall =====
	-- Smooth terrain rounded the V5 cliffs into wavy mounds, so the
	-- ring is parts now: each side is a run of segments whose
	-- lengths ALTERNATE 36/44 (V8 width rhythm; pairs sum 80 and
	-- the walks close each side EXACTLY — see cliffSide). Each
	-- segment is
	-- three stacked boxes — a deep-dirt Rock body, a darker Rock
	-- band, and a warm-dirt cap (V8 colours) — plus two thin dark
	-- STRATA seams (V8) at 1/3 and 2/3 of its height, 0.2 proud of
	-- the face so they read as geological lines. NO green on the
	-- walls at all. Depth 36 on centre lines x = +-400 and
	-- z = 390 / -410 around island centre (0,-10), so the inner
	-- face lands at 382 and every plot, path and the plaza stay
	-- clear. Heights step deterministically between 100 and 132
	-- (formula, never random), so every server builds the identical
	-- bay — and the cliffs tower over everything inside, as ordered.
	-- ZERO OVERLAPS (owner's flicker order, V8): segments abut
	-- exactly end-to-end, layers abut exactly, corners abut — no
	-- coincident faces share an overlapping area anywhere in the
	-- ring, so nothing can z-fight.
	-- FULLY CLOSED ring: no gate, no gap, nothing outside but water.
	-- V8 dressing, inner face only: grey boulders embedded at
	-- segments 4 and 12 of each side (~3 studs proud, at 55% of the
	-- segment's height) and flat dirt ledges at segments 7 and 15
	-- (70% height).
	local function cliffSegment(cx, cz, alongZ, h, segLen, inwX, inwZ, segIdx)
		local function layer(cy, sy, depth, color)
			if alongZ then
				P(m, "Cliff", Vector3.new(depth, sy, segLen), Vector3.new(cx, cy, cz), color, Enum.Material.Rock)
			else
				P(m, "Cliff", Vector3.new(segLen, sy, depth), Vector3.new(cx, cy, cz), color, Enum.Material.Rock)
			end
		end
		-- ZERO-OVERLAP stack: every box is exactly segLen long
		-- (segments abut end-to-end) and the layers abut EXACTLY —
		-- body top == band bottom (h-9), band top == cap bottom
		-- (h-3). Strata are exactly segLen too; only their 0.2
		-- face protrusion offsets their planes, which cannot fight.
		layer((h - 11) / 2, h - 7, 36, DIRT) -- dirt body: y -2 .. h-9
		layer(h - 6, 6, 36, ROCK_BAND) -- rock band: y h-9 .. h-3
		layer(h - 1.5, 3, 36, DIRT_LIGHT) -- dirt cap: y h-3 .. h
		layer(h / 3, 1.2, 36.4, STRATA) -- strata seam at 1/3 height
		layer(2 * h / 3, 1.2, 36.4, STRATA) -- strata seam at 2/3 height
		if segIdx == 4 or segIdx == 12 then
			local bsize = alongZ and Vector3.new(6, 7, 10) or Vector3.new(10, 7, 6)
			local b = P(m, "CliffBoulder", bsize, Vector3.new(cx + inwX * 18, h * 0.55, cz + inwZ * 18), BOULDER, Enum.Material.Rock)
			b.Shape = Enum.PartType.Ball
		end
		if segIdx == 7 or segIdx == 15 then
			local lsize = alongZ and Vector3.new(5, 1.5, 14) or Vector3.new(14, 1.5, 5)
			P(m, "CliffLedge", lsize, Vector3.new(cx + inwX * 19.5, h * 0.7, cz + inwZ * 19.5), DIRT_LIGHT, Enum.Material.Rock)
		end
	end

	-- sideIndex: 0 north, 1 south, 2 east, 3 west. inwX/inwZ point
	-- from the wall toward the island centre (the inner face).
	-- ZERO-OVERLAP WALK: the N/S runs span the FULL outer width —
	-- 836 studs = ten 36/44 pairs + a closing 36 — and the E/W
	-- runs fit BETWEEN them: 764 studs (the 800 between N/S centre
	-- lines minus the 36 N/S depth) = nine pairs + a closing 44,
	-- starting on 44 so the alternation closes exactly. Corner
	-- faces therefore ABUT: an E/W run's end face meets the N/S
	-- run's inner face in one plane with no overlap, and the runs'
	-- outer faces tile the corner plane the same way.
	local function cliffSide(sideIndex, fixed, alongZ, inwX, inwZ, sideLen, startLen, startAt)
		local cursor = startAt
		local segLen = startLen
		local seg = 0
		while cursor < startAt + sideLen - 0.01 do
			local centre = cursor + segLen / 2
			local h = 100 + ((seg * 7 + sideIndex * 13) % 5) * 8
			if alongZ then
				cliffSegment(fixed, centre, true, h, segLen, inwX, inwZ, seg)
			else
				cliffSegment(centre, fixed, false, h, segLen, inwX, inwZ, seg)
			end
			cursor = cursor + segLen
			segLen = (segLen == 36) and 44 or 36
			seg = seg + 1
		end
	end
	cliffSide(0, -410, false, 0, 1, 836, 36, -418) -- north: full outer width
	cliffSide(1, 390, false, 0, -1, 836, 36, -418) -- south: full outer width
	cliffSide(2, 400, true, -1, 0, 764, 44, -392) -- east: fits between N/S runs
	cliffSide(3, -400, true, 1, 0, 764, 44, -392) -- west: fits between N/S runs

	-- ===== PLAZA at the island centre C = (0, -10) (V8) =====
	-- The fight centre sits at the TRUE centre of the bay now, with
	-- the four plots symmetric around it at the compass points. V8
	-- also scales the whole centre up: outer disc dia 204, inner
	-- dia 128, ring-path dia 148 — the 220-square apron frames them
	-- with an 8-stud stone margin.
	local CZ = -10
	local plazaOuter = disc(m, "Plaza", 204, 0.6, Vector3.new(0, 0, CZ), SLATE, Enum.Material.Concrete) -- top y 0.3
	disc(m, "PlazaInner", 128, 0.46, Vector3.new(0, 0.15, CZ), PATH_COL, Enum.Material.Concrete) -- top y 0.38
	-- Ring path around the plaza centre + its gold edge line
	disc(m, "PlazaRing", 148, 0.36, Vector3.new(0, 0.26, CZ), SLATE, Enum.Material.Cobblestone) -- top y 0.44
	disc(m, "PlazaRingTrim", 150.5, 0.12, Vector3.new(0, 0.35, CZ), GOLD, Enum.Material.Metal) -- top y 0.41

	-- ===== CENTRE APRON: clean paved blocks around the plaza =====
	-- A 220x220 stone-paved square centred on C: the neat, clean
	-- centre for fights, like TSB. One big warm-stone Concrete slab
	-- (top y 0.28 — a small step DOWN from the plaza disc's 0.3
	-- edge), a grid of darker seam strips every 20 studs (tops
	-- 0.31) so it reads as large stone blocks, and a gold-soft frame
	-- around the edge. Dirt begins only outside the apron. Seam
	-- strips split around the plaza discs (they now reach r 102 —
	-- split radius 103) so nothing ever pokes through them. (V8:
	-- slab warmed to (160,146,126) so the centre sits in the dirt
	-- palette.)
	P(m, "CentreApron", Vector3.new(220, 0.56, 220), Vector3.new(0, 0, CZ), Color3.fromRGB(160, 146, 126), Enum.Material.Concrete) -- top y 0.28
	local SEAM_COL = Color3.fromRGB(120, 116, 110)
	local function seamRun(horizontal, off)
		local function strip(c, len)
			if horizontal then
				P(m, "ApronSeam", Vector3.new(len, 0.06, 0.8), Vector3.new(c, 0.28, CZ + off), SEAM_COL, Enum.Material.Concrete)
			else
				P(m, "ApronSeam", Vector3.new(0.8, 0.06, len), Vector3.new(off, 0.28, CZ + c), SEAM_COL, Enum.Material.Concrete)
			end
		end
		if math.abs(off) < 103 then
			local hc = math.sqrt(103 * 103 - off * off)
			local len = 108.8 - hc -- ends ABUT the apron frame's inner face (108.8), never coplanar with its outer face
			strip(-(hc + len / 2), len)
			strip(hc + len / 2, len)
		else
			strip(0, 217.6)
		end
	end
	for off = -100, 100, 20 do
		seamRun(true, off)
		seamRun(false, off)
	end
	-- gold-soft frame around the apron edge (E/W sides fit between
	-- the N/S sides so the corner tops never coincide)
	P(m, "ApronFrame", Vector3.new(220, 0.12, 1.2), Vector3.new(0, 0.34, CZ - 109.4), GOLD_SOFT, Enum.Material.Metal)
	P(m, "ApronFrame", Vector3.new(220, 0.12, 1.2), Vector3.new(0, 0.34, CZ + 109.4), GOLD_SOFT, Enum.Material.Metal)
	P(m, "ApronFrame", Vector3.new(1.2, 0.12, 217.6), Vector3.new(-109.4, 0.34, CZ), GOLD_SOFT, Enum.Material.Metal)
	P(m, "ApronFrame", Vector3.new(1.2, 0.12, 217.6), Vector3.new(109.4, 0.34, CZ), GOLD_SOFT, Enum.Material.Metal)
	-- ===== BATTLE ARENA — the fight ring at the true centre =====
	-- Raised gunmetal platform, dia 112 (top y 0.9) — scaled up in
	-- V8. Inside r 56 it swallows the lower plaza discs. The centre
	-- is OPEN (V8 removed the fountain monument) — only the flat
	-- floor markings below mark the middle.
	disc(m, "ArenaPlatform", 112, 1.2, Vector3.new(0, 0.3, CZ), GUNMETAL, Enum.Material.Metal) -- top y 0.9
	-- Gold medallion ring ON the platform: the flat centre marking
	-- (the only centrepiece now — it is a marking, not a monument)
	for i = 0, 17 do
		local a = math.rad(i * 20)
		local px = math.cos(a) * 18
		local pz = CZ + math.sin(a) * 18
		local trim = P(m, "MedallionTrim", Vector3.new(2.6, 0.18, 0.95), Vector3.new(px, 0.97, pz), GOLD, Enum.Material.Metal)
		trim.CFrame = CFrame.new(trim.Position) * CFrame.Angles(0, -a, 0)
	end
	-- Arena floor markings: gold + cyan dashed rings, diagonal ticks
	for i = 0, 15 do
		local a = math.rad(i * 22.5)
		local gr = P(m, "ArenaGoldRing", Vector3.new(2.6, 0.13, 0.9), Vector3.new(math.cos(a) * 40, 0.965, CZ + math.sin(a) * 40), GOLD, Enum.Material.Metal)
		gr.CFrame = CFrame.new(gr.Position) * CFrame.Angles(0, -a, 0)
		local cr = P(m, "ArenaCyanRing", Vector3.new(2.6, 0.1, 0.7), Vector3.new(math.cos(a) * 49, 0.95, CZ + math.sin(a) * 49), CYAN, Enum.Material.Neon)
		cr.CFrame = CFrame.new(cr.Position) * CFrame.Angles(0, -a, 0)
	end
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local line = P(m, "ArenaLine", Vector3.new(3.6, 0.1, 0.5), Vector3.new(math.cos(a) * 52, 0.95, CZ + math.sin(a) * 52), GOLD, Enum.Material.Metal)
		line.CFrame = CFrame.new(line.Position) * CFrame.Angles(0, -a, 0)
	end

	local spawn = Instance.new("SpawnLocation", m)
	spawn.Name = "WorldSpawn"
	spawn.Size = Vector3.new(12, 1, 12) -- 12 wide so its side faces sit BETWEEN the path borders (at x +-6.2..7.0), never coplanar with them
	spawn.Position = Vector3.new(0, 0.6, 135) -- V8: just south of the apron, on the south path line
	spawn.Color = CYAN
	spawn.Material = Enum.Material.Neon
	spawn.Transparency = 0.35
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0

	-- ===== Arena centre: OPEN (V8) =====
	-- The fountain pedestal that stood here (tiers + glass water
	-- ring) is deleted on the owner's order — no monument at the
	-- centre. The fight floor is open; only the flat medallion and
	-- ring markings (above) mark the middle.
	-- ===== Arena ring wall and entry steps =====
	-- The wall rings the platform at r 58, standing on the plaza ring
	-- (top 0.44). Four 20-wide entry gaps face the four plots on the
	-- compass points; their centre angles are computed from the plot
	-- positions themselves, so the gaps always line up with the paths.
	local gapTargets = {{0, -240}, {230, -10}, {-230, -10}, {0, 220}} -- Plot1 N, HERO 2 E, HERO 3 W, HERO 4 S
	local gapAngles = {}
	for _, t in ipairs(gapTargets) do
		table.insert(gapAngles, math.atan2(t[2] - CZ, t[1]))
	end
	local function angDiff(a, b)
		local d = (a - b) % (math.pi * 2)
		if d > math.pi then d = d - math.pi * 2 end
		if d < -math.pi then d = d + math.pi * 2 end
		return d
	end
	local gapHalf = math.atan(10 / 58) -- ~20-stud opening at the wall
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
			local wx = math.cos(a) * 58
			local wz = CZ + math.sin(a) * 58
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
		local s2 = P(m, "ArenaStep", Vector3.new(14, 0.46, 2.2), Vector3.new(dx * 57.1, 0.67, CZ + dz * 57.1), SLATE, Enum.Material.Concrete) -- inner face abuts the platform edge (r 56) exactly — no coplanar sliver over the platform top
		s2.CFrame = CFrame.new(s2.Position) * CFrame.Angles(0, yaw, 0)
		local s1 = P(m, "ArenaStep", Vector3.new(14, 0.21, 2.2), Vector3.new(dx * 59.2, 0.545, CZ + dz * 59.2), SLATE, Enum.Material.Concrete)
		s1.CFrame = CFrame.new(s1.Position) * CFrame.Angles(0, yaw, 0)
	end
	-- ===== PATHS — apron edge to each plot's near edge (V8) =====
	-- Paths start at the apron boundary (their gold borders and
	-- seams ride at 0.37-0.40, above the apron's 0.28, so running
	-- them under the apron would poke through) and run on the four
	-- compass lines from C to each plot's foundation edge. The
	-- Plot1 path stops just short of the HERO 1 sign, which stands
	-- as a gateway across the path line at the plot's south edge.
	pathBetween(m, 0, -120, 0, -184, 14) -- apron north edge -> Plot1 (north)
	pathBetween(m, 110, -10, 169, -10, 14) -- apron east edge -> HERO 2 (east)
	pathBetween(m, -110, -10, -169, -10, 14) -- apron west edge -> HERO 3 (west)
	pathBetween(m, 0, 100, 0, 174, 14) -- apron south edge -> HERO 4 (south)

	-- ===== The four superhero house plots — IDENTICAL dress (V8) =====
	-- All four use heroPlot: same lawn, slab, trim, pillars, sign.
	-- Plot1 (HERO 1) drops the marking slab only: PlotBuilder's own
	-- FoundationSlab has the identical footprint and top height and
	-- would coincide with it exactly.
	heroPlot(m, 0, -240, "HERO 1", false)
	heroPlot(m, 230, -10, "HERO 2")
	heroPlot(m, -230, -10, "HERO 3")
	heroPlot(m, 0, 220, "HERO 4")

	m.PrimaryPart = plazaOuter
	print("[World] Hero Bay V8 built: true-centre arena (dia 112), 100+ stud creative dirt cliff walls, dirt bay, 4 identical compass plots.")
	return world
end

return WorldBuilder
