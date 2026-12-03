-- WorldSystem (ModuleScript) — ServerScriptService > Services > WorldSystem
-- Everything in Hero Bay that MOVES or reacts:
--   · Golden-hour lighting polish (atmosphere / sun rays / bloom, only if missing)
--   · leaderstats "Stars" for every player
--   · Collectible stars: spin + bob, touch to collect, respawn after 8 seconds
--   · Bounce pads (attribute BouncePower), speed pads (attribute SpeedBoost)
--   · The parkour treasure chest: +15 stars, once per player, lid swings open
-- WorldBuilder builds the parts and stamps the attributes; this system reads them.
-- Prototype note: DataService will own leaderstats later — this is the playable stand-in.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local WorldSystem = {}

-- ===== Lighting: late-afternoon gold, matching the navy/gold world =====
local function polishLighting()
	Lighting.ClockTime = 17.3
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmo = Instance.new("Atmosphere", Lighting)
		atmo.Density = 0.28
		atmo.Color = Color3.fromRGB(242, 228, 198)
		atmo.Decay = Color3.fromRGB(27, 32, 46)
	end
	if not Lighting:FindFirstChildOfClass("SunRaysEffect") then
		local rays = Instance.new("SunRaysEffect", Lighting)
		rays.Intensity = 0.08
	end
	if not Lighting:FindFirstChildOfClass("BloomEffect") then
		local bloom = Instance.new("BloomEffect", Lighting)
		bloom.Intensity = 0.25
		bloom.Size = 24
		bloom.Threshold = 1.2
	end
end

-- ===== leaderstats =====
local function giveLeaderstats(player)
	if player:FindFirstChild("leaderstats") then return end
	local stats = Instance.new("Folder", player)
	stats.Name = "leaderstats"
	local stars = Instance.new("IntValue", stats)
	stars.Name = "Stars"
	stars.Value = 0
end

local function starsValue(player)
	local stats = player and player:FindFirstChild("leaderstats")
	return stats and stats:FindFirstChild("Stars")
end

-- Resolve the player behind a touched part, or nil (scenery, NPCs, debris).
local function playerFromHit(hit)
	local character = hit and hit.Parent
	if not character then return nil, nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return nil, nil end
	return Players:GetPlayerFromCharacter(character), character
end

function WorldSystem.start()
	polishLighting()

	Players.PlayerAdded:Connect(giveLeaderstats)
	for _, player in ipairs(Players:GetPlayers()) do
		giveLeaderstats(player)
	end

	local world = game:GetService("Workspace"):WaitForChild("World")

	-- ===== Stars =====
	local starEntries = {}
	for _, obj in ipairs(world:GetDescendants()) do
		if obj:IsA("Model") and obj.Name == "Star" and obj.PrimaryPart then
			local core = obj.PrimaryPart
			local entry = {
				model = obj,
				basePos = core.Position,
				phase = (core:GetAttribute("StarId") or 1) * 1.37,
				available = true,
				parts = {},
			}
			for _, part in ipairs(obj:GetDescendants()) do
				if part:IsA("BasePart") then
					table.insert(entry.parts, {part = part, transparency = part.Transparency})
				end
			end
			table.insert(starEntries, entry)

			core.Touched:Connect(function(hit)
				if not entry.available then return end
				local player = playerFromHit(hit)
				local value = player and starsValue(player)
				if not value then return end
				entry.available = false
				value.Value = value.Value + 1
				for _, rec in ipairs(entry.parts) do
					rec.part.Transparency = 1
				end
				task.spawn(function()
					task.wait(8)
					for _, rec in ipairs(entry.parts) do
						rec.part.Transparency = rec.transparency
					end
					entry.available = true
				end)
			end)
		end
	end

	-- Spin + bob, one heartbeat for every star (cheap: 15 models)
	RunService.Heartbeat:Connect(function()
		local t = os.clock()
		for _, entry in ipairs(starEntries) do
			if entry.available then
				local bob = math.sin(t * 2 + entry.phase) * 0.4
				local pos = entry.basePos + Vector3.new(0, bob, 0)
				entry.model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, t * 1.6 + entry.phase, 0))
			end
		end
	end)

	-- ===== Bounce + speed pads (anything in the world carrying the attributes) =====
	for _, obj in ipairs(world:GetDescendants()) do
		if obj:IsA("BasePart") and obj:GetAttribute("BouncePower") then
			local power = obj:GetAttribute("BouncePower")
			local cooling = false
			obj.Touched:Connect(function(hit)
				if cooling then return end
				local _, character = playerFromHit(hit)
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if not root then return end
				cooling = true
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(v.X, power, v.Z)
				task.delay(0.4, function() cooling = false end)
			end)
		end
		if obj:IsA("BasePart") and obj:GetAttribute("SpeedBoost") then
			local tokens = {}
			obj.Touched:Connect(function(hit)
				local player, character = playerFromHit(hit)
				if not player then return end
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local token = (tokens[player] or 0) + 1
				tokens[player] = token
				humanoid.WalkSpeed = 32
				task.delay(5, function()
					if tokens[player] == token and humanoid.Parent then
						humanoid.WalkSpeed = 16
					end
				end)
			end)
		end
	end

	-- ===== Treasure chest =====
	local lid, chestPad
	for _, obj in ipairs(world:GetDescendants()) do
		if obj:IsA("BasePart") and obj:GetAttribute("ChestLid") then
			lid = obj
		end
		if obj:IsA("BasePart") and obj:GetAttribute("Chest") then
			chestPad = obj
		end
	end
	if chestPad then
		local openedBy = {}
		local lidOpened = false
		chestPad.Touched:Connect(function(hit)
			local player = playerFromHit(hit)
			if not player or openedBy[player.UserId] then return end
			local value = starsValue(player)
			if not value then return end
			openedBy[player.UserId] = true
			value.Value = value.Value + 15
			if lid and not lidOpened then
				lidOpened = true
				lid.CFrame = lid.CFrame * CFrame.Angles(math.rad(-70), 0, 0)
			end
			local original = chestPad.Color
			chestPad.Color = Color3.fromRGB(90, 220, 120)
			task.delay(1.2, function()
				chestPad.Color = original
			end)
		end)
	end

	print("[World] Hero Bay systems live: " .. #starEntries .. " stars spinning, pads and chest armed.")
end

return WorldSystem
