-- PlotBuilder (ModuleScript) — ServerScriptService > Classes > PlotBuilder
-- Builds the whole V7 tycoon base (all parts, stage-tagged) into a plot folder.
-- Nothing is visible-logic here: TycoonSystem hides stages > 0 at server start
-- and reveals them as the button chain is bought.
-- Buildings phase: the built model is named "Building" (it was
-- "HeroTycoonBaseV6" before). Main keeps a bake only under the
-- new name at the right spot — a legacy-named bake is treated
-- as stale and rebuilt.
-- V8: build(plot, origin) — the base is built around (0,0,-20); pass
-- origin to have every part shifted there after the build (Main
-- passes (0,-0.88,-240) so Plot1 sits at the north plot point,
-- dropped 0.88 since V9 removed the foundation slab — see the
-- FOUNDATION section). The default is (0,0,-20), the historical
-- behaviour.

local PlotBuilder = {}

function PlotBuilder.build(plot, origin)
local function folder(parent, name)
	local f = parent:FindFirstChild(name) or Instance.new("Folder", parent)
	f.Name = name
	return f
end
local baseF = folder(plot, "Base")
local buttonsF = folder(plot, "Buttons")
local buildF = folder(plot, "Build")
local prodF = folder(plot, "Production")

local model = Instance.new("Model", plot)
model.Name = "Building"

local GUN = Color3.fromRGB(32, 36, 48)
local GUN2 = Color3.fromRGB(44, 50, 66)
local STEEL = Color3.fromRGB(72, 80, 98)
local FLOORC = Color3.fromRGB(54, 58, 68)
local LIGHTC = Color3.fromRGB(232, 226, 210)
local CYAN = Color3.fromRGB(70, 200, 255)
local RED = Color3.fromRGB(255, 50, 60)
local GOLD = Color3.fromRGB(217, 164, 65)
local GOLDL = Color3.fromRGB(255, 205, 110)
local GLASS = Color3.fromRGB(190, 222, 245)
local GREEN = Color3.fromRGB(70, 220, 130)
local DARK = Color3.fromRGB(18, 19, 24)

local CURRENT_STAGE = 0
local function P(parent, name, size, pos, color, mat, trans)
	local p = Instance.new("Part")
	p:SetAttribute("Stage", CURRENT_STAGE)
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
local function ball(parent, name, size, pos, color, mat)
	local p = P(parent, name, Vector3.new(size, size, size), pos, color, mat)
	p.Shape = Enum.PartType.Ball
	p.CanCollide = false
	return p
end
local function sign(parent, name, size, pos, text, color, face)
	local board = P(parent, name, size, pos, GUN2, Enum.Material.Metal)
	local sg = Instance.new("SurfaceGui", board)
	sg.Face = face or Enum.NormalId.Back
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	local t = Instance.new("TextLabel", sg)
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextColor3 = color
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	return board
end

-- ===== Wall segment math (same proven system as V4) =====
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
local SILL, MIDTOP = 3, 11
local function wallZ(zPos, FY, openings)
	local doorHoles, allHoles = {}, {}
	for _, o in ipairs(openings) do
		table.insert(allHoles, {o.c - o.w / 2, o.c + o.w / 2})
		if o.kind == "door" then table.insert(doorHoles, {o.c - o.w / 2, o.c + o.w / 2}) end
	end
	table.sort(allHoles, function(a, b) return a[1] < b[1] end)
	table.sort(doorHoles, function(a, b) return a[1] < b[1] end)
	for _, s in ipairs(segments(-55, 55, doorHoles)) do
		P(buildF, "WallSill", Vector3.new(s[2] - s[1], SILL, 2), Vector3.new((s[1] + s[2]) / 2, FY + SILL / 2, zPos), GUN, Enum.Material.Metal)
	end
	P(buildF, "WallHeader", Vector3.new(110, 15 - MIDTOP, 2), Vector3.new(0, FY + (MIDTOP + 15) / 2, zPos), GUN, Enum.Material.Metal)
	for _, s in ipairs(segments(-55, 55, allHoles)) do
		P(buildF, "WallPillar", Vector3.new(s[2] - s[1], MIDTOP - SILL, 2), Vector3.new((s[1] + s[2]) / 2, FY + (SILL + MIDTOP) / 2, zPos), GUN, Enum.Material.Metal)
	end
	for _, o in ipairs(openings) do
		if o.kind == "glass" then
			local g = P(buildF, "RealWindowGlass", Vector3.new(o.w, MIDTOP - SILL, 0.2), Vector3.new(o.c, FY + (SILL + MIDTOP) / 2, zPos), GLASS, Enum.Material.Glass, 0.6)
			g.CanCollide = false
			-- frame bars are THICKER than the glass and centred on it — they protrude, never share a face
			P(buildF, "WinSillBar", Vector3.new(o.w + 0.5, 0.4, 0.55), Vector3.new(o.c, FY + SILL + 0.1, zPos), GOLD, Enum.Material.Metal)
			P(buildF, "WinHeadBar", Vector3.new(o.w + 0.5, 0.4, 0.55), Vector3.new(o.c, FY + MIDTOP - 0.1, zPos), GOLD, Enum.Material.Metal)
			local m = P(buildF, "WinMullion", Vector3.new(0.35, MIDTOP - SILL, 0.55), Vector3.new(o.c, FY + (SILL + MIDTOP) / 2, zPos), STEEL, Enum.Material.Metal)
			m.CanCollide = false
		end
	end
