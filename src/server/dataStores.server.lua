-- get services
local Players = game:GetService("Players")

-- get functions to do things to datastores
local DatastoreFunctions = require(game.ServerScriptService.Server.Modules.datastoreFunctions)


-- give a player leaderstats with all thier saved data
local function giveLeaderstats(player)
    -- make leaderstats
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    -- give player leaderstats
    leaderstats.Parent = player
    DatastoreFunctions.giveSeedCount(player)
    DatastoreFunctions.givePlayerCheckpoint(player)
    DatastoreFunctions.givePlantCount(player)
end

Players.PlayerAdded:Connect(giveLeaderstats)



-- save all of a players data to the datastore
local function savePlayerDataToDataStore(player)
    DatastoreFunctions.saveCheckpointToDataStore(player)
    DatastoreFunctions.savePlantCountToDataStore(player)
    DatastoreFunctions.saveSeedCountToDataStore(player)
end


-- save the players progress when they leave the game
Players.PlayerRemoving:Connect(function(player)
    savePlayerDataToDataStore(player)
end)


-- save all players progress when the game is closed
game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        savePlayerDataToDataStore(player)
    end
end)