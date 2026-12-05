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
-- sits at the OLD position (z -20) — clear it and rebuild at the north plot.
local existingBase = plot1:FindFirstChild("HeroTycoonBaseV6")
if existingBase then
	local slab = plot1:FindFirstChild("FoundationSlab", true)
	if not slab or math.abs(slab.Position.Z - (-240)) > 2 then
		for _, child in ipairs(plot1:GetChildren()) do
			child:Destroy()
		end
		existingBase = nil
	end
end
if not existingBase then
	PlotBuilder.build(plot1, Vector3.new(0, 0, -240)) -- V8: Plot1 at the north plot point, matching WorldBuilder's HERO 1 marking
end
TycoonSystem.start(plot1)
WorldBuilder.build() -- no-ops if Workspace.World already exists (baked-in world)
WorldSystem.start()
print("[Tycoon] Plot1 + Hero Bay built, all systems started. Press Play and start buying.")