end
local function wallX(xPos, FY, openings)
	local doorHoles, allHoles = {}, {}
	for _, o in ipairs(openings) do
		table.insert(allHoles, {o.c - o.w / 2, o.c + o.w / 2})
		if o.kind == "door" then table.insert(doorHoles, {o.c - o.w / 2, o.c + o.w / 2}) end
	end
	table.sort(allHoles, function(a, b) return a[1] < b[1] end)
	table.sort(doorHoles, function(a, b) return a[1] < b[1] end)
	for _, s in ipairs(segments(-40, 40, doorHoles)) do
		P(buildF, "WallSill", Vector3.new(2, SILL, s[2] - s[1]), Vector3.new(xPos, FY + SILL / 2, -20 + (s[1] + s[2]) / 2), GUN, Enum.Material.Metal)
	end
	P(buildF, "WallHeader", Vector3.new(2, 15 - MIDTOP, 80), Vector3.new(xPos, FY + (MIDTOP + 15) / 2, -20), GUN, Enum.Material.Metal)
	for _, s in ipairs(segments(-40, 40, allHoles)) do
		P(buildF, "WallPillar", Vector3.new(2, MIDTOP - SILL, s[2] - s[1]), Vector3.new(xPos, FY + (SILL + MIDTOP) / 2, -20 + (s[1] + s[2]) / 2), GUN, Enum.Material.Metal)
	end
	for _, o in ipairs(openings) do
		if o.kind == "glass" then
			local g = P(buildF, "RealWindowGlass", Vector3.new(0.2, MIDTOP - SILL, o.w), Vector3.new(xPos, FY + (SILL + MIDTOP) / 2, -20 + o.c), GLASS, Enum.Material.Glass, 0.6)
			g.CanCollide = false
			P(buildF, "WinSillBar", Vector3.new(0.55, 0.4, o.w + 0.5), Vector3.new(xPos, FY + SILL + 0.1, -20 + o.c), GOLD, Enum.Material.Metal)
			P(buildF, "WinHeadBar", Vector3.new(0.55, 0.4, o.w + 0.5), Vector3.new(xPos, FY + MIDTOP - 0.1, -20 + o.c), GOLD, Enum.Material.Metal)
			local m = P(buildF, "WinMullion", Vector3.new(0.55, MIDTOP - SILL, 0.35), Vector3.new(xPos, FY + (SILL + MIDTOP) / 2, -20 + o.c), STEEL, Enum.Material.Metal)
			m.CanCollide = false
		end
	end
end
local function glassRow(centres, w)
	local t = {}
	for _, c in ipairs(centres) do table.insert(t, {c = c, w = w, kind = "glass"}) end
	return t
end

-- ================= FOUNDATION =================
-- V9: the foundation slab is GONE (owner's order — plot
-- foundations came off the map). The base's lowest part is now
-- the GroundFloor (build centre y 1.2, bottom y 1.0); Main drops
-- the whole base 0.88 via the origin so that bottom lands
-- exactly on the plot lawn top (y 0.12).
P(baseF, "GroundFloor", Vector3.new(110, 0.4, 80), Vector3.new(0, 1.2, -20), FLOORC, Enum.Material.SmoothPlastic)
-- Spawn on the EAST side — well clear of the door corridor
P(baseF, "SpawnPadBase", Vector3.new(10, 0.25, 10), Vector3.new(30, 1.55, 8), STEEL, Enum.Material.Metal)
local spawn = P(baseF, "SpawnPad", Vector3.new(8, 0.25, 8), Vector3.new(30, 1.8, 8), CYAN, Enum.Material.Neon, 0.35)
spawn.CanCollide = false
CURRENT_STAGE = 5
-- Entrance corridor floor frame (thin gold lines, raised clear of the floor — nothing else goes inside it)
P(baseF, "DoorFrameL", Vector3.new(0.35, 0.18, 17), Vector3.new(-11, 1.55, 10), GOLD, Enum.Material.Metal)
P(baseF, "DoorFrameR", Vector3.new(0.35, 0.18, 17), Vector3.new(11, 1.55, 10), GOLD, Enum.Material.Metal)
P(baseF, "DoorFrameIn", Vector3.new(22.35, 0.18, 0.35), Vector3.new(0, 1.55, 1.6), GOLD, Enum.Material.Metal)
CURRENT_STAGE = 0

