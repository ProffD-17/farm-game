local DatastoreFunctions = {}

-- services
local DataStoreService = game:GetService("DataStoreService")
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)

-- datastore to store all of players info
local playerDataStore = DataStoreService:GetDataStore("PlayerDataStore")
--[[
structure
Datastore {
    playerID: {
        plantCount: 0,
        seedCount: 0,
        checkpoint: 0,
        Juice: 0,
        anythingElseIAdd: ...
    }
}
]]


-- SEEDS
-- give a player a seedCount int value in leaderstats with an optional table perameter with the players info
function DatastoreFunctions.giveSeedCount(player, playerInfo)
    -- make seed count value in leaderstats
    local leaderstats = player:FindFirstChild("leaderstats")
    local seedCount = Instance.new("IntValue")
    seedCount.Name = "Seeds"
    seedCount.Parent = leaderstats
    if not playerInfo then
        -- check if player has a saved seed count
        local success
        success, playerInfo = pcall(function()
            return playerDataStore:GetAsync(player.UserId)
        end)
        -- default is 0
        if (not success) or (not playerInfo) then
            seedCount.Value = 0
            print(playerInfo)
            print("Default seed given. Success: ", success)
            return
        end
    end
    -- give player thier saved seed count
    local seedCountFromDatastore = playerInfo["Seeds"]
    if not seedCountFromDatastore then
        seedCount.Value = 0
        return
    end
    seedCount.Value = seedCountFromDatastore
end


-- save players seed count to datastore
function DatastoreFunctions.saveSeedCountToDataStore(player)
    -- get player in game seed count from leaderstats
    local leaderstats = player:WaitForChild("leaderstats")
    local seedCount = leaderstats:FindFirstChild("Seeds")
    -- give seed count if they dont have one
    if not seedCount then
        DatastoreFunctions.giveSeedCount(player)
        seedCount = leaderstats:FindFirstChild("Seeds")
    end
    seedCount = seedCount.Value
    local success, error = pcall(function()
        local playerInfo = playerDataStore:GetAsync(player.UserId)
        if not playerInfo then
            playerInfo = {}
        end
        playerInfo["Seeds"] = seedCount
        playerDataStore:SetAsync(player.UserId, playerInfo)
    end)
    if not success then
        warn(error)
    end
end


-- CHECKPOINTS
-- give a new player thier saved checkpoint or a new one with a default of 0
function DatastoreFunctions.givePlayerCheckpoint(player, playerInfo)
    -- give player checkpoint value in leaderstats
    local leaderstats = player["leaderstats"]
    local checkpoint = Instance.new("IntValue")
    checkpoint.Name = "Checkpoint"
    checkpoint.Parent = leaderstats
    -- check if player info has been given
    if playerInfo then
        local checkpointValue = playerInfo["Checkpoint"]
        if checkpointValue then
            checkpoint.Value = checkpointValue
        else
            checkpoint.Value = 0
        end
        return
    end
    -- get the players last checkpoint from the data store
    local success
    success, playerInfo = pcall(function()
        return playerDataStore:GetAsync(player.UserId)
    end)
    -- give checkpoint saved value or default of 0
    if success then
        local checkpointNumberFromDS = playerInfo["Checkpoint"]
        if checkpointNumberFromDS then
            -- value from datastore
            checkpoint.Value = checkpointNumberFromDS
        else
            -- default
            local DEFAULT_CHECKPOINT_VALUE = 0
            checkpoint.Value = DEFAULT_CHECKPOINT_VALUE
        end
    else
        warn("Failed to load checkpoint for player " .. player.Name)
        checkpoint.Value = 0
    end
end


-- a fuction to save the players checkpoint to the data store
function DatastoreFunctions.saveCheckpointToDataStore(player, checkpointNumber)
    local checkpoint
    -- if checkpoint number is given then use that
    if checkpointNumber then
        checkpoint = checkpointNumber.checkpointNumber
    else
        -- check the players checkpoint value
        checkpoint = player.leaderstats["Checkpoint"]
        if not checkpoint then
            -- give checkpoint if player doesnt have one
            DatastoreFunctions.givePlayerCheckpoint(player)
        end
        checkpoint = checkpoint.Value
    end
    -- save the players checkpoint to the data store
    local success, error = pcall(function()
        -- get players current player data
        local playerInfo = playerDataStore:GetAsync(player.UserId)
        if not playerInfo then
            playerInfo = {}
        end
        -- update it and sync to datastore
        playerInfo["Checkpoint"] = checkpoint
        playerDataStore:SetAsync(player.UserId, playerInfo)
    end)
    -- warn if not successful
    if not success then
        warn("Failed to save checkpoint for player " .. player.Name .. ": " .. error)
    end
end


