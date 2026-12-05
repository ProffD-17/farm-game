-- get services
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

-- get functions from module script
local CheckpointDatastoreFunctions = require(game.ServerScriptService.Server.Modules.checkpointDatastoreFunctions)

-- make/get a data store for player checkpoints
local playerCheckpointStore = DataStoreService:GetDataStore("PlayerCheckpointStore")

-- save the players checkpoint when they leave the game
Players.PlayerRemoving:Connect(function(player)
    CheckpointDatastoreFunctions.saveCheckpoint(player)
end)

-- save all players checkpoints when the game is closed
game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        CheckpointDatastoreFunctions.saveCheckpoint(player)
    end
end)