-- ================= FLOORS + ATRIUM =================
local FLOORS = {
	{ Y = 1.4, Name = "FLOOR 1 - PRODUCTION" },
	{ Y = 16.4, Name = "FLOOR 2 - DROPPERS + UPGRADES" },
	{ Y = 31.4, Name = "FLOOR 3 - GEAR" },
	{ Y = 46.4, Name = "FLOOR 4 - SUITS" },
}
local ROOF_Y = 61.4

-- Slab built AROUND two voids: the atrium (x -20..20, z -45..5) and the stairwell (x 40..55, z -15..20)
local function atriumSlab(topY, withBridge)
	P(buildF, "SlabWest", Vector3.new(35, 1, 80), Vector3.new(-37.5, topY - 0.5, -20), GUN2, Enum.Material.Concrete)
	P(buildF, "SlabEastMid", Vector3.new(20, 1, 80), Vector3.new(30, topY - 0.5, -20), GUN2, Enum.Material.Concrete)
	P(buildF, "SlabEastBack", Vector3.new(15, 1, 45), Vector3.new(47.5, topY - 0.5, -37.5), GUN2, Enum.Material.Concrete)
	P(buildF, "SlabNorth", Vector3.new(40, 1, 15), Vector3.new(0, topY - 0.5, -52.5), GUN2, Enum.Material.Concrete)
	P(buildF, "SlabSouth", Vector3.new(40, 1, 15), Vector3.new(0, topY - 0.5, 12.5), GUN2, Enum.Material.Concrete)
	if withBridge then
		-- Bridge across the atrium, top flush with the floor, gold edge lines raised clear above it
		P(buildF, "Bridge", Vector3.new(40, 0.8, 8), Vector3.new(0, topY - 0.4, -20), STEEL, Enum.Material.Metal)
		P(buildF, "BridgeEdgeN", Vector3.new(40, 0.15, 0.3), Vector3.new(0, topY + 0.1, -23.8), GOLD, Enum.Material.Metal)
		P(buildF, "BridgeEdgeS", Vector3.new(40, 0.15, 0.3), Vector3.new(0, topY + 0.1, -16.2), GOLD, Enum.Material.Metal)
		for _, zz in ipairs({-24.3, -15.7}) do
			local bg = P(buildF, "BridgeGlass", Vector3.new(40, 2.2, 0.15), Vector3.new(0, topY + 1.3, zz), GLASS, Enum.Material.Glass, 0.55)
			bg.CanCollide = false
			P(buildF, "BridgeRail", Vector3.new(40, 0.3, 0.35), Vector3.new(0, topY + 2.55, zz), GOLD, Enum.Material.Metal)
		end
	end
	-- Glass balcony railings around the atrium (stand 0.6 in from the slab edge — no shared faces)
	local function railX(x, len, zc)
		local g = P(buildF, "BalconyGlass", Vector3.new(0.15, 2.4, len), Vector3.new(x, topY + 1.4, zc), GLASS, Enum.Material.Glass, 0.55)
		g.CanCollide = false
		P(buildF, "BalconyRail", Vector3.new(0.35, 0.3, len), Vector3.new(x, topY + 2.75, zc), GOLD, Enum.Material.Metal)
	end
	local function railZ(z, len, xc)
		local g = P(buildF, "BalconyGlass", Vector3.new(len, 2.4, 0.15), Vector3.new(xc, topY + 1.4, z), GLASS, Enum.Material.Glass, 0.55)
		g.CanCollide = false
		P(buildF, "BalconyRail", Vector3.new(len, 0.3, 0.35), Vector3.new(xc, topY + 2.75, z), GOLD, Enum.Material.Metal)
	end
	railX(-19.4, 48, -20)
	railX(19.4, 48, -20)
	railZ(-44.4, 38, 0)
	railZ(4.4, 38, 0)
	-- Stairwell guard rail (east-mid slab edge, x=40)
	P(buildF, "StairRail", Vector3.new(0.35, 0.3, 35), Vector3.new(39.4, topY + 2.75, 2.5), GOLD, Enum.Material.Metal)
	local sg2 = P(buildF, "StairGlass", Vector3.new(0.15, 2.4, 35), Vector3.new(39.4, topY + 1.4, 2.5), GLASS, Enum.Material.Glass, 0.55)
	sg2.CanCollide = false
