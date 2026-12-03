-- Main (server boot) — replaces the stub Main.server.lua
-- Builds Plot1, then starts the tycoon system on it.

local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotBuilder = require(ServerScriptService.Classes.PlotBuilder)
local TycoonSystem = require(ServerScriptService.Services.TycoonSystem)

local plots = Workspace:FindFirstChild("Plots") or Instance.new("Folder", Workspace)
plots.Name = "Plots"
local plot1 = plots:FindFirstChild("Plot1") or Instance.new("Folder", plots)
plot1.Name = "Plot1"

PlotBuilder.build(plot1)
TycoonSystem.start(plot1)
print("[Tycoon] Plot1 built and system started — plate + Collector button only. Press Play and start buying.")
