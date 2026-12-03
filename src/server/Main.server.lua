-- Main.server.lua
-- Boot only. Starts the services in order and does nothing else.
-- If a service needs setup, it happens here — never inside another service.

local Services = script.Parent:WaitForChild("Services")

local DataService = require(Services:WaitForChild("DataService"))
local PlotService = require(Services:WaitForChild("PlotService"))
local EconomyService = require(Services:WaitForChild("EconomyService"))
local ProductionService = require(Services:WaitForChild("ProductionService"))

DataService:Init()
PlotService:Init()
EconomyService:Init()
ProductionService:Init()

print("[Tycoon] server booted")
