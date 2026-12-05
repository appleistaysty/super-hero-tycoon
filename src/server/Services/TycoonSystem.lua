-- TycoonSystem (ModuleScript) — ServerScriptService > Services > TycoonSystem
-- The full V7 chain system: hide/reveal stages, one button at a time,
-- working belts on all floors, drop tube, cash, upgrades, rebirth.
-- Call TycoonSystem.start(plotFolder) once, after PlotBuilder.build.

local TycoonSystem = {}

function TycoonSystem.start(root)
local RunService = game:GetService("RunService")
local prod = root:WaitForChild("Production")
local buttons = root:WaitForChild("Buttons")
local build = root:WaitForChild("Build")
local label = prod:WaitForChild("DisplayScreen"):WaitForChild("SurfaceGui"):WaitForChild("AmountLabel")

-- ===== The chain: ONE button at a time, in this order. Buying stage N reveals
-- stage N's parts and makes stage N+1's button appear. =====
local STAGES = {
	{pad = "Btn_collector", price = 0},
	{pad = "Btn_dropper1", price = 0, dropper = "D1"},
	{pad = "Btn_dropper2", price = 50, dropper = "D2"},
	{pad = "Btn_dropper3", price = 120, dropper = "D3"},
	{pad = "Btn_walls", price = 200},
	{pad = "Btn_laserdoor", price = 350},
	{pad = "Btn_floor2", price = 600, dropper = "F2D1"},
	{pad = "Btn_upgrade", price = 450, special = "upgrade"},
	{pad = "Btn_F2D2", price = 800, dropper = "F2D2"},
	{pad = "Btn_floor3", price = 1500, dropper = "F3D1"},
	{pad = "Btn_F3D2", price = 2000, dropper = "F3D2"},
	{pad = "Btn_floor4", price = 3000, dropper = "F4D1"},
	{pad = "Btn_F4D2", price = 4000, dropper = "F4D2"},
	{pad = "Btn_roof", price = 4500},
	{pad = "Btn_rebirth", price = 5000, special = "rebirthUnlock"},
}
local nextStage = 1
local rebirthUnlocked = false

-- ===== Hide / reveal system (parts carry Stage / ButtonStage attributes) =====
local hidden = {}
local function hidePart(part)
	if hidden[part] then return end
	local info = {t = part.Transparency, c = part.CanCollide, extras = {}}
	for _, ch in ipairs(part:GetChildren()) do
		if ch:IsA("PointLight") or ch:IsA("SurfaceLight") or ch:IsA("SpotLight") or ch:IsA("SurfaceGui") or ch:IsA("BillboardGui") then
			table.insert(info.extras, {obj = ch, on = ch.Enabled})
			ch.Enabled = false
		end
	end
	hidden[part] = info
	part.Transparency = 1
	part.CanCollide = false
end
local function revealPart(part)
	local info = hidden[part]
	if not info then return end
	hidden[part] = nil
	part.Transparency = info.t
	part.CanCollide = info.c
	for _, e in ipairs(info.extras) do e.obj.Enabled = e.on end
end
for _, d in ipairs(root:GetDescendants()) do
	if d:IsA("BasePart") then
		local bs = d:GetAttribute("ButtonStage")
		local st = d:GetAttribute("Stage") or 0
		if bs then
			if bs > 1 then hidePart(d) end
		elseif st > 0 then
			hidePart(d)
		end
	end
end
local function revealStage(k)
	for part in pairs(hidden) do
		if part:GetAttribute("Stage") == k then
			revealPart(part)
		end
	end
end
local function revealButton(k)
	for part in pairs(hidden) do
		if part:GetAttribute("ButtonStage") == k then
			revealPart(part)
		end
	end
end
local function hideButton(padName)
	for _, n in ipairs({padName, padName .. "Base", padName .. "Ring"}) do
		local p = buttons:FindFirstChild(n)
		if p then
			p.Transparency = 1
			p.CanCollide = false
			for _, ch in ipairs(p:GetChildren()) do
				if ch:IsA("BillboardGui") or ch:IsA("SurfaceGui") then ch.Enabled = false end
			end
		end
	end
end

-- ===== Economy + production state =====
local cash = 0
local mult = 1.0
local rebirths = 0
local beltSpeed = 8
local spawnWait = 2.0
local FLOOR_Y = {[1] = 1.4, [2] = 16.4, [3] = 31.4, [4] = 46.4}
-- V8/V9: PlotBuilder can shift the whole base away from its build
-- origin (0,0,-20) — Plot1 now sits at (0,-0.88,-240). Derive the
-- plot's offset from the ground floor's real position so product
-- spawning and the drop-tube threshold track the belts wherever
-- the base sits. (V9: the derivation used the foundation slab
-- until the slab was deleted; the ground floor — build position
-- (0, 1.2, -20) — is the reference part now. OFF_Y matters as of
-- V9: FLOOR_Y/PRODUCT_Y are absolute build heights, and the base
-- dropped 0.88 when the slab came out, so product spawn height
-- and the drop floor must drop with it.)
local groundFloor = root:WaitForChild("Base"):WaitForChild("GroundFloor")
local OFF_X = groundFloor.Position.X
local OFF_Z = groundFloor.Position.Z + 20
local OFF_Y = groundFloor.Position.Y - 1.2
local BELT_X = -25 + OFF_X
local PRODUCT_Y = {}
for f, y in pairs(FLOOR_Y) do PRODUCT_Y[f] = y + 2.5 + OFF_Y end

