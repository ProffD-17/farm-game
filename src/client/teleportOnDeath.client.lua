-- triger the teleportToLastCheckpoint event when the player dies

-- get remote function that triggers teleport
local teleportToLastCheckpoint = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")
-- get local player
local Players = game:GetService("Players")
local player = Players.LocalPlayer
-- listen for players death
local function listenForDeath(character)
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        -- make sure character is loaded
        local newCharacter = player.CharacterAdded:Wait()
        newCharacter:WaitForChild("HumanoidRootPart")
        -- teleport player
        teleportToLastCheckpoint:FireServer()
    end)
end

-- start listener when player joins
if player.Character then
    listenForDeath(player.Character)
end
player.CharacterAdded:Connect(listenForDeath)