end

local function ceilingLights(Y)
	-- Plain warm panels (NOT neon) over the west and east sections only — the atrium stays open.
	-- Panels hang at Y+13.7, a clear 0.3 below the slab above them (that gap is a flicker fix).
	for _, x in ipairs({-38, 30}) do
		for _, z in ipairs({-40, -20, 0}) do
			local panel = P(buildF, "CeilingLight", Vector3.new(12, 0.25, 6), Vector3.new(x, Y + 13.7, z), LIGHTC, Enum.Material.SmoothPlastic)
			panel.CanCollide = false
			if z == -20 then
				local pt = Instance.new("PointLight", panel)
				pt.Color = LIGHTC
				pt.Range = 30
				pt.Brightness = 1.1
			end
		end
	end
end

local function stairs(fromY, toY)
	for i = 0, 13 do
		local y = fromY + (i + 0.5) * ((toY - fromY) / 14)
		local z = 16 - i * 2.35
		P(buildF, "Stair", Vector3.new(13, 1, 2.4), Vector3.new(47.5, y, z), STEEL, Enum.Material.Metal)
		local edge = P(buildF, "StairEdge", Vector3.new(13, 0.15, 0.3), Vector3.new(47.5, y + 0.6, z - 1.15), GOLD, Enum.Material.Metal)
		edge.CanCollide = false
	end
end

local STAGE_BY_FLOOR = {5, 7, 10, 12}
for idx, fl in ipairs(FLOORS) do
	CURRENT_STAGE = STAGE_BY_FLOOR[idx]
	local Y = fl.Y
	if idx == 1 then
		local front = glassRow({-38, -20, 20, 38}, 11)
		table.insert(front, {c = 0, w = 18, kind = "door"})
		wallZ(19, Y, front)
	else
		wallZ(19, Y, glassRow({-40, -20, 0, 20, 40}, 12))
	end
	wallZ(-59, Y, glassRow({-40, -20, 0, 20, 40}, 12))
	wallX(-54, Y, glassRow({-27, 0, 27}, 12))
	wallX(54, Y, glassRow({-27, 0, 27}, 12))
	-- Exterior floor band, offset 0.35 proud of the wall face (was flush in V4 — a flicker source)
	P(buildF, "FloorBandF", Vector3.new(112, 0.7, 0.4), Vector3.new(0, Y + 0.6, 20.35), STEEL, Enum.Material.Metal)
	P(buildF, "FloorBandB", Vector3.new(112, 0.7, 0.4), Vector3.new(0, Y + 0.6, -60.35), STEEL, Enum.Material.Metal)
	sign(buildF, "FloorSign", Vector3.new(34, 2.6, 0.3), Vector3.new(-20, Y + 12.8, -57.6), fl.Name, GOLDL)
	ceilingLights(Y)
	if idx > 1 then atriumSlab(Y, true) end
end
CURRENT_STAGE = 14
atriumSlab(ROOF_Y, false)
CURRENT_STAGE = 7
stairs(FLOORS[1].Y, FLOORS[2].Y)
CURRENT_STAGE = 10
stairs(FLOORS[2].Y, FLOORS[3].Y)
CURRENT_STAGE = 12
stairs(FLOORS[3].Y, FLOORS[4].Y)
CURRENT_STAGE = 14
stairs(FLOORS[4].Y, ROOF_Y)

-- Atrium pendant lights: two long rods hanging through the void from the roof, soft light for all floors
for _, z in ipairs({-32, -8}) do
	P(buildF, "PendantRod", Vector3.new(0.35, 16, 0.35), Vector3.new(0, ROOF_Y - 7, z), STEEL, Enum.Material.Metal)
	local orb = ball(buildF, "PendantLight", 2.2, Vector3.new(0, ROOF_Y - 15.5, z), LIGHTC, Enum.Material.Neon)
	local pt = Instance.new("PointLight", orb)
	pt.Color = LIGHTC
	pt.Range = 36
	pt.Brightness = 1.0