local DROPPERS = {
	{key = "D1", floor = 1, z = -40, value = 10, active = false},
	{key = "D2", floor = 1, z = -24, value = 10, active = false},
	{key = "D3", floor = 1, z = -8, value = 10, active = false},
	{key = "F2D1", floor = 2, z = -40, value = 25, active = false},
	{key = "F2D2", floor = 2, z = -24, value = 25, active = false},
	{key = "F3D1", floor = 3, z = -40, value = 50, active = false},
	{key = "F3D2", floor = 3, z = -24, value = 50, active = false},
	{key = "F4D1", floor = 4, z = -40, value = 100, active = false},
	{key = "F4D2", floor = 4, z = -24, value = 100, active = false},
}
local byKey = {}
for _, d in ipairs(DROPPERS) do byKey[d.key] = d end
local COLORS = {[1] = Color3.fromRGB(120, 210, 255), [2] = Color3.fromRGB(120, 255, 160), [3] = Color3.fromRGB(230, 140, 255), [4] = Color3.fromRGB(255, 205, 110)}
local GREEN = Color3.fromRGB(70, 220, 130)

local lights = {}
for _, d in ipairs(prod:GetDescendants()) do
	if d.Name == "DropperLight" then
		local k = d:GetAttribute("DropperKey")
		if k then lights[k] = d
		elseif d:GetAttribute("DropperIdx") then lights["D" .. d:GetAttribute("DropperIdx")] = d end
	end
end

local liveFolder = Instance.new("Folder", prod)
liveFolder.Name = "LiveProduct"
local live = {}

local function updateLabel()
	label.Text = "$" .. cash .. ((mult > 1) and ("  x" .. mult) or "")
end
updateLabel()

local function setPadText(padName, text)
	local pad = buttons:FindFirstChild(padName)
	if not pad then return end
	local gui = pad:FindFirstChildOfClass("BillboardGui") or pad:FindFirstChildOfClass("SurfaceGui")
	if gui and gui:FindFirstChild("TextLabel") then gui.TextLabel.Text = text end
end

local function activateDropper(key)
	local d = byKey[key]
	if not d then return end
	d.active = true
	if lights[key] then lights[key].Color = GREEN end
end

-- ===== Chain purchases =====
local busy = {}
local function wireStage(idx)
	local st = STAGES[idx]
	local pad = buttons:WaitForChild(st.pad, 10)
	if not pad then return end
	pad.Touched:Connect(function(hit)
		if busy[idx] or nextStage ~= idx then return end
		local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		busy[idx] = true
		if cash < st.price then
			setPadText(st.pad, "Need $" .. st.price)
		else
			cash = cash - st.price
			updateLabel()
			revealStage(idx)
			if st.dropper then activateDropper(st.dropper) end
			if st.special == "upgrade" then
				beltSpeed = beltSpeed + 2
				spawnWait = math.max(0.8, spawnWait * 0.85)
			elseif st.special == "rebirthUnlock" then
				rebirthUnlocked = true
			end
			hideButton(st.pad)
			nextStage = idx + 1
			if STAGES[nextStage] then revealButton(nextStage) end
		end
		task.wait(0.6)
		busy[idx] = false
	end)
end
for i = 1, #STAGES do wireStage(i) end

-- ===== Rebirth (roof pad, repeatable once unlocked) =====
local roofPad = build:WaitForChild("RebirthPad", 10)
if roofPad then
	local roofBusy = false
	roofPad.Touched:Connect(function(hit)
		if roofBusy or not rebirthUnlocked then return end
		local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		roofBusy = true
		if cash >= 5000 then
			cash = 0
			rebirths = rebirths + 1
			mult = 1 + rebirths * 0.5
			updateLabel()
		end
		task.wait(0.6)
		roofBusy = false
	end)
end

-- ===== Production: spawn -> ride the floor belt -> fall down the shared tube -> cash =====
local function spawnProduct(d)
	if #live >= 60 then return end
	local p = Instance.new("Part")
	p.Name = "Product"
	p.Size = Vector3.new(1.3, 1.3, 1.3)
	p.Position = Vector3.new(BELT_X, PRODUCT_Y[d.floor], d.z + OFF_Z)
	p.Color = COLORS[d.floor]
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.Parent = liveFolder
	table.insert(live, {part = p, value = d.value, falling = false})
end

RunService.Heartbeat:Connect(function(dt)
	for i = #live, 1, -1 do
		local item = live[i]
		local p = item.part
		if not item.falling then
			p.Position = p.Position + Vector3.new(0, 0, beltSpeed * dt)
			if p.Position.Z >= 2 + OFF_Z then
				item.falling = true
				p.Position = Vector3.new(BELT_X, p.Position.Y, 2 + OFF_Z)
			end
		else
			p.Position = p.Position - Vector3.new(0, 26 * dt, 0)
			if p.Position.Y <= PRODUCT_Y[1] then
				p:Destroy()
				table.remove(live, i)
				cash = cash + math.floor(item.value * mult)
				updateLabel()
			end
		end
	end
end)

-- Spawn loop runs on its own thread: start() MUST return, or Main never
-- reaches the lines after TycoonSystem.start (that is what starved the world build).
task.spawn(function()
	while true do
		for _, d in ipairs(DROPPERS) do
			if d.active then spawnProduct(d) end
		end
		task.wait(spawnWait)
	end
end)
end

return TycoonSystem
