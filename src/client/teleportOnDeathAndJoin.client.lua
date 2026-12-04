-- triger the teleportToLastCheckpoint event when the player joins or dies
local teleportToLastCheckpoint = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")

-- when player joins
teleportToLastCheckpoint:FireServer()

-- when player dies
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local function listenForDeath(character)
    print("listening for death")
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        print("player died")
        local newCharacter = player.CharacterAdded:Wait()
        local rootPart = newCharacter:WaitForChild("HumanoidRootPart")
        teleportToLastCheckpoint:FireServer()
    end)
end

if player.Character then
    listenForDeath(player.Character)
end
player.CharacterAdded:Connect(listenForDeath)
print("script ran")