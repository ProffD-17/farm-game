-- triger the teleportToLastCheckpoint event when the player joins
local teleportToLastCheckpoint = game.ReplicatedStorage.Shared:WaitForChild("teleportPlayerToLastCheckpoint")

teleportToLastCheckpoint:FireServer()
