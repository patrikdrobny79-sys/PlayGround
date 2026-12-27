-- Place this Script in ServerScriptService as LastLightLighting.
-- Creates the quarantine lighting/world, survival state, scavenging, and server-authoritative zombies/combat.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Quarantine-night look
Lighting.ClockTime = 1.5
Lighting.Brightness = 1.2
Lighting.GlobalShadows = true
Lighting.ExposureCompensation = -0.3
Lighting.Ambient = Color3.fromRGB(35, 48, 39)
Lighting.OutdoorAmbient = Color3.fromRGB(48, 60, 49)
Lighting.EnvironmentDiffuseScale = 0.35
Lighting.EnvironmentSpecularScale = 0.4
Lighting.FogColor = Color3.fromRGB(24, 35, 28)
Lighting.FogStart = 30
Lighting.FogEnd = 220

local atmosphere = Lighting:FindFirstChild("LastLightAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "LastLightAtmosphere"
atmosphere.Density = 0.38
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(120, 145, 120)
atmosphere.Decay = Color3.fromRGB(35, 48, 38)
atmosphere.Glare = 0.1
atmosphere.Haze = 2
atmosphere.Parent = Lighting

local color = Lighting:FindFirstChild("LastLightColor") or Instance.new("ColorCorrectionEffect")
color.Name = "LastLightColor"
color.Brightness = -0.08
color.Contrast = 0.25
color.Saturation = -0.35
color.TintColor = Color3.fromRGB(185, 215, 180)
color.Parent = Lighting

local bloom = Lighting:FindFirstChild("LastLightBloom") or Instance.new("BloomEffect")
bloom.Name = "LastLightBloom"
bloom.Intensity = 0.2
bloom.Size = 24
bloom.Threshold = 1.5
bloom.Parent = Lighting

local remotes = ReplicatedStorage:FindFirstChild("LastLightRemotes") or Instance.new("Folder")
remotes.Name = "LastLightRemotes"
remotes.Parent = ReplicatedStorage
local function remote(name)
	local event = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = remotes
	return event
end
local fireRemote = remote("Fire")
local reloadRemote = remote("Reload")

local world = workspace:FindFirstChild("LastLightWorld") or Instance.new("Folder")
world.Name = "LastLightWorld"
world.Parent = workspace
local lootFolder = world:FindFirstChild("Scavenge") or Instance.new("Folder")
lootFolder.Name = "Scavenge"
lootFolder.Parent = world
local zombieFolder = world:FindFirstChild("Infected") or Instance.new("Folder")
zombieFolder.Name = "Infected"
zombieFolder.Parent = world

local function part(parent, name, size, position, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.Concrete
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Small authored map; leave the default Baseplate out of the experience.
if not world:FindFirstChild("Ground") then
	part(world, "Ground", Vector3.new(520, 2, 520), Vector3.new(0, -1, 0), Color3.fromRGB(43, 56, 45), Enum.Material.Asphalt)
	part(world, "Evacuation Road", Vector3.new(520, 0.15, 30), Vector3.new(0, 0.08, 0), Color3.fromRGB(35, 40, 36), Enum.Material.Asphalt)
	for x = -240, 240, 40 do
		part(world, "Road Marking", Vector3.new(16, 0.2, 0.45), Vector3.new(x, 0.18, 0), Color3.fromRGB(168, 169, 133), Enum.Material.Concrete)
	end
	for _, data in ipairs({
		{Vector3.new(54, 24, 44), Vector3.new(-120, 12, -105), "MOTEL"},
		{Vector3.new(48, 20, 42), Vector3.new(95, 10, -130), "PHARMACY"},
		{Vector3.new(60, 28, 44), Vector3.new(155, 14, 95), "DEPOT"},
		{Vector3.new(58, 22, 48), Vector3.new(-145, 11, 130), "SAFEHOUSE"},
	}) do
		local building = part(world, data[3], data[1], data[2], Color3.fromRGB(62, 72, 61), Enum.Material.Concrete)
		building:SetAttribute("Building", true)
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SurvivorSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 1, 0)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Color3.fromRGB(166, 194, 102)
	spawn.Material = Enum.Material.Neon
	spawn.Parent = world
end

local rng = Random.new()
local function createLoot(kind, position)
	local isWood = kind == "WOOD"
	local loot = part(lootFolder, isWood and "Salvage Timber" or "Supply Crate", Vector3.new(4, 3, 4), position, isWood and Color3.fromRGB(112, 80, 48) or Color3.fromRGB(76, 105, 62), Enum.Material.Wood)
	loot.CanCollide = false
	loot:SetAttribute("LootKind", kind)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = isWood and "Collect wood" or "Scavenge supplies"
	prompt.ObjectText = isWood and "Salvaged timber" or "Field ration / water"
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = loot
	prompt.Triggered:Connect(function(player)
		if not loot.Parent or player:GetAttribute("RunEnded") then return end
		if isWood then
			player:SetAttribute("Wood", (player:GetAttribute("Wood") or 0) + rng:NextInteger(2, 5))
		else
			if rng:NextNumber() < 0.5 then
				player:SetAttribute("FoodFound", (player:GetAttribute("FoodFound") or 0) + 1)
				player:SetAttribute("Hunger", math.min(100, (player:GetAttribute("Hunger") or 100) + 38))
			else
				player:SetAttribute("WaterFound", (player:GetAttribute("WaterFound") or 0) + 1)
				player:SetAttribute("Thirst", math.min(100, (player:GetAttribute("Thirst") or 100) + 42))
			end
		end
		loot:Destroy()
	end)
end

if #lootFolder:GetChildren() == 0 then
	for i = 1, 18 do
		local x, z = rng:NextInteger(-225, 225), rng:NextInteger(-220, 220)
		createLoot("SUPPLY", Vector3.new(x, 2, z))
	end
	for i = 1, 14 do
		local x, z = rng:NextInteger(-225, 225), rng:NextInteger(-220, 220)
		createLoot("WOOD", Vector3.new(x, 2, z))
	end
end

local function setupPlayer(player)
	player:SetAttribute("Hunger", 100)
	player:SetAttribute("Thirst", 100)
	player:SetAttribute("Wood", 0)
	player:SetAttribute("FoodFound", 0)
	player:SetAttribute("WaterFound", 0)
	player:SetAttribute("Ammo", 12)
	player:SetAttribute("AmmoMax", 12)
	player:SetAttribute("ReserveAmmo", 48)
	player:SetAttribute("WeaponName", "FIELD PISTOL")
	player:SetAttribute("Kills", 0)
	player:SetAttribute("SurvivalTime", 120)
	player:SetAttribute("RunEnded", false)
	player:SetAttribute("Reloading", false)
	player:SetAttribute("LastLightMessage", "")
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then humanoid.MaxHealth = 100; humanoid.Health = 100 end
	end)
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do setupPlayer(player) end

