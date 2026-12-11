local DatastoreFunctions = {}

-- services
local DataStoreService = game:GetService("DataStoreService")

-- make/get all datastores
local playerCheckpointStore = DataStoreService:GetDataStore("PlayerCheckpointStore")
local seedCountStore = DataStoreService:GetDataStore("SeedCountStore")
local plantCountStore = DataStoreService:GetDataStore("PlantCountStore")

-- new datastore to store all of players info
local playerDataStore = DataStoreService:GetDataStore("PlayerDataStore")
--[[
structure
Datastore {
    playerID: {
        plantCount: 0,
        seedCount: 0,
        checkpoint: 0,
        juiceCount: 0
    }
}
]]


-- SEEDS
-- give a player a seedCount int value in leaderstats
function DatastoreFunctions.giveSeedCount(player)
    -- make seed count value in leaderstats
    local leaderstats = player:FindFirstChild("leaderstats")
    local seedCount = Instance.new("IntValue")
    seedCount.Name = "seedCount"
    seedCount.Parent = leaderstats
    -- check if player has a saved seed count
    local success, playerInfo = pcall(function()
        return playerDataStore:GetAsync(player.UserId)
    end)
    -- default is 0
    if (not success) or (not playerInfo) then
        seedCount.Value = 0
        print(playerInfo)
        print("Default seed given. Success: ", success)
    else
        -- give player thier saved seed count
        local seedCountFromDatastore = playerInfo.seedCount
        seedCount.Value = seedCountFromDatastore
    end
end


-- save players seed count to datastore
function DatastoreFunctions.saveSeedCount(player)
    print("Saving seeds")
    -- get player in game seed count from leaderstats
    local leaderstats = player:WaitForChild("leaderstats")
    local seedCount = leaderstats:FindFirstChild("seedCount")
    -- give seed count if they dont have one
    if not seedCount then
        DatastoreFunctions.giveSeedCount(player)
        seedCount = leaderstats:FindFirstChild("seedCount")
    end
    seedCount = seedCount.Value
    print(seedCount)
    local success, error = pcall(function()
        local playerInfo = playerDataStore:GetAsync(player.UserId)
        if not playerInfo then
            playerInfo = {}
        end
        playerInfo["seedCount"] = seedCount
        print(playerInfo)
        playerDataStore:SetAsync(player.UserId, playerInfo)
    end)
    if not success then
        warn(error)
    end
end


-- CHECKPOINTS
-- a fuction to save the players checkpoint to the data store
function DatastoreFunctions.saveCheckpoint(player, checkpointNumber)
    local checkpoint
    -- if checkpoint number is given then use that
    if checkpointNumber then
        checkpoint = checkpointNumber.checkpointNumber
    else
        -- check the players checkpoint value
        checkpoint = player.leaderstats:FindFirstChild("checkpoint")
        if not checkpoint then
            return
        else
            checkpoint = checkpoint.Value
        end
    end
    -- save the players checkpoint to the data store
    local success, error = pcall(function()
        playerCheckpointStore:SetAsync(player.UserId, checkpoint)
    end)

    if not success then
        warn("Failed to save checkpoint for player " .. player.Name .. ": " .. error)
    end
end

function DatastoreFunctions.updateCheckpoint(player, newCheckpointNumber)
    local leaderstats = player:FindFirstChild("leaderstats")
    local checkpointCounter = leaderstats:FindFirstChild("checkpoint")
    checkpointCounter.Value = newCheckpointNumber
    DatastoreFunctions.saveCheckpoint(player, {checkpointNumber = newCheckpointNumber})
end

function DatastoreFunctions.givePlayerCheckpoint(player)
    -- get the players last checkpoint from the data store
    local success, data = pcall(function()
        return playerCheckpointStore:GetAsync(player.UserId)
    end)

    -- give player checkpoint value with their last checkpoint or 0 if they have no checkpoint
    local leaderstats = player:FindFirstChild("leaderstats")
    local checkpoint = Instance.new("IntValue")
    checkpoint.Name = "checkpoint"
    checkpoint.Parent = leaderstats
    if success then
        checkpoint.Value = data or 0
    else
        warn("Failed to load checkpoint for player " .. player.Name)
        checkpoint.Value = 0
    end
end


-- PLANTS
-- give a player a plantCount int value in leaderstats
function DatastoreFunctions.givePlantCount(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local plantCount = Instance.new("IntValue")
    plantCount.Name = "plantCount"
    plantCount.Parent = leaderstats
    local success, plantCountFromDatastore = pcall(function()
        return plantCountStore:GetAsync(player.UserId)
    end)
    if (not success) or (not plantCountFromDatastore) then
        plantCount.Value = 0
    else
        plantCount.Value = plantCountFromDatastore
    end
end

-- save players plant count to datastore
function DatastoreFunctions.savePlantCount(player)
    local leaderstats = player:WaitForChild("leaderstats")
    local plantCount = leaderstats:FindFirstChild("plantCount")
    if not plantCount then
        DatastoreFunctions.givePlantCount(player)
        plantCount = leaderstats:FindFirstChild("plantCount")
    end
    plantCount = plantCount.Value
    local success, error = pcall(function()
        plantCountStore:SetAsync(player.UserId, plantCount)
    end)
    if not success then
        warn(error)
    end
end

return DatastoreFunctions