end
-- Glass skylight over the atrium at roof level, raised 1.5 above the roof slab on steel posts
for _, sx in ipairs({-1, 1}) do
	for _, sz in ipairs({-1, 1}) do
		P(buildF, "SkyPost", Vector3.new(0.6, 1.5, 0.6), Vector3.new(sx * 21, ROOF_Y + 0.75, -20 + sz * 26), STEEL, Enum.Material.Metal)
	end
end
local sky = P(buildF, "Skylight", Vector3.new(44, 0.25, 54), Vector3.new(0, ROOF_Y + 1.6, -20), GLASS, Enum.Material.Glass, 0.55)
sky.CanCollide = false

-- ================= LASER DOOR (steady lasers — no flicker animation anywhere) =================
CURRENT_STAGE = 6
local doorF = folder(buildF, "LaserDoor")
P(doorF, "PostL", Vector3.new(1.8, 11.5, 1.8), Vector3.new(-9, 7.15, 19), GUN2, Enum.Material.Metal)
P(doorF, "PostR", Vector3.new(1.8, 11.5, 1.8), Vector3.new(9, 7.15, 19), GUN2, Enum.Material.Metal)
for i = 0, 4 do
	local bar = P(doorF, "LaserBar", Vector3.new(16.2, 0.4, 0.4), Vector3.new(0, 3.2 + i * 2.1, 19), RED, Enum.Material.Neon)
	bar.CanCollide = false
	for _, sx in ipairs({-1, 1}) do
		ball(doorF, "Emitter", 0.85, Vector3.new(sx * 8, 3.2 + i * 2.1, 19), RED, Enum.Material.Neon)
	end
end
sign(doorF, "DoorSign", Vector3.new(16, 1.8, 0.3), Vector3.new(0, 15.6, 20.4), "OWNER ONLY", RED)
CURRENT_STAGE = 14
sign(buildF, "NameBoard", Vector3.new(36, 3.4, 0.4), Vector3.new(0, ROOF_Y + 3, 20.4), "HERO TYCOON", GOLDL)

-- ================= PRODUCTION (west half) + WORKING BELT =================
CURRENT_STAGE = 2
local BELT_X = -25
P(prodF, "BeltBase", Vector3.new(9, 1.2, 58), Vector3.new(BELT_X, 2, -22), GUN2, Enum.Material.Metal)
P(prodF, "BeltTop", Vector3.new(7, 0.4, 58), Vector3.new(BELT_X, 2.8, -22), DARK, Enum.Material.SmoothPlastic)
P(prodF, "BeltRailW", Vector3.new(0.4, 0.7, 58), Vector3.new(BELT_X - 4.7, 3, -22), GOLD, Enum.Material.Metal)
P(prodF, "BeltRailE", Vector3.new(0.4, 0.7, 58), Vector3.new(BELT_X + 4.7, 3, -22), GOLD, Enum.Material.Metal)
for i = 0, 13 do
	-- steel slat lines, raised 0.12 clear of the belt surface (no coplanar flicker, no neon glow)
	local slat = P(prodF, "BeltSlat", Vector3.new(7, 0.12, 0.6), Vector3.new(BELT_X, 3.08, -48 + i * 4), STEEL, Enum.Material.Metal)
	slat.CanCollide = false
end

-- 3 dropper machines west of the belt, each with a gantry over the belt
local DROPPER_Z = {-40, -24, -8}
for i, z in ipairs(DROPPER_Z) do
	CURRENT_STAGE = i + 1
	P(prodF, "DropperUnit", Vector3.new(7, 4.5, 6), Vector3.new(-40, 3.65, z), GUN2, Enum.Material.Metal)
	P(prodF, "DropperUnitTop", Vector3.new(7.6, 0.5, 6.6), Vector3.new(-40, 6.15, z), GOLD, Enum.Material.Metal)
	P(prodF, "FeedPipe", Vector3.new(7, 0.6, 1.2), Vector3.new(-34.5, 5.8, z), STEEL, Enum.Material.Metal)
	P(prodF, "GantryPostW", Vector3.new(0.7, 6, 0.7), Vector3.new(BELT_X - 6.5, 4.4, z), STEEL, Enum.Material.Metal)
	P(prodF, "GantryPostE", Vector3.new(0.7, 6, 0.7), Vector3.new(BELT_X + 6.5, 4.4, z), STEEL, Enum.Material.Metal)
	P(prodF, "GantryBar", Vector3.new(13.7, 0.7, 0.7), Vector3.new(BELT_X, 7.6, z), STEEL, Enum.Material.Metal)
	P(prodF, "Nozzle", Vector3.new(1.8, 1.4, 1.8), Vector3.new(BELT_X, 6.6, z), GUN2, Enum.Material.Metal)
	local light = ball(prodF, "DropperLight", 0.8, Vector3.new(BELT_X, 8.3, z), (i == 1) and GREEN or RED, Enum.Material.Neon)
	light:SetAttribute("DropperIdx", i)
