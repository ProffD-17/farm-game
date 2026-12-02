-- triger the teleportToLastCheckpoint event when the player joins or dies
local teleportToLastCheckpoint = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")

teleportToLastCheckpoint:FireServer()

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local function listenForDeath(character)
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        player.CharacterAdded:Wait()
        teleportToLastCheckpoint:FireServer()
    end)
end

player.CharacterAdded:Connect(listenForDeath)