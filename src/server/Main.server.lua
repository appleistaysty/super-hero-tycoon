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
if not plot1:FindFirstChild("HeroTycoonBase") then
	PlotBuilder.build(plot1)
end
TycoonSystem.start(plot1)
WorldBuilder.build() -- no-ops if Workspace.World already exists (baked-in world)
WorldSystem.start()
print("[Tycoon] Plot1 + Hero Bay built, all systems started. Press Play and start buying.")
