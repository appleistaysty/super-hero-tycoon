-- Main.client.lua
-- Client boot. Starts controllers; controllers never talk to each other
-- directly — they read shared config and listen to remotes.

local Controllers = script.Parent:WaitForChild("Controllers")

require(Controllers:WaitForChild("UIController")):Init()
require(Controllers:WaitForChild("SoundController")):Init()
require(Controllers:WaitForChild("EffectsController")):Init()

print("[Tycoon] client booted")
