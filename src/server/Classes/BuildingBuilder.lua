-- BuildingBuilder (ModuleScript) — ServerScriptService > Classes > BuildingBuilder
-- Builds a finished hero HOUSE (visual model only — no tycoon
-- logic) for plots 2-4, in the same family language as
-- PlotBuilder's tycoon base: gunmetal / steel / dark floor /
-- light glass, gold trim on real edges, walls built AROUND real
-- window openings (segments below / between / above the holes —
-- never glass pasted in front of a wall).
--
-- build(parent, cx, cz, accentColor, name):
--   The house is built in LOCAL space — footprint 104 wide x 74
--   deep, door side facing local +Z, origin at lawn level — then
--   pivoted onto the plot: PivotTo(CFrame.new(cx, 0.12, cz) *
--   CFrame.Angles(0, yaw, 0)) where yaw turns local +Z to point
--   from (cx, cz) toward the map centre (0, -10), so every
--   house's front door faces its incoming path. (Lawn top is
--   y 0.12 — the model origin sits on it.)
--   accentColor dresses the emblem disc and the door frame
--   (gold stays on window bars and the roof trim, so the four
--   houses read as one set). name is stored as the model's
--   "HeroName" attribute (the model itself is named "House").
--
-- Standing rules honoured (roblox-model-building skill):
--   - ADD ONLY: build() never destroys or modifies anything.
--     If the parent already has a "House", it is returned
--     untouched (check-if-exists guard) — Main guards the same
--     way before calling.
--   - Every part Anchored; the model's PrimaryPart is its floor
--     plate, so the house can be selected / moved as one piece.
--   - No PointLights, no orbs, no circles except the single
--     emblem disc the design calls for.

local BuildingBuilder = {}

local GUN = Color3.fromRGB(32, 36, 48)
local STEEL = Color3.fromRGB(72, 80, 98)
local FLOORC = Color3.fromRGB(54, 58, 68)
local GOLD = Color3.fromRGB(217, 164, 65)
local GLASS = Color3.fromRGB(190, 222, 245)
local DARK = Color3.fromRGB(18, 19, 24)

-- Per-floor wall bands (same system as PlotBuilder): a sill band
-- under the windows, pillars between the openings, a header band
-- over them. Windows live between SILL and WINTOP.
local SILL, WINTOP, FLOORH = 3, 9, 11