end

-- Collector at the front end of the belt (WEST side — the door corridor stays empty)
CURRENT_STAGE = 1
P(prodF, "CollectorPlatform", Vector3.new(15, 1, 10), Vector3.new(BELT_X, 1.9, 3), GUN2, Enum.Material.Metal)
P(prodF, "CollectorSpot", Vector3.new(8, 0.25, 6), Vector3.new(BELT_X, 2.55, 3), GOLD, Enum.Material.Metal)
local screen = P(prodF, "DisplayScreen", Vector3.new(0.4, 5.5, 12), Vector3.new(-15.5, 6.2, 3), GUN2, Enum.Material.Metal)
local dsg = Instance.new("SurfaceGui", screen)
dsg.Face = Enum.NormalId.Right
dsg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
dsg.PixelsPerStud = 50
local dl = Instance.new("TextLabel", dsg)
dl.Name = "AmountLabel"
dl.Size = UDim2.fromScale(1, 1)
dl.BackgroundTransparency = 1
dl.Text = "$0"
dl.TextColor3 = GREEN
dl.Font = Enum.Font.GothamBold
dl.TextScaled = true
local tray = P(prodF, "CashTray", Vector3.new(1.5, 0.8, 6), Vector3.new(-17.5, 2.2, 3), GOLD, Enum.Material.Metal)
tray.CanCollide = false

