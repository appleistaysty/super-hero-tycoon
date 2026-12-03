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

PlotBuilder.build(plot1)
TycoonSystem.start(plot1)
WorldBuilder.build()
WorldSystem.start()
print("[Tycoon] Plot1 + Hero Bay built, all systems started. Press Play and start buying.")