-- update player checkpoint in leaderstas and datastore
function DatastoreFunctions.updateCheckpoint(player, newCheckpointNumber)
    local leaderstats = player:FindFirstChild("leaderstats")
    local checkpointCounter = leaderstats:FindFirstChild("Checkpoint")
    checkpointCounter.Value = newCheckpointNumber
    DatastoreFunctions.saveCheckpointToDataStore(player, {checkpointNumber = newCheckpointNumber})
end



-- PLANTS
-- give a player a plantCount int value in leaderstats
function DatastoreFunctions.givePlantCount(player, playerInfo)
    -- make a value to count plant in leaderstats
    local leaderstats = player:FindFirstChild("leaderstats")
    local plantCount = Instance.new("IntValue")
    plantCount.Name = "Plants"
    plantCount.Parent = leaderstats
    -- use player info if it has been given
    if playerInfo then
        local plantCountValue = playerInfo["Plants"]
        if plantCountValue then
            plantCount.Value = plantCountValue
        else
            plantCount.Value = 0
        end
        return
    end
    -- put value from datastore in leaderstats or deafault
    local success
    success, playerInfo = pcall(function()
        return playerDataStore:GetAsync(player.UserId)
    end)
    if (not success) then
        plantCount.Value = 0
    else
        local plantCountFromDatastore = playerInfo["Plants"]
        if (not playerInfo) or (not plantCountFromDatastore) then
            plantCount.Value = 0
        else
            plantCount.Value = plantCountFromDatastore
        end
    end
end


-- save players plant count to datastore
function DatastoreFunctions.savePlantCountToDataStore(player)
    -- get players in game plant count
    local leaderstats = player:WaitForChild("leaderstats")
    local plantCount = leaderstats:FindFirstChild("Plants")
    if not plantCount then
        DatastoreFunctions.givePlantCount(player)
        plantCount = leaderstats:FindFirstChild("Plants")
    end
    plantCount = plantCount.Value
    -- add or update it in datastore
    local success, error = pcall(function()
        local playerInfo = playerDataStore:GetAsync(player.UserId)
        if not playerInfo then
            playerInfo = {}
        end
        playerInfo["Plants"] = plantCount
        playerDataStore:SetAsync(player.UserId, playerInfo)
    end)
    if not success then
        warn(error)
    end
end


-- JUICE
-- give player a counter to store their juice
function DatastoreFunctions.giveJuiceCounter(player, playerInfo)
    local leaderstats = player:FindFirstChild("leaderstats")
    local juiceCounter = leaderstats:FindFirstChild("Juice")
    if juiceCounter then return end
    -- make juice counter
    juiceCounter = Instance.new("IntValue")
    juiceCounter.Name = "Juice"
    juiceCounter.Parent = leaderstats
    if playerInfo then
        local juiceCounterValue = playerInfo["Juice"]
        if juiceCounterValue then
            juiceCounter.Value = juiceCounterValue
        else
            juiceCounter.Value = 0
        end
        return
    end
    local success
    success, playerInfo = pcall(function()
        return playerDataStore:GetAsync(player.UserId)
    end)
    if not success then
        warn("Player " .. player.Name .. "'s data could not be loaded")
        juiceCounter.Value = 0
        return
    end
    if not playerInfo then
        -- give default juice count
        juiceCounter.Value = 0
        return
    end
    local juiceAmount = playerInfo["juice"]
    if not juiceAmount then
        juiceCounter.Value = 0
        return
    end
    juiceCounter.Value = juiceAmount
end


