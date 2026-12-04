local CheckpointDatastoreFunctions = {}

local DataStoreService = game:GetService("DataStoreService")
local playerCheckpointStore = DataStoreService:GetDataStore("PlayerCheckpointStore")


-- a fuction to save the players checkpoint to the data store
function CheckpointDatastoreFunctions.saveCheckpoint(player, checkpointNumber)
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

function CheckpointDatastoreFunctions.updateCheckpoint(player, newCheckpointNumber)
    local leaderstats = player:FindFirstChild("leaderstats")
    local checkpointCounter = leaderstats:FindFirstChild("checkpoint")
    checkpointCounter.Value = newCheckpointNumber
    CheckpointDatastoreFunctions.saveCheckpoint(player, {checkpointNumber = newCheckpointNumber})
end


return CheckpointDatastoreFunctions