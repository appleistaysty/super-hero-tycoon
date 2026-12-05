-- Main (server boot)
-- Builds Building 1 (the live tycoon base) and the Hero Bay world,
-- puts a finished hero house on Buildings 2-4, then starts the
-- systems.

local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotBuilder = require(ServerScriptService.Classes.PlotBuilder)
local BuildingBuilder = require(ServerScriptService.Classes.BuildingBuilder)
local TycoonSystem = require(ServerScriptService.Services.TycoonSystem)
local WorldBuilder = require(ServerScriptService.Classes.WorldBuilder)
local WorldSystem = require(ServerScriptService.Services.WorldSystem)

local buildings = Workspace:FindFirstChild("Buildings") or Instance.new("Folder", Workspace)
buildings.Name = "Buildings"
local building1 = buildings:FindFirstChild("Building 1") or Instance.new("Folder", buildings)
building1.Name = "Building 1"

-- If the base was baked into the place file (built once in edit mode so it
-- can be SEEN and edited in Studio), don't build a second copy on top of
-- it. PlotBuilder names the model "Building". A bake is only kept if its
-- ground floor sits at (0, 0.32, -240): a pre-V8 bake sits at the OLD
-- position (z -20), and a V8 bake floats 0.88 too high (V9 removed the
-- foundation slab and dropped the base onto the lawn). A bake still
-- carrying the LEGACY model name "HeroTycoonBaseV6" is stale by
-- definition. Either way: clear the folder's children and rebuild.
local existingBase = building1:FindFirstChild("Building")
if existingBase then
	local groundFloor = building1:FindFirstChild("GroundFloor", true)
	if not groundFloor
		or math.abs(groundFloor.Position.Z - (-240)) > 2
		or math.abs(groundFloor.Position.Y - 0.32) > 0.1 then
		for _, child in ipairs(building1:GetChildren()) do
			child:Destroy()
		end
		existingBase = nil
	end
elseif building1:FindFirstChild("HeroTycoonBaseV6") then
	for _, child in ipairs(building1:GetChildren()) do
		child:Destroy()
	end
end
if not existingBase then
	-- North plot point (z -240), dropped 0.88: with the foundation
	-- slab gone, the base's ground floor (build bottom y 1.0) lands
	-- exactly on the HERO 1 lawn top (y 0.12).
	PlotBuilder.build(building1, Vector3.new(0, -0.88, -240))
end
TycoonSystem.start(building1)
WorldBuilder.build() -- no-ops if Workspace.World already exists (baked-in world)

-- Finished hero houses on the other three plots (visual models —
-- Building 1 is the only live tycoon for now). Bake-friendly and
-- add-only: a folder that already has a House is left exactly as
-- it is (BuildingBuilder guards the same way inside build()).
local HOUSES = {
	{ folder = "Building 2", cx = 230, cz = -10, accent = Color3.fromRGB(70, 200, 255), name = "HERO 2" },
	{ folder = "Building 3", cx = -230, cz = -10, accent = Color3.fromRGB(143, 199, 162), name = "HERO 3" },
	{ folder = "Building 4", cx = 0, cz = 220, accent = Color3.fromRGB(227, 145, 159), name = "HERO 4" },
}
for _, h in ipairs(HOUSES) do
	local f = buildings:FindFirstChild(h.folder) or Instance.new("Folder", buildings)
	f.Name = h.folder
	if not f:FindFirstChild("House") then
		BuildingBuilder.build(f, h.cx, h.cz, h.accent, h.name)
	end
end

WorldSystem.start()
print("[Tycoon] Building 1 + Hero Bay + houses built, all systems started. Press Play and start buying.")
