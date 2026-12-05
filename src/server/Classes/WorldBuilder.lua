-- WorldBuilder (ModuleScript): ServerScriptService > Classes > WorldBuilder
-- Builds HERO BAY V12: true-centre layout, creative dirt cliffs,
-- glass dome, invisible containment shell, grass ground, open
-- paved centre, plot signs facing the centre.
--
-- V12 changes (buildings phase):
--   - SIGN FIX: each plot's name sign now stands on the lawn
--     edge that FACES the map centre (0,-10) — the side its
--     path arrives from — rotated so the text reads correctly
--     for a player walking in. It used to sit on the geometric
--     south edge of every plot, which put it on the FAR side
--     for HERO 2 / 3 / 4. (The houses for plots 2-4 themselves
--     live in BuildingBuilder, wired up by Main.)
--
-- V11 changes, on the owner's orders after seeing V9/V10 from
-- above:
--   - PILLAR ORBS REMOVED: the glowing gold orbs on the plot
--     corner pillars are deleted — the pillars stand plain.
--   - ALL CENTRE CIRCLES REMOVED: the plaza disc stack (outer /
--     inner / ring-path discs + gold ring trim) and the arena
--     ring wall are deleted. The centre is now ONLY the square
--     paved apron — a flat, open fight square.
--   - GRASS ALL OVER THE MAP: the ground tiles turn grass green
--     (Grass material, flat colour — decoration stays OFF, so no
--     grass blades). The dirt cliffs stay dirt; only the ground
--     changes.
--
-- V10 changes (spawn bug fix — the owner pressed Play and spawned
-- ON TOP of the glass dome):
--   - The V9 dome was a SOLID collidable ball, and the spawn point
--     sits INSIDE that volume — Roblox depenetration ejected the
--     character to the nearest outside surface: the top of the
--     dome. The dome is now CanCollide FALSE — purely visual. Do
--     NOT "fix" it back: ANY collidable volume containing the
--     spawn point breaks spawning the same way.
--   - Real containment is now an invisible SHELL with no volume
--     anywhere near the ground or the spawn: a flat ceiling at
--     y 150 over the whole map, plus four upper walls riding the
--     cliff inner faces from y 88 to y 150. All gameplay space
--     (y < 88) touches none of it.
--
-- V9 changes, on the owner's orders after the V8 bake:
--   - GLASS DOME over the whole map: one giant Glass ball part
--     centred on the island, upper hemisphere doming over the
--     cliffs (peak ~608). (It shipped collidable; V10 made it
--     visual-only and moved containment to a shell — see above.)
--   - PLOT FOUNDATION SLABS REMOVED everywhere: the heroPlot
--     markings keep lawn, gold trim, corner pillars and sign
--     only. Plot1's base drops 0.88 in Main so its ground floor
--     sits directly on the lawn (see Main / PlotBuilder).
--   - ARENA CIRCLES REMOVED: the raised platform disc, gold and
--     cyan floor rings, diagonal ticks, flat medallion and the
--     entry steps are all deleted. The ring wall (r 58, four
--     compass gaps) now stands on the plaza floor itself — the
--     fight floor is flat plaza stone, clean like TSB.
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
--     flat ring markings remained (V9 removed those too).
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
--     tycoon, north) plus HERO 2 / 3 / 4: lawn, gold frame,
--     corner pillars, name sign. (V9 removed the foundation
--     slabs under all four; V11 removed the pillars' glowing
--     orbs.)
--   - The CENTRE is an open paved square (the apron) — the
--     fight ground. (V9 removed the raised platform and floor
--     markings; V11 removed the plaza discs and the arena ring
--     wall too.)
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
-- Replace logic: a World folder already stamped BayVersion 12 is
-- returned untouched. Anything else: terrain is cleared and the
-- folder destroyed, then V12 is built fresh.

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
local DIRT = Color3.fromRGB(152, 96, 52) -- V8: deeper dirt body (V7 still washed out)
local ROCK_BAND = Color3.fromRGB(104, 66, 38) -- V8: deeper band
local DIRT_LIGHT = Color3.fromRGB(178, 128, 78) -- V8: warm dirt cap
local STRATA = Color3.fromRGB(92, 60, 34) -- V8: dark strata seams in the cliff faces
local BOULDER = Color3.fromRGB(108, 102, 96) -- V8: grey rock outcrops on the inner face
local GRASS_GROUND = Color3.fromRGB(107, 172, 82) -- V11: ground tile base (grass green; tiles shade it per-tile below)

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

