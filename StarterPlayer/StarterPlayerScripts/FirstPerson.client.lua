-- Place this LocalScript in StarterPlayer > StarterPlayerScripts as FirstPerson.
-- Keeps the survivor in first-person mode across character respawns.

local Players = game:GetService("Players")

local player = Players.LocalPlayer
player.CameraMode = Enum.CameraMode.LockFirstPerson
player.CameraMinZoomDistance = 0.5
player.CameraMaxZoomDistance = 0.5

local function setupCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.CameraOffset = Vector3.new(0, 0, 0)
	humanoid.AutoRotate = true
end

if player.Character then
	setupCharacter(player.Character)
end

player.CharacterAdded:Connect(setupCharacter)