local lastShot, lastReload = {}, {}
fireRemote.OnServerEvent:Connect(function(player, direction)
	if typeof(direction) ~= "Vector3" or direction.Magnitude < 0.8 or player:GetAttribute("RunEnded") or player:GetAttribute("Reloading") then return end
	local now = os.clock()
	if now - (lastShot[player] or 0) < 0.22 then return end
	lastShot[player] = now
	local ammo = player:GetAttribute("Ammo") or 0
	if ammo <= 0 then player:SetAttribute("LastLightMessage", "EMPTY · PRESS R TO RELOAD"); return end
	player:SetAttribute("Ammo", ammo - 1)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	local result = workspace:Raycast(head.Position, direction.Unit * 260, params)
	if not result then return end
	local model = result.Instance:FindFirstAncestorOfClass("Model")
	if model and model:GetAttribute("LastLightZombie") then
		local hp = (model:GetAttribute("ZombieHealth") or 1) - 1
		model:SetAttribute("ZombieHealth", hp)
		if hp <= 0 then
			player:SetAttribute("Kills", (player:GetAttribute("Kills") or 0) + 1)
			model:Destroy()
		end
	end
end)

reloadRemote.OnServerEvent:Connect(function(player)
	if player:GetAttribute("RunEnded") or player:GetAttribute("Reloading") or (player:GetAttribute("Ammo") or 0) >= 12 then return end
	if os.clock() - (lastReload[player] or 0) < 1.4 then return end
	lastReload[player] = os.clock()
	player:SetAttribute("Reloading", true)
	player:SetAttribute("LastLightMessage", "RELOADING")
	task.delay(1.05, function()
		if player.Parent then
			player:SetAttribute("Ammo", 12)
			player:SetAttribute("Reloading", false)
		end
	end)
end)

