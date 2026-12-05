-- Main (server boot)
-- Builds Building 1 (the live tycoon base) and the Hero Bay world,
-- then starts the systems. (V13: the decorative hero houses on
-- Buildings 2-4 were removed on the owner's order — Building 1 is
-- the only building.)

local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotBuilder = require(ServerScriptService.Classes.PlotBuilder)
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

WorldSystem.start()
print("[Tycoon] Building 1 + Hero Bay built, all systems started. Press Play and start buying.")