-- Standing cylinder (pole / trunk / tower): a Cylinder part's length runs
-- along its local X, so rotate Z 90° to stand it upright.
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

-- Marking for one superhero house plot: lawn, gold frame, four
-- corner pillars, and a name sign. (V11: the pillars' glowing
-- orbs are removed — the pillars stand plain.)
-- ALL FOUR plots use this so every plot is dressed identically.
-- V9: NO foundation slab under any plot (owner's order — the
-- slabs came off the map). Plot1's tycoon base sits directly on
-- its lawn instead (Main drops the base 0.88 so its ground floor
-- lands on the lawn top, y 0.12).
local function heroPlot(parent, cx, cz, label)
	P(parent, "PlotLawn", Vector3.new(134, 0.24, 104), Vector3.new(cx, 0, cz), LEAF, Enum.Material.Grass)
	-- gold frame on the lawn, ringing the building footprint
	P(parent, "TrimN", Vector3.new(124.4, 0.24, 1.2), Vector3.new(cx, 0.36, cz - 46.6), GOLD, Enum.Material.Metal)
	P(parent, "TrimS", Vector3.new(124.4, 0.24, 1.2), Vector3.new(cx, 0.36, cz + 46.6), GOLD, Enum.Material.Metal)
	P(parent, "TrimW", Vector3.new(1.2, 0.24, 94.4), Vector3.new(cx - 61.6, 0.36, cz), GOLD, Enum.Material.Metal)
	P(parent, "TrimE", Vector3.new(1.2, 0.24, 94.4), Vector3.new(cx + 61.6, 0.36, cz), GOLD, Enum.Material.Metal)
	-- corner pillars (V11: plain posts — the glowing orbs are gone)
	for _, px in ipairs({-56, 56}) do
		for _, pz in ipairs({-41, 41}) do
			pole(parent, "CornerPillar", 1.6, 7, Vector3.new(cx + px, 4.5, cz + pz), GUNMETAL, Enum.Material.Metal)
		end
	end
	-- name sign on the lawn edge that FACES the map centre
	-- (0,-10) — the side the plot's path arrives from — with the
	-- board yawed so its text reads correctly for a player
	-- walking in from the centre. (V12 fix: the sign used to sit
	-- on the geometric south edge of every plot, which put it on
	-- the far side for HERO 2 / 3 / 4.) A Y-rotation by yaw sends
	-- the board's local +Z to (sin yaw, 0, cos yaw); pointing +Z
	-- at the centre keeps the sign() helper's Back-face SurfaceGui
	-- readable from the centre side on all four plots. The sign
	-- stands 1.5 studs beyond the lawn edge on the centre side:
	-- the z-edges sit 53.5 from the plot centre, the x-edges 68.5
	-- (the lawn is 134 wide x 104 deep).
	local dx, dz = 0 - cx, -10 - cz
	local yaw = math.atan2(dx, dz)
	local ux, uz = math.sin(yaw), math.cos(yaw)
	local px, pz = uz, -ux -- perpendicular to the facing direction, for the two posts
	local edgeDist = (math.abs(uz) >= math.abs(ux)) and 53.5 or 68.5
	local sx, sz = cx + ux * edgeDist, cz + uz * edgeDist
	local board = sign(parent, "PlotSign", Vector3.new(16, 2.6, 0.4), Vector3.new(sx, 3.4, sz), label, GOLD)
	board.CFrame = CFrame.new(board.Position) * CFrame.Angles(0, yaw, 0)
	P(parent, "SignPost", Vector3.new(0.5, 3.4, 0.5), Vector3.new(sx - px * 6.5, 1.7, sz - pz * 6.5), GUNMETAL, Enum.Material.Metal)
	P(parent, "SignPost", Vector3.new(0.5, 3.4, 0.5), Vector3.new(sx + px * 6.5, 1.7, sz + pz * 6.5), GUNMETAL, Enum.Material.Metal)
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
	-- survive. So: unless the existing folder is already V12, wipe
	-- ALL terrain and destroy the folder — whatever version it
	-- claims to be — then build fresh.
	local existing = Workspace:FindFirstChild("World")
	if existing and existing:GetAttribute("BayVersion") == 12 then
		return existing
	end
	Workspace.Terrain:Clear()
	if existing then
		existing:Destroy()
	end

	-- ===== Terrain: WATER ONLY (V7) =====
	-- Terrain material colours can't be controlled, and the old
	-- sand/dirt terrain layers read pale and blue-washed — so the
	-- ground itself is parts now (grass tiles, below). Terrain keeps
	-- only the sea: one flat water block (no balls — owner order).
	-- Terrain:Clear() above still runs first, for the water and
	-- any legacy terrain.
	local terrain = Workspace.Terrain
	terrain:FillBlock(CFrame.new(0, -9, -10), Vector3.new(880, 10, 880), Enum.Material.Water) -- top y -4

	local world = Instance.new("Folder", Workspace)
	world.Name = "World"
	world:SetAttribute("BayVersion", 12)
	local m = Instance.new("Model", world)
	m.Name = "HeroBay"

	-- ===== GROUND: grass tile parts (V7 parts, V11 grass) =====
	-- A 9x9 grid of 102-stud tiles (918 across, centred (0,-10)) so
	-- the grass runs under and past the cliff ring (outer face at
	-- 418) with no water-level gap showing at the cliff base; the
	-- tiles hidden inside the cliffs are wasted but invisible, and
	-- the seal is guaranteed. Grass material in a green base —
	-- flat coloured ground only: Terrain.Decoration stays OFF
	-- (forced at the top of build()), so no grass blades ever
	-- grow. The per-tile shade variation is a fixed formula
	-- (±6 per channel), so every server builds the identical bay.
	-- Tile tops sit exactly at y 0 — the height every centre, path
	-- and plot measurement was already computed against.
	for tz = 0, 8 do
		for tx = 0, 8 do
			local shade = ((tx * 3 + tz * 5) % 3 - 1) * 6
			local tileCol = Color3.fromRGB(GRASS_GROUND.R * 255 + shade, GRASS_GROUND.G * 255 + shade, GRASS_GROUND.B * 255 + shade)
			P(m, "GroundTile", Vector3.new(102, 0.6, 102), Vector3.new(-408 + tx * 102, -0.3, -418 + tz * 102), tileCol, Enum.Material.Grass)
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
	-- face lands at 382 and every plot, path and the centre stay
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

	-- ===== CENTRE at the island centre C = (0, -10) =====
	-- The fight centre sits at the TRUE centre of the bay, with
	-- the four plots symmetric around it at the compass points.
	-- V11: the centre is ONLY the square apron below — the plaza
	-- disc stack (outer / inner / ring-path discs + gold ring
	-- trim) is deleted, so the paved square is the whole centre.
	local CZ = -10

	-- ===== CENTRE APRON: the paved fight square =====
	-- A 220x220 stone-paved square centred on C: the neat, clean
	-- centre for fights, like TSB. One big warm-stone Concrete slab
	-- (top y 0.28), a grid of darker seam strips every 20 studs
	-- (tops 0.31) so it reads as large stone blocks, and a
	-- gold-soft frame around the edge. Grass begins only outside
	-- the apron. (V8: slab warmed to (160,146,126) so the centre
	-- sits in the dirt palette.)
	local apron = P(m, "CentreApron", Vector3.new(220, 0.56, 220), Vector3.new(0, 0, CZ), Color3.fromRGB(160, 146, 126), Enum.Material.Concrete) -- top y 0.28
	local SEAM_COL = Color3.fromRGB(120, 116, 110)
	-- Seam strips run straight across the whole apron (V11: the
	-- plaza discs they used to split around are gone). Strip ends
	-- ABUT the apron frame's inner face (108.8), never coplanar
	-- with its outer face.
	local function seamRun(horizontal, off)
		if horizontal then
			P(m, "ApronSeam", Vector3.new(217.6, 0.06, 0.8), Vector3.new(0, 0.28, CZ + off), SEAM_COL, Enum.Material.Concrete)
		else
			P(m, "ApronSeam", Vector3.new(0.8, 0.06, 217.6), Vector3.new(off, 0.28, CZ), SEAM_COL, Enum.Material.Concrete)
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
	-- ===== CENTRE: OPEN PAVED SQUARE =====
	-- No monument, no platform, no floor circles, no ring wall
	-- (V8 removed the fountain; V9 removed the platform and the
	-- markings; V11 removed the plaza discs and the arena ring
	-- wall). The fight ground is the flat apron square, open end
	-- to end.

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

	-- ===== PATHS — apron edge to each plot's near edge (V8) =====
	-- Paths start at the apron boundary (their gold borders and
	-- seams ride at 0.37-0.40, above the apron's 0.28, so running
	-- them under the apron would poke through) and run on the four
	-- compass lines from C to each plot's lawn edge. The
	-- Plot1 path stops just short of the HERO 1 sign, which stands
	-- as a gateway across the path line at the plot's south edge.
	pathBetween(m, 0, -120, 0, -184, 14) -- apron north edge -> Plot1 (north)
	pathBetween(m, 110, -10, 169, -10, 14) -- apron east edge -> HERO 2 (east)
	pathBetween(m, -110, -10, -169, -10, 14) -- apron west edge -> HERO 3 (west)
	pathBetween(m, 0, 100, 0, 174, 14) -- apron south edge -> HERO 4 (south)

	-- ===== The four superhero house plots — IDENTICAL dress =====
	-- All four use heroPlot with identical form: same lawn, trim,
	-- pillars, sign — and (V9) no foundation slab under any of
	-- them.
	heroPlot(m, 0, -240, "HERO 1")
	heroPlot(m, 230, -10, "HERO 2")
	heroPlot(m, -230, -10, "HERO 3")
	heroPlot(m, 0, 220, "HERO 4")

	-- ===== GLASS DOME over the whole map (V9, collision V10) =====
	-- One giant Glass ball centred on the island at y -2: the
	-- lower hemisphere sinks below the water, the upper hemisphere
	-- domes over the bay — radius 610 clears the cliff corners
	-- (diagonal ~598) and the peak reaches ~608. Built here like
	-- everything else, so the version wipe removes and rebuilds
	-- it with the world.
	-- CanCollide is FALSE — the dome is purely visual (V10). It
	-- shipped collidable in V9 and the owner spawned ON TOP of
	-- it: the spawn point sits inside this solid volume, so
	-- Roblox depenetration ejected his character to the nearest
	-- outside surface — the dome's peak. ANY collidable volume
	-- containing the spawn point breaks spawning the same way,
	-- so containment lives in the shell below, never in a volume
	-- that wraps the ground. CanQuery/CanTouch off so it never
	-- interferes with clicks or touch either.
	local dome = ball(m, "GlassDome", Vector3.new(1220, 1220, 1220), Vector3.new(0, -2, -10), Color3.fromRGB(200, 225, 255), Enum.Material.Glass, 0.82)
	dome.CanCollide = false
	dome.CanQuery = false
	dome.CanTouch = false

	-- ===== CONTAINMENT SHELL (V10) =====
	-- Invisible walls + ceiling that actually keep players in,
	-- placed so they contain NO volume anywhere near the ground
	-- or the spawn (0, 0.6, 135): every part lives at y 88 or
	-- above, and all gameplay space is below that. The ceiling
	-- (y 150, just above the tallest cliff at 132) stops flight
	-- out of the bay; the four upper walls ride 1 stud inside
	-- the cliff inner faces (x ±382, z 372 / -392) from y 88 to
	-- the ceiling, sealing the band between the cliff tops
	-- (100–132) and the lid — a player climbing a cliff face
	-- meets the invisible wall at y 88. Fully transparent,
	-- CanQuery/CanTouch off; collision is their only job.
	local shell = Instance.new("Model", m)
	shell.Name = "Containment"
	local function shellPart(name, size, pos)
		local p = P(shell, name, size, pos, Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, 1)
		p.CanQuery = false
		p.CanTouch = false
		return p
	end
	shellPart("Ceiling", Vector3.new(1700, 4, 1700), Vector3.new(0, 150, -10))
	shellPart("WallEast", Vector3.new(2, 62, 800), Vector3.new(381, 119, -10))
	shellPart("WallWest", Vector3.new(2, 62, 800), Vector3.new(-381, 119, -10))
	shellPart("WallSouth", Vector3.new(800, 62, 2), Vector3.new(0, 119, 371))
	shellPart("WallNorth", Vector3.new(800, 62, 2), Vector3.new(0, 119, -391))

	m.PrimaryPart = apron
	print("[World] Hero Bay V12 built: visual-only glass dome + invisible containment shell (spawn depenetration fixed), open paved centre square (apron only — plaza discs and arena ring wall removed), 100+ stud creative dirt cliff walls, grass bay, 4 identical compass plots (no foundation slabs, plain pillars, signs facing the centre).")
	return world
end

return WorldBuilder