-- ================= BUTTONS NEXT TO THE BELT (east side of it, on the walkway) =================
local function buyPad(name, pos, text, stageNum)
	-- BEAUTIFUL BUTTON: round stepped disc — dark base, gold ring, glowing top —
	-- with the name + price floating above it in a billboard. No flat square pads.
	local function disc(n, thick, dia, y, color, mat, trans)
		local d = P(buttonsF, n, Vector3.new(thick, dia, dia), Vector3.new(pos.X, y, pos.Z), color, mat, trans)
		d.Shape = Enum.PartType.Cylinder
		d.CFrame = CFrame.new(pos.X, y, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
		d:SetAttribute("Stage", 0)
		d:SetAttribute("ButtonStage", stageNum)
		return d
	end
	disc(name .. "Base", 0.4, 5.8, pos.Y, GUN2, Enum.Material.Metal)
	disc(name .. "Ring", 0.55, 4.7, pos.Y + 0.06, GOLD, Enum.Material.Metal)
	local pad = disc(name, 0.7, 3.7, pos.Y + 0.12, GOLDL, Enum.Material.Neon, 0.1)
	local bb = Instance.new("BillboardGui", pad)
	bb.Size = UDim2.new(0, 190, 0, 62)
	bb.StudsOffset = Vector3.new(0, 2.8, 0)
	bb.MaxDistance = 70
	bb.AlwaysOnTop = true
	local t = Instance.new("TextLabel", bb)
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = GUN
	t.BackgroundTransparency = 0.25
	t.Text = text
	t.TextColor3 = GOLDL
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	Instance.new("UICorner", t)
	return pad
end
buyPad("Btn_collector", Vector3.new(-13, 1.65, 6), "Collector\nFREE", 1)
buyPad("Btn_dropper1", Vector3.new(-13, 1.65, -40), "Dropper 1\nFREE", 2)
buyPad("Btn_dropper2", Vector3.new(-13, 1.65, -24), "Dropper 2\n$50", 3)
buyPad("Btn_dropper3", Vector3.new(-13, 1.65, -8), "Dropper 3\n$120", 4)
-- Building buttons: a neat row on the east side of the base plate, in chain order
local buildButtons = {
	{ "Btn_walls", "Walls + Windows\n$200", 5 }, { "Btn_laserdoor", "Laser Door\n$350", 6 },
	{ "Btn_floor2", "Floor 2\n$600", 7 }, { "Btn_floor3", "Floor 3\n$1,500", 10 },
	{ "Btn_floor4", "Floor 4\n$3,000", 12 }, { "Btn_roof", "Roof\n$4,500", 14 },
	{ "Btn_rebirth", "Rebirth\n$5,000", 15 },
}
for i, b in ipairs(buildButtons) do
	buyPad(b[1], Vector3.new(28, 1.65, 14 - (i - 1) * 8), b[2], b[3])
end

-- ================= V6: BELTS + DROPPERS ON EVERY UPPER FLOOR =================
-- Each upper floor gets the same working line as the ground: belt on the west section,
-- 2 dropper units against the west wall, buy pads NEXT TO THE BELT on that floor.
-- All belts run back -> front and pour into ONE glass drop tube at the front end (x=-25, z=2),
-- which falls straight to the ground collector. Higher floor = higher product value.
local UPPER_PRICES = { [2] = {200, 800}, [3] = {500, 2000}, [4] = {1200, 4000} }
local D2_STAGE = { [2] = 9, [3] = 11, [4] = 13 }
for fIdx = 2, 4 do
	CURRENT_STAGE = STAGE_BY_FLOOR[fIdx]
	local Y = FLOORS[fIdx].Y
	P(prodF, "BeltBaseF" .. fIdx, Vector3.new(9, 1.2, 48), Vector3.new(BELT_X, Y + 1.2, -24), GUN2, Enum.Material.Metal)
	P(prodF, "BeltTopF" .. fIdx, Vector3.new(7, 0.4, 48), Vector3.new(BELT_X, Y + 2, -24), DARK, Enum.Material.SmoothPlastic)
	P(prodF, "BeltRailWF" .. fIdx, Vector3.new(0.4, 0.7, 48), Vector3.new(BELT_X - 4.7, Y + 2.2, -24), GOLD, Enum.Material.Metal)
	P(prodF, "BeltRailEF" .. fIdx, Vector3.new(0.4, 0.7, 48), Vector3.new(BELT_X + 4.7, Y + 2.2, -24), GOLD, Enum.Material.Metal)
	for i = 0, 11 do
		local slat = P(prodF, "BeltSlatF" .. fIdx, Vector3.new(7, 0.12, 0.6), Vector3.new(BELT_X, Y + 2.28, -46 + i * 4), STEEL, Enum.Material.Metal)
		slat.CanCollide = false
	end
	for j, z in ipairs({-40, -24}) do
		CURRENT_STAGE = (j == 1) and STAGE_BY_FLOOR[fIdx] or D2_STAGE[fIdx]
		P(prodF, "DropperUnitF" .. fIdx, Vector3.new(7, 4.5, 6), Vector3.new(-44, Y + 2.25, z), GUN2, Enum.Material.Metal)
		P(prodF, "DropperTopF" .. fIdx, Vector3.new(7.6, 0.5, 6.6), Vector3.new(-44, Y + 4.75, z), GOLD, Enum.Material.Metal)
		P(prodF, "FeedPipeF" .. fIdx, Vector3.new(7, 0.6, 1.2), Vector3.new(-36, Y + 4.4, z), STEEL, Enum.Material.Metal)
		P(prodF, "GantryPostWF" .. fIdx, Vector3.new(0.7, 6, 0.7), Vector3.new(BELT_X - 6.5, Y + 3, z), STEEL, Enum.Material.Metal)
		P(prodF, "GantryPostEF" .. fIdx, Vector3.new(0.7, 6, 0.7), Vector3.new(BELT_X + 6.5, Y + 3, z), STEEL, Enum.Material.Metal)
		P(prodF, "GantryBarF" .. fIdx, Vector3.new(13.7, 0.7, 0.7), Vector3.new(BELT_X, Y + 6.2, z), STEEL, Enum.Material.Metal)
		P(prodF, "NozzleF" .. fIdx, Vector3.new(1.8, 1.4, 1.8), Vector3.new(BELT_X, Y + 5.2, z), GUN2, Enum.Material.Metal)
		local light = ball(prodF, "DropperLight", 0.8, Vector3.new(BELT_X, Y + 6.9, z), RED, Enum.Material.Neon)
		light:SetAttribute("DropperKey", "F" .. fIdx .. "D" .. j)
		if j == 2 then buyPad("Btn_F" .. fIdx .. "D" .. j, Vector3.new(-34, Y + 0.25, z), "Dropper 2\n$" .. UPPER_PRICES[fIdx][j], D2_STAGE[fIdx]) end
	end
end
-- Speed upgrade pad on Floor 2, next to its belt
buyPad("Btn_upgrade", Vector3.new(-34, FLOORS[2].Y + 0.25, 0), "Belt Speed Lv1\n$450", 8)
-- The shared drop tube: glass shaft at the front end of every belt, gold rings at each floor
CURRENT_STAGE = 7
local tube = P(prodF, "DropTube", Vector3.new(5, 58, 5), Vector3.new(BELT_X, 31, 2), GLASS, Enum.Material.Glass, 0.5)
tube.CanCollide = false
for _, fl in ipairs(FLOORS) do
	P(prodF, "TubeRing", Vector3.new(6, 0.5, 6), Vector3.new(BELT_X, fl.Y + 2.5, 2), GOLD, Enum.Material.Metal)
end
P(prodF, "TubeRing", Vector3.new(6, 0.5, 6), Vector3.new(BELT_X, ROOF_Y + 1, 2), GOLD, Enum.Material.Metal)

-- ================= UPPER FLOOR CONTENT (walls only, centres open onto the atrium) =================
CURRENT_STAGE = 7
for i = 0, 3 do
	local plate = P(buildF, "F2Plate", Vector3.new(6.5, 0.25, 6.5), Vector3.new(-38 + i * 8, FLOORS[2].Y + 0.15, -50), STEEL, Enum.Material.Metal)
	plate.CanCollide = false
	local ring = P(buildF, "F2Ring", Vector3.new(7.1, 0.12, 7.1), Vector3.new(-38 + i * 8, FLOORS[2].Y + 0.32, -50), CYAN, Enum.Material.Neon, 0.3)
	ring.CanCollide = false
end
sign(buildF, "UpgradeBoard", Vector3.new(24, 3, 0.3), Vector3.new(-38, FLOORS[2].Y + 9, -57.6), "UPGRADES", CYAN)
CURRENT_STAGE = 10
for i = 0, 5 do
	local x = -40 + i * 16
	P(buildF, "GearNiche", Vector3.new(9, 10, 0.6), Vector3.new(x, FLOORS[3].Y + 6, -57.3), STEEL, Enum.Material.Metal)
	local hook = P(buildF, "GearHook", Vector3.new(1.1, 1.1, 1.1), Vector3.new(x, FLOORS[3].Y + 7.5, -56.7), GOLD, Enum.Material.Metal)
	hook.CanCollide = false
end
CURRENT_STAGE = 12
for i = 0, 3 do
	local x = -36 + i * 24
	P(buildF, "SuitPedestal", Vector3.new(6, 1.2, 6), Vector3.new(x, FLOORS[4].Y + 0.6, -50), STEEL, Enum.Material.Metal)
	local case = P(buildF, "SuitCase", Vector3.new(7, 10, 7), Vector3.new(x, FLOORS[4].Y + 6.4, -50), GLASS, Enum.Material.Glass, 0.6)
	case.CanCollide = false
end

-- ================= ROOF =================
CURRENT_STAGE = 15
P(buildF, "RebirthPadBase", Vector3.new(16, 0.8, 16), Vector3.new(-37.5, ROOF_Y + 0.4, -20), GUN2, Enum.Material.Metal)
P(buildF, "RebirthPad", Vector3.new(13, 0.35, 13), Vector3.new(-37.5, ROOF_Y + 1.05, -20), GOLD, Enum.Material.Metal)
CURRENT_STAGE = 14
for _, x in ipairs({-38, 30}) do
	P(buildF, "VentStack", Vector3.new(5, 9, 5), Vector3.new(x, ROOF_Y + 4.5, -48), STEEL, Enum.Material.Metal)
	P(buildF, "VentCap", Vector3.new(6.5, 0.7, 6.5), Vector3.new(x, ROOF_Y + 9.4, -48), GUN2, Enum.Material.Metal)
end

-- ================= PRODUCTION LOOP (the working conveyor — no visual flicker in here) =================

	-- V8 origin shift: everything above is built around (0,0,-20).
	-- If the caller asked for another origin, shift every part by
	-- the difference (all parts are Anchored; Guis are children of
	-- parts and ride along). Writing Position preserves each part's
	-- rotation, so CFrame-posed parts (button discs) shift cleanly.
	origin = origin or Vector3.new(0, 0, -20)
	local shift = origin - Vector3.new(0, 0, -20)
	if shift.Magnitude > 0 then
		for _, d in ipairs(plot:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Position = d.Position + shift
			end
		end
	end

	model.PrimaryPart = baseF:FindFirstChild("GroundFloor") -- V9: the ground floor is the base's root part now
	return model
end

return PlotBuilder
