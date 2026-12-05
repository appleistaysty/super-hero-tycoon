-- Main (server boot) — replaces the stub Main.server.lua
-- Builds Plot1 and the Hero Bay world, then starts their systems.

local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotBuilder = require(ServerScriptService.Classes.PlotBuilder)
local TycoonSystem = require(ServerScriptService.Services.TycoonSystem)
local WorldBuilder = require(ServerScriptService.Classes.WorldBuilder)
local WorldSystem = require(ServerScriptService.Services.WorldSystem)

local plots = Workspace:FindFirstChild("Plots") or Instance.new("Folder", Workspace)
plots.Name = "Plots"
local plot1 = plots:FindFirstChild("Plot1") or Instance.new("Folder", plots)
plot1.Name = "Plot1"

-- If the base was baked into the place file (built once in edit mode so it can
-- be SEEN and edited in Studio), don't build a second copy on top of it.
-- The model is named "HeroTycoonBaseV6" by PlotBuilder. A bake from before V8
-- sits at the OLD position (z -20), and a V8 bake floats 0.88 too high (V9
-- removed the foundation slab and dropped the base onto the lawn) — either
-- way the ground floor won't be at (0, 0.32, -240): clear and rebuild.
local existingBase = plot1:FindFirstChild("HeroTycoonBaseV6")
if existingBase then
	local groundFloor = plot1:FindFirstChild("GroundFloor", true)
	if not groundFloor
		or math.abs(groundFloor.Position.Z - (-240)) > 2
		or math.abs(groundFloor.Position.Y - 0.32) > 0.1 then
		for _, child in ipairs(plot1:GetChildren()) do
			child:Destroy()
		end
		existingBase = nil
	end
end
if not existingBase then
	-- V9 origin: north plot point (z -240), dropped 0.88 — with the
	-- foundation slab deleted, the base's ground floor (build bottom
	-- y 1.0) lands exactly on the HERO 1 lawn top (y 0.12).
	PlotBuilder.build(plot1, Vector3.new(0, -0.88, -240))
end
TycoonSystem.start(plot1)
WorldBuilder.build() -- no-ops if Workspace.World already exists (baked-in world)
WorldSystem.start()
print("[Tycoon] Plot1 + Hero Bay built, all systems started. Press Play and start buying.")
