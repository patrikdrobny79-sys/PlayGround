-- Place this LocalScript in StarterPlayer > StarterPlayerScripts as LastLightHUD.
-- Displays server-owned survival stats, ammo, kills, extraction time, and inventory.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("LastLightHUD")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "LastLightHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local GREEN = Color3.fromRGB(190, 225, 105)
local DARK = Color3.fromRGB(10, 19, 14)
local MUTED = Color3.fromRGB(135, 155, 140)
local WHITE = Color3.fromRGB(230, 238, 225)
local stats = {}

local function makeFrame(parent, name, size, pos)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = pos
	frame.BackgroundColor3 = DARK
	frame.BackgroundTransparency = 0.12
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(75, 100, 75)
	stroke.Transparency = 0.35
	stroke.Thickness = 1
	stroke.Parent = frame
	return frame
end

local function makeText(parent, name, text, size, pos, color, font)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = pos
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or WHITE
	label.TextSize = 14
	label.Font = font or Enum.Font.Code
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

-- Header
local title = makeText(gui, "Title", "LAST LIGHT", UDim2.fromOffset(190, 32), UDim2.new(0, 20, 0, 20), GREEN, Enum.Font.GothamBlack)
title.TextSize = 23
makeText(gui, "Sector", "QUARANTINE ZONE // SECTOR 09", UDim2.fromOffset(230, 18), UDim2.new(0, 21, 0, 50), MUTED).TextSize = 10

-- Vitals
local function makeStat(name, xScale, color)
	local card = makeFrame(gui, name, UDim2.new(0.19, 0, 0, 58), UDim2.new(xScale, 0, 0, 20))
	local label = makeText(card, "Label", name, UDim2.new(1, -12, 0, 18), UDim2.fromOffset(8, 5), MUTED)
	label.TextSize = 10
	local value = makeText(card, "Value", "100", UDim2.new(1, -12, 0, 18), UDim2.fromOffset(8, 20), WHITE)
	value.TextSize = 16

	local barBackground = Instance.new("Frame")
	barBackground.Name = "BarBackground"
	barBackground.Position = UDim2.fromOffset(8, 43)
	barBackground.Size = UDim2.new(1, -16, 0, 5)
	barBackground.BackgroundColor3 = Color3.fromRGB(35, 45, 37)
	barBackground.BorderSizePixel = 0
	barBackground.Parent = card

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.fromScale(1, 1)
	bar.BackgroundColor3 = color
	bar.BorderSizePixel = 0
	bar.Parent = barBackground
	stats[name] = {value = value, bar = bar}
end

makeStat("VITALS", 0.34, Color3.fromRGB(225, 105, 90))
makeStat("HUNGER", 0.55, GREEN)
makeStat("THIRST", 0.76, Color3.fromRGB(85, 180, 210))

-- Extraction countdown; reads the server attribute rather than maintaining a client-only demo timer.
local evac = makeFrame(gui, "Evacuation", UDim2.fromOffset(220, 72), UDim2.new(0.5, -110, 0, 105))
local evacTitle = makeText(evac, "EvacTitle", "EVAC IN", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 7), MUTED)
evacTitle.TextXAlignment = Enum.TextXAlignment.Center
local timerText = makeText(evac, "Timer", "02:00", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 27), WHITE, Enum.Font.GothamBlack)
timerText.TextSize = 28
timerText.TextXAlignment = Enum.TextXAlignment.Center
local wave = makeText(gui, "Wave", "NIGHTFALL // WAVE 01", UDim2.fromOffset(250, 22), UDim2.new(0.5, -125, 0, 182), GREEN)
wave.TextXAlignment = Enum.TextXAlignment.Center

-- Crosshair
local crosshair = makeText(gui, "Crosshair", "+", UDim2.fromOffset(30, 30), UDim2.new(0.5, -15, 0.5, -15), GREEN, Enum.Font.Code)
crosshair.TextSize = 25
crosshair.TextXAlignment = Enum.TextXAlignment.Center
crosshair.TextYAlignment = Enum.TextYAlignment.Center

-- Weapon and kill panels
local weapon = makeFrame(gui, "WeaponPanel", UDim2.fromOffset(215, 75), UDim2.new(1, -235, 1, -100))
local weaponName = makeText(weapon, "WeaponName", "FIELD PISTOL", UDim2.fromOffset(195, 22), UDim2.fromOffset(12, 8), MUTED)
weaponName.TextSize = 11
local ammo = makeText(weapon, "Ammo", "12 / 48", UDim2.fromOffset(195, 32), UDim2.fromOffset(12, 31), GREEN, Enum.Font.GothamBold)
ammo.TextSize = 23
local kills = makeText(gui, "Kills", "KILLS // 00", UDim2.fromOffset(150, 22), UDim2.new(1, -170, 0, 105), GREEN)
kills.TextXAlignment = Enum.TextXAlignment.Right

local status = makeText(gui, "Status", "", UDim2.fromOffset(360, 24), UDim2.new(0.5, -180, 1, -35), GREEN, Enum.Font.GothamBold)
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Center
status.ZIndex = 4