-- save players juice to datastore
function DatastoreFunctions.saveJuiceToDataStore(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local juiceCount = leaderstats:FindFirstChild("Juice")
    if not juiceCount then
        DatastoreFunctions.givejuiceCount(player)
        juiceCount = leaderstats:FindFirstChild("Juice")
    end
    juiceCount = juiceCount.Value
    -- add or update it in datastore
    local success, error = pcall(function()
        local playerInfo = playerDataStore:GetAsync(player.UserId)
        if not playerInfo then
            playerInfo = {}
        end
        playerInfo["Juice"] = juiceCount
        playerDataStore:SetAsync(player.UserId, playerInfo)
    end)
    if not success then
        warn(error)
    end
end


-- give player stats that are not shown in the leaderboard
local function GiveHiddenStats(Player, PlayerInfo)
    -- make stats folder
    local StatsFolder = Instance.new("Folder")
    StatsFolder.Parent = Player
    StatsFolder.Name = "Stats"
    -- give stats
    DatastoreFunctions.GiveStagesUnlockedCounter(Player, PlayerInfo)
    DatastoreFunctions.GiveJuiceInRocketCounter(Player, PlayerInfo)
    DatastoreFunctions.GiveRebirthCounter(Player, PlayerInfo)
    DatastoreFunctions.GivePlantMultiplierCounter(Player)
    DatastoreFunctions.GiveMultiplierBoostActiveValue(Player)
    DatastoreFunctions.GiveMultiplierBoostTimeLeftValue(Player)
end


-- UNLOCKED STAGES
-- give player stages unlocked counter in stats
function DatastoreFunctions.GiveStagesUnlockedCounter(Player, PlayerInfo)
    -- make counter in stats
    local Stats = Player:FindFirstChild("Stats")
    if not Stats then
        GiveHiddenStats(Player, PlayerInfo)
    end
    local UnlockedStageCounter = Instance.new("IntValue", Stats)
    UnlockedStageCounter.Name = "UnlockedStage"
    -- fill it with saved value or default of 1
    if PlayerInfo then
        local SavedPlayerUnlockedStage = PlayerInfo["UnlockedStage"]
        if SavedPlayerUnlockedStage then
            UnlockedStageCounter.Value = SavedPlayerUnlockedStage
            return
        end
    end
    local success
    success, PlayerInfo = pcall(function()
        return playerDataStore:GetAsync(Player.UserId)
    end)
    if not success then
        warn("Player " .. Player.Name .. "'s data could not be loaded")
        -- give default of first stage ulocked
        UnlockedStageCounter.Value = 1
        return
    end
    if not PlayerInfo then
        -- give default of first stage ulocked
        UnlockedStageCounter.Value = 1
        return
    end
    local UnlockedStage = PlayerInfo["UnlockedStage"]
    if not UnlockedStage then
        -- give default of first stage ulocked
        UnlockedStageCounter.Value = 1
        return
    end
    UnlockedStageCounter.Value = UnlockedStage
end


-- get player stats folder
function DatastoreFunctions.GetStatsFolder(Player)
    local StatsFolder = Player.Stats
    return StatsFolder
end


-- ROCKET JUICE COUNTER
-- give a player a counter with how much fuel they last had in the rocket in the stats folder
function DatastoreFunctions.GiveJuiceInRocketCounter(Player, PlayerInfo)
    local Stats = DatastoreFunctions.GetStatsFolder(Player)
    local JuiceInRocketCounter = Instance.new("IntValue")
    JuiceInRocketCounter.Parent = Stats
    JuiceInRocketCounter.Name = "JuiceInRocket"
    if PlayerInfo then
        local SavedJuiceInRocket = PlayerInfo.JuiceInRocket
        if SavedJuiceInRocket then
            JuiceInRocketCounter.Value = SavedJuiceInRocket
            return
        end
    end
    local success
    success, PlayerInfo = pcall(function()
        return playerDataStore:GetAsync(Player.UserId)
    end)
    if not success then
        warn("Player " .. Player.Name .. "'s data could not be loaded")
        -- give default of no fuel
        JuiceInRocketCounter.Value = 0
        return
    end
    if not PlayerInfo then
        -- give default of no fuel
        JuiceInRocketCounter.Value = 0
        return
    end
    local JuiceInRocket = PlayerInfo["JuiceInRocket"]
    if not JuiceInRocket then
        -- give default of no fuel
        JuiceInRocketCounter.Value = 0
        return
    end
    JuiceInRocketCounter.Value = JuiceInRocket
end


-- give player a counter in stats to keep track of rebirths
function DatastoreFunctions.GiveRebirthCounter(Player, PlayerInfo)
    -- make counter value in stats
    local Stats = Player.Stats
    local RebirthCounter = Instance.new("IntValue", Stats)
    RebirthCounter.Name = "Rebirths"
    -- fill with given data or get data or give default
    if PlayerInfo and PlayerInfo["Rebirths"] then
        RebirthCounter.Value = PlayerInfo.Rebirths
    end
    local success
    success, PlayerInfo = pcall(function()
        return playerDataStore:GetAsync(Player.UserId)
    end)
    if not success then
        warn("Player " .. Player.Name .. "'s data could not be loaded")
        -- give default of no rebirths
        RebirthCounter.Value = 0
        return
    end
    if not PlayerInfo then
        -- give default of no rebirths
        RebirthCounter.Value = 0
        return
    end
    local Rebirths = PlayerInfo["Rebirths"]
    if not Rebirths then
        -- give default of no rebirths
        RebirthCounter.Value = 0
        return
    end
    RebirthCounter.Value = Rebirths
end


-- give counter that keeps track of plant multiplier
function DatastoreFunctions.GivePlantMultiplierCounter(Player)
    local Rebirths = Info.GetRebirths(Player)
    -- make multiplier counter
    local Stats = Player.Stats
    local PlantMultiplierCounter = Instance.new("NumberValue", Stats)
    PlantMultiplierCounter.Name = "PlantMultiplier"
    PlantMultiplierCounter.Value = Info.CalcPlantMultiplier(Rebirths)
end


-- give counter that tells if player has global 2x boost upgrade active
function DatastoreFunctions.GiveMultiplierBoostActiveValue(Player)
    -- make value
    local Stats = Player.Stats
    local MultiplierBoostActiveValue = Instance.new("BoolValue", Stats)
    MultiplierBoostActiveValue.Name = "MultiplierBoostActive"
    -- set false by default
    MultiplierBoostActiveValue.Value = false
end


-- give value that tracks time left of multiplier boost
function DatastoreFunctions.GiveMultiplierBoostTimeLeftValue(Player)
    local Stats = Player.Stats
    local MultiplayerBoostTimeLeftValue = Instance.new("IntValue", Stats)
    MultiplayerBoostTimeLeftValue.Name = "MultiplierBoostTimeLeft"
    MultiplayerBoostTimeLeftValue.Value = 0
end


-- give a player leaderstats with all thier saved data
function DatastoreFunctions.giveLeaderstats(player)
    -- make leaderstats
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    -- get players data
    local success, playerInfo = pcall(function()
        return playerDataStore:GetAsync(player.UserId)
    end)
    if not success then
        warn("Failed to give " .. player.Name .. " leaderstats.")
        return
    end
    -- give player leaderstats
    DatastoreFunctions.giveSeedCount(player, playerInfo)
    DatastoreFunctions.givePlayerCheckpoint(player, playerInfo)
    DatastoreFunctions.givePlantCount(player, playerInfo)
    DatastoreFunctions.giveJuiceCounter(player, playerInfo)
    GiveHiddenStats(player, playerInfo)
end


-- SAVING DATA
-- save all of a players data to the datastore with one request
function DatastoreFunctions.savePlayerDataToDataStore(player)
    local leaderstats = player:WaitForChild("leaderstats")

    -- get players in game plant count
    local plantCounter = leaderstats:FindFirstChild("Plants")
    -- give plant count if they dont have one
    if not plantCounter then
        DatastoreFunctions.givePlantCount(player)
        plantCounter = leaderstats:FindFirstChild("Plants")
    end
    local plants = plantCounter.Value

    -- get players in game seed count
    local seedCounter = leaderstats:FindFirstChild("Seeds")
    -- give seed count if they dont have one
    if not seedCounter then
        print("no seed count")
        DatastoreFunctions.giveSeedCount(player)
        seedCounter = leaderstats:FindFirstChild("Seeds")
    end
    local seedCount = seedCounter.Value

    -- get players in game checkpoint
    local checkpointCounter = leaderstats:FindFirstChild("Checkpoint")
    -- give checkpoint if they dont have one
    if not checkpointCounter then
        DatastoreFunctions.givePlayerCheckpoint(player)
        checkpointCounter = leaderstats:FindFirstChild("Checkpoint")
    end
    local checkpoint = checkpointCounter.Value

    --get players in game juice count
    local juiceCounter = leaderstats:FindFirstChild("Juice")
    -- give juice if they dont have one
    if not juiceCounter then
        DatastoreFunctions.givePlayerjuice(player)
        juiceCounter = leaderstats:FindFirstChild("Juice")
    end
    local juice = juiceCounter.Value

    -- get players most recent unlocked stage
    local Stats = player:FindFirstChild("Stats")
    local UnlockedStageCounter = Stats:FindFirstChild("UnlockedStage")
    -- give unlocked stage counter if player doesnt already have one
    if not UnlockedStageCounter then
        DatastoreFunctions.GiveStagesUnlockedCounter(player)
        UnlockedStageCounter = Stats.UnlockedStage
    end
    local UnlockedStage = UnlockedStageCounter.Value

    -- get how much juice player has in rocket
    local JuiceInRocketCounter = Stats:FindFirstChild("JuiceInRocket")
    -- give counter if player doesnt have one
    if not JuiceInRocketCounter then
        DatastoreFunctions.GiveJuiceInRocketCounter(player)
        JuiceInRocketCounter = Stats.JuiceInRocket
    end
    local JuiceInRocket = JuiceInRocketCounter.Value

    -- rebirths
    local RebirthCounter = Stats:FindFirstChild("Rebirths")
    -- give counter if player doesnt have one
    if not RebirthCounter then
        DatastoreFunctions.GiveRebirthCounter(player)
        RebirthCounter = Stats.Rebirths
    end
    local Rebirths = RebirthCounter.Value

    -- make info into player info so it can be sent in one request
    local playerInfo = {
        -- leaderstats
        Checkpoint = checkpoint,
        Seeds = seedCount,
        Plants = plants,
        Juice = juice,
        -- hidden stats
        UnlockedStage = UnlockedStage,
        JuiceInRocket = JuiceInRocket,
        Rebirths = Rebirths
    }
    -- update datastore
    local success, error = pcall(function()
        playerDataStore:SetAsync(player.UserId, playerInfo)
    end)
    -- warn if not successful
    if not success then
        warn(error)
    end
end

return DatastoreFunctions