function BuildingBuilder.build(parent, cx, cz, accentColor, name)
	-- Check-if-exists guard: a plot that already has its house is
	-- left exactly as it is (bake-friendly, add-only).
	local existing = parent:FindFirstChild("House")
	if existing then
		return existing
	end

	local model = Instance.new("Model")
	model.Name = "House"
	model:SetAttribute("HeroName", name)
	model.Parent = parent

	local function P(nm, size, pos, color, mat, trans)
		local p = Instance.new("Part")
		p.Name = nm
		p.Size = size
		p.Position = pos
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Transparency = trans or 0
		p.Anchored = true
		p.CanCollide = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end

	-- ===== Wall segment math (same proven system as PlotBuilder) =====
	local function segments(spanStart, spanEnd, holes)
		local out = {}
		local cur = spanStart
		for _, h in ipairs(holes) do
			if h[1] > cur then table.insert(out, {cur, h[1]}) end
			cur = math.max(cur, h[2])
		end
		if cur < spanEnd then table.insert(out, {cur, spanEnd}) end
		return out
	end
	local function glassRow(centres, w)
		local t = {}
		for _, c in ipairs(centres) do table.insert(t, {c = c, w = w, kind = "glass"}) end
		return t
	end
	-- One window dressed PlotBuilder-style: a real Glass pane set
	-- INTO the opening, gold sill + head bars and a steel mullion
	-- centred on it (bars thicker than the glass, so they
	-- protrude — never a shared face).
	local function dressWindowZ(zPos, baseY, o)
		local g = P("WindowGlass", Vector3.new(o.w, WINTOP - SILL, 0.2), Vector3.new(o.c, baseY + (SILL + WINTOP) / 2, zPos), GLASS, Enum.Material.Glass, 0.55)
		g.CanCollide = false
		g.CanTouch = false
		g.CanQuery = false
		P("WinSillBar", Vector3.new(o.w + 0.5, 0.4, 0.55), Vector3.new(o.c, baseY + SILL + 0.1, zPos), GOLD, Enum.Material.Metal)
		P("WinHeadBar", Vector3.new(o.w + 0.5, 0.4, 0.55), Vector3.new(o.c, baseY + WINTOP - 0.1, zPos), GOLD, Enum.Material.Metal)
		local m = P("WinMullion", Vector3.new(0.35, WINTOP - SILL, 0.55), Vector3.new(o.c, baseY + (SILL + WINTOP) / 2, zPos), STEEL, Enum.Material.Metal)
		m.CanCollide = false
	end
	local function dressWindowX(xPos, baseY, o)
		local g = P("WindowGlass", Vector3.new(0.2, WINTOP - SILL, o.w), Vector3.new(xPos, baseY + (SILL + WINTOP) / 2, o.c), GLASS, Enum.Material.Glass, 0.55)
		g.CanCollide = false
		g.CanTouch = false
		g.CanQuery = false
		P("WinSillBar", Vector3.new(0.55, 0.4, o.w + 0.5), Vector3.new(xPos, baseY + SILL + 0.1, o.c), GOLD, Enum.Material.Metal)
		P("WinHeadBar", Vector3.new(0.55, 0.4, o.w + 0.5), Vector3.new(xPos, baseY + WINTOP - 0.1, o.c), GOLD, Enum.Material.Metal)
		local m = P("WinMullion", Vector3.new(0.55, WINTOP - SILL, 0.35), Vector3.new(xPos, baseY + (SILL + WINTOP) / 2, o.c), STEEL, Enum.Material.Metal)
		m.CanCollide = false
	end
	-- Wall along X at fixed z, span -52..52. Openings are
	-- {c, w, kind} measured along X; kind "door" punches the sill
	-- band too (the doorway reaches the floor), kind "glass"
	-- leaves the sill standing and gets a dressed pane.
	local function wallRunZ(zPos, baseY, openings)
		local doorHoles, allHoles = {}, {}
		for _, o in ipairs(openings) do
			table.insert(allHoles, {o.c - o.w / 2, o.c + o.w / 2})
			if o.kind == "door" then table.insert(doorHoles, {o.c - o.w / 2, o.c + o.w / 2}) end
		end
		table.sort(allHoles, function(a, b) return a[1] < b[1] end)
		table.sort(doorHoles, function(a, b) return a[1] < b[1] end)
		for _, s in ipairs(segments(-52, 52, doorHoles)) do
			P("WallSill", Vector3.new(s[2] - s[1], SILL, 2), Vector3.new((s[1] + s[2]) / 2, baseY + SILL / 2, zPos), GUN, Enum.Material.Metal)
		end
		P("WallHeader", Vector3.new(104, FLOORH - WINTOP, 2), Vector3.new(0, baseY + (WINTOP + FLOORH) / 2, zPos), GUN, Enum.Material.Metal)
		for _, s in ipairs(segments(-52, 52, allHoles)) do
			P("WallPillar", Vector3.new(s[2] - s[1], WINTOP - SILL, 2), Vector3.new((s[1] + s[2]) / 2, baseY + (SILL + WINTOP) / 2, zPos), GUN, Enum.Material.Metal)
		end
		for _, o in ipairs(openings) do
			if o.kind == "glass" then dressWindowZ(zPos, baseY, o) end
		end
	end
	-- Wall along Z at fixed x, span -37..37. No doors on the sides.
	local function wallRunX(xPos, baseY, openings)
		local allHoles = {}
		for _, o in ipairs(openings) do
			table.insert(allHoles, {o.c - o.w / 2, o.c + o.w / 2})
		end
		table.sort(allHoles, function(a, b) return a[1] < b[1] end)
		P("WallSill", Vector3.new(2, SILL, 74), Vector3.new(xPos, baseY + SILL / 2, 0), GUN, Enum.Material.Metal)
		P("WallHeader", Vector3.new(2, FLOORH - WINTOP, 74), Vector3.new(xPos, baseY + (WINTOP + FLOORH) / 2, 0), GUN, Enum.Material.Metal)
		for _, s in ipairs(segments(-37, 37, allHoles)) do
			P("WallPillar", Vector3.new(2, WINTOP - SILL, s[2] - s[1]), Vector3.new(xPos, baseY + (SILL + WINTOP) / 2, (s[1] + s[2]) / 2), GUN, Enum.Material.Metal)
		end
		for _, o in ipairs(openings) do
			if o.kind == "glass" then dressWindowX(xPos, baseY, o) end
		end
	end

	-- ===== Floor plate (the model's root) =====
	local plate = P("FloorPlate", Vector3.new(104, 0.4, 74), Vector3.new(0, 0.2, 0), FLOORC, Enum.Material.SmoothPlastic)
	model.PrimaryPart = plate

	-- ===== Two floors of walls, 11 studs each =====
	for floor = 1, 2 do
		local baseY = 0.4 + (floor - 1) * FLOORH
		if floor == 1 then
			-- Front (+Z): centred door (10 wide x 9 tall) with a
			-- closed dark panel set into the opening and an accent
			-- frame mounted proud of the face; a 14x6 window each side.
			local front = glassRow({-26, 26}, 14)
			table.insert(front, {c = 0, w = 10, kind = "door"})
			wallRunZ(37, baseY, front)
			P("DoorPanel", Vector3.new(10, 9, 0.5), Vector3.new(0, baseY + 4.5, 37), DARK, Enum.Material.Metal)
			P("DoorFrameSide", Vector3.new(0.7, 9.6, 0.7), Vector3.new(-5.35, baseY + 4.8, 38.2), accentColor, Enum.Material.Metal)
			P("DoorFrameSide", Vector3.new(0.7, 9.6, 0.7), Vector3.new(5.35, baseY + 4.8, 38.2), accentColor, Enum.Material.Metal)
			P("DoorFrameHead", Vector3.new(11.4, 0.7, 0.7), Vector3.new(0, baseY + 9.35, 38.2), accentColor, Enum.Material.Metal)
		else
			-- Front, floor 2: three windows.
			wallRunZ(37, baseY, glassRow({-30, 0, 30}, 14))
		end
		-- Back (-Z): two windows per floor, no door.
		wallRunZ(-37, baseY, glassRow({-20, 20}, 12))
		-- Sides: three windows per floor each.
		wallRunX(-52, baseY, glassRow({-24, 0, 24}, 12))
		wallRunX(52, baseY, glassRow({-24, 0, 24}, 12))
	end

	-- ===== Flat roof: overhang slab, gold edge trim, parapet =====
	-- Wall tops land at 0.4 + 11 + 11 = 22.4; the slab's bottom
	-- sits exactly there (centre 22.9, top 23.4).
	P("RoofSlab", Vector3.new(110, 1, 80), Vector3.new(0, 22.9, 0), GUN, Enum.Material.Metal)
	P("RoofTrim", Vector3.new(110, 0.35, 0.7), Vector3.new(0, 23.55, 39.6), GOLD, Enum.Material.Metal)
	P("RoofTrim", Vector3.new(110, 0.35, 0.7), Vector3.new(0, 23.55, -39.6), GOLD, Enum.Material.Metal)
	P("RoofTrim", Vector3.new(0.7, 0.35, 78.6), Vector3.new(54.6, 23.55, 0), GOLD, Enum.Material.Metal)
	P("RoofTrim", Vector3.new(0.7, 0.35, 78.6), Vector3.new(-54.6, 23.55, 0), GOLD, Enum.Material.Metal)
	P("Parapet", Vector3.new(104, 2, 1), Vector3.new(0, 24.4, 36.5), GUN, Enum.Material.Metal)
	P("Parapet", Vector3.new(104, 2, 1), Vector3.new(0, 24.4, -36.5), GUN, Enum.Material.Metal)
	P("Parapet", Vector3.new(1, 2, 72), Vector3.new(51.5, 24.4, 0), GUN, Enum.Material.Metal)
	P("Parapet", Vector3.new(1, 2, 72), Vector3.new(-51.5, 24.4, 0), GUN, Enum.Material.Metal)

	-- ===== Accent emblem: a thin neon disc standing on the front
	-- parapet centre, face to the incoming path. A Cylinder's
	-- length runs along local X, so yaw 90° turns its axis to Z
	-- and the round face looks along +Z. Its bottom 0.5 is
	-- embedded in the parapet top, so it reads as mounted. =====
	local emblem = P("Emblem", Vector3.new(0.5, 8, 8), Vector3.new(0, 28.9, 37), accentColor, Enum.Material.Neon)
	emblem.Shape = Enum.PartType.Cylinder
	emblem.CFrame = CFrame.new(0, 28.9, 37) * CFrame.Angles(0, math.rad(90), 0)

	-- ===== Pivot onto the plot, front door facing the centre =====
	-- Local +Z must map to the direction from (cx, cz) to
	-- (0, -10): a Y-rotation by yaw sends +Z to
	-- (sin yaw, 0, cos yaw), so yaw = atan2(dx, dz).
	local yaw = math.atan2(0 - cx, -10 - cz)
	model:PivotTo(CFrame.new(cx, 0.12, cz) * CFrame.Angles(0, yaw, 0))
	return model
end

return BuildingBuilder
