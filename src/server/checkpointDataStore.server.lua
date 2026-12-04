local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

-- make/get a data store for player checkpoints
local playerCheckpointStore = DataStoreService:GetDataStore("PlayerCheckpointStore")

Players.PlayerAdded:Connect(function(player)
    -- make leaderstats
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    -- get the players last checkpoint from the data store
    local success, data = pcall(function()
        return playerCheckpointStore:GetAsync(player.UserId)
    end)

    -- give player checkpoint value with their last checkpoint or 0 if they have no checkpoint
    local checkpoint = Instance.new("IntValue")
    checkpoint.Name = "checkpoint"
    checkpoint.Parent = leaderstats
    if success then
        checkpoint.Value = data or 0
    else
        warn("Failed to load checkpoint for player " .. player.Name)
        checkpoint.Value = 0
    end
end)

-- save the players checkpoint when they leave the game
Players.PlayerRemoving:Connect(function(player)
    saveCheckpoint(player)
end)

-- save all players checkpoints when the game is closed
game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        saveCheckpoint(player)
    end
end)