-- Inventory window and toggle
local packButton = Instance.new("TextButton")
packButton.Name = "PackButton"
packButton.Size = UDim2.fromOffset(105, 40)
packButton.Position = UDim2.new(1, -125, 1, -155)
packButton.BackgroundColor3 = DARK
packButton.BackgroundTransparency = 0.12
packButton.BorderSizePixel = 0
packButton.Text = "PACK [ I ]"
packButton.TextColor3 = GREEN
packButton.TextSize = 12
packButton.Font = Enum.Font.Code
packButton.AutoButtonColor = true
packButton.Parent = gui
local packStroke = Instance.new("UIStroke")
packStroke.Color = Color3.fromRGB(75, 100, 75)
packStroke.Transparency = 0.35
packStroke.Parent = packButton

local inventory = makeFrame(gui, "Inventory", UDim2.fromOffset(340, 300), UDim2.new(0.5, -170, 0.5, -150))
inventory.Visible = false
inventory.ZIndex = 5
local inventoryTitle = makeText(inventory, "InventoryTitle", "FIELD KIT // YOUR PACK", UDim2.new(1, -32, 0, 34), UDim2.fromOffset(16, 16), GREEN, Enum.Font.GothamBlack)
inventoryTitle.TextSize = 20
inventoryTitle.ZIndex = 6

local inventoryValues = {}
local function makeInventoryRow(key, labelText, y)
	local row = makeFrame(inventory, key .. "Row", UDim2.new(1, -32, 0, 38), UDim2.fromOffset(16, y))
	row.BackgroundTransparency = 0.35
	row.ZIndex = 6
	local label = makeText(row, "Label", labelText, UDim2.new(0.7, 0, 1, 0), UDim2.fromOffset(10, 0), WHITE)
	label.ZIndex = 7
	local value = makeText(row, "Value", "00", UDim2.new(0.3, -10, 1, 0), UDim2.new(0.7, 0, 0, 0), GREEN, Enum.Font.GothamBold)
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.ZIndex = 7
	inventoryValues[key] = value
end

makeInventoryRow("Wood", "Salvaged wood", 60)
makeInventoryRow("Food", "Rations recovered", 104)
makeInventoryRow("Water", "Water recovered", 148)
makeInventoryRow("Ammo", "Pistol rounds", 192)

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseInventory"
closeButton.Size = UDim2.new(1, -32, 0, 36)
closeButton.Position = UDim2.fromOffset(16, 246)
closeButton.BackgroundColor3 = Color3.fromRGB(37, 55, 37)
closeButton.BorderSizePixel = 0
closeButton.Text = "CLOSE  ·  I / ESC"
closeButton.TextColor3 = WHITE
closeButton.TextSize = 14
closeButton.Font = Enum.Font.Code
closeButton.ZIndex = 7
closeButton.Parent = inventory

local function setInventoryVisible(visible)
	inventory.Visible = visible
	packButton.BackgroundColor3 = visible and Color3.fromRGB(55, 85, 45) or DARK
end

packButton.Activated:Connect(function()
	setInventoryVisible(not inventory.Visible)
end)
closeButton.Activated:Connect(function()
	setInventoryVisible(false)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.I then
		setInventoryVisible(not inventory.Visible)
	elseif input.KeyCode == Enum.KeyCode.Escape and inventory.Visible then
		setInventoryVisible(false)
	end
end)

local function readNumber(attribute, fallback)
	local value = player:GetAttribute(attribute)
	return typeof(value) == "number" and value or fallback
end

local function updateStats()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local values = {
		VITALS = humanoid and humanoid.Health / math.max(humanoid.MaxHealth, 1) * 100 or 100,
		HUNGER = readNumber("Hunger", 100),
		THIRST = readNumber("Thirst", 100),
	}

	for name, amount in pairs(values) do
		amount = math.clamp(amount, 0, 100)
		stats[name].value.Text = tostring(math.floor(amount))
		stats[name].bar.Size = UDim2.fromScale(amount / 100, 1)
	end

	local seconds = math.max(0, math.floor(readNumber("SurvivalTime", 120)))
	timerText.Text = string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
	if player:GetAttribute("RunEnded") then
		timerText.Text = seconds <= 0 and "EVAC NOW" or "SIGNAL LOST"
		timerText.TextColor3 = GREEN
	else
		timerText.TextColor3 = WHITE
	end
	local waveNumber = math.clamp(1 + math.floor((120 - seconds) / 30), 1, 4)
	wave.Text = string.format("NIGHTFALL // WAVE %02d", waveNumber)

	local reserve = readNumber("ReserveAmmo", 48)
	ammo.Text = string.format("%d / %d", readNumber("Ammo", 12), reserve)
	weaponName.Text = player:GetAttribute("WeaponName") or "FIELD PISTOL"
	kills.Text = string.format("KILLS // %02d", readNumber("Kills", 0))
	status.Text = player:GetAttribute("LastLightMessage") or ""
	status.Visible = status.Text ~= ""

	inventoryValues.Wood.Text = string.format("%02d", readNumber("Wood", 0))
	inventoryValues.Food.Text = string.format("%02d", readNumber("FoodFound", 0))
	inventoryValues.Water.Text = string.format("%02d", readNumber("WaterFound", 0))
	inventoryValues.Ammo.Text = string.format("%02d / %02d", readNumber("Ammo", 12), reserve)
end

while gui.Parent do
	updateStats()
	task.wait(0.15)
end