local function spawnZombie()
	local zombie = Instance.new("Model")
	zombie.Name = "Infected"
	zombie:SetAttribute("LastLightZombie", true)
	zombie:SetAttribute("ZombieHealth", 3)
	local body = part(zombie, "Body", Vector3.new(3.2, 4.2, 1.8), Vector3.new(0, 3, 0), Color3.fromRGB(103, 121, 91), Enum.Material.Slate)
	body.CanCollide = false
	local head = part(zombie, "Head", Vector3.new(2.2, 2.2, 2.2), Vector3.new(0, 6, 0), Color3.fromRGB(130, 143, 104), Enum.Material.Slate)
	head.Shape = Enum.PartType.Ball
	head.CanCollide = false
	local eye = part(zombie, "EyeGlow", Vector3.new(0.35, 0.35, 0.2), Vector3.new(0.45, 6.15, -1.05), Color3.fromRGB(218, 76, 54), Enum.Material.Neon)
	eye.CanCollide = false
	local eye2 = eye:Clone(); eye2.Position = Vector3.new(-0.45, 6.15, -1.05); eye2.Parent = zombie
	zombie.PrimaryPart = body
	zombie:PivotTo(CFrame.new(rng:NextInteger(-230, 230), 0, rng:NextInteger(-230, 230)))
	zombie.Parent = zombieFolder
end

local elapsed, spawnClock = 0, 2
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	spawnClock -= dt
	if spawnClock <= 0 and #zombieFolder:GetChildren() < 12 then
		spawnZombie()
		spawnClock = 4.5
	end
	for _, zombie in ipairs(zombieFolder:GetChildren()) do
		local root = zombie.PrimaryPart
		if root then
			local target, nearest = nil, math.huge
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local hrp = character and character:FindFirstChild("HumanoidRootPart")
				if humanoid and hrp and humanoid.Health > 0 and not player:GetAttribute("RunEnded") then
					local d = (hrp.Position - root.Position).Magnitude
					if d < nearest then target, nearest = player, d end
				end
			end
			if target and target.Character then
				local hrp = target.Character:FindFirstChild("HumanoidRootPart")
				local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
				if hrp and humanoid then
					local delta = hrp.Position - root.Position
					if nearest > 4 then
						local step = Vector3.new(delta.X, 0, delta.Z).Unit * math.min(7 * dt, math.max(0, nearest - 3))
						local nextPos = root.Position + step
						zombie:PivotTo(CFrame.lookAt(nextPos, Vector3.new(hrp.Position.X, nextPos.Y, hrp.Position.Z)))
					end
					local lastAttack = zombie:GetAttribute("LastAttack") or 0
					if nearest < 5 and os.clock() - lastAttack > 1.1 then
						zombie:SetAttribute("LastAttack", os.clock())
						humanoid:TakeDamage(9)
					end
				end
			end
		end
	end

	if elapsed >= 1 then
		elapsed -= 1
		for _, player in ipairs(Players:GetPlayers()) do
			if not player:GetAttribute("RunEnded") then
				local hunger = math.max(0, (player:GetAttribute("Hunger") or 100) - 0.18)
				local thirst = math.max(0, (player:GetAttribute("Thirst") or 100) - 0.34)
				player:SetAttribute("Hunger", hunger)
				player:SetAttribute("Thirst", thirst)
				local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if humanoid and (hunger <= 0 or thirst <= 0) then humanoid:TakeDamage(3) end
				local timeLeft = math.max(0, (player:GetAttribute("SurvivalTime") or 120) - 1)
				player:SetAttribute("SurvivalTime", timeLeft)
				if timeLeft <= 0 then
					player:SetAttribute("RunEnded", true)
					player:SetAttribute("LastLightMessage", "EXTRACTION CONFIRMED · YOU SURVIVED")
				end
			end
		end
	end
end)
