-- get services
local Players = game:GetService("Players")

-- get functions to do things to datastores
local DatastoreFunctions = require(game.ServerScriptService.Server.Modules.datastoreFunctions)




Players.PlayerAdded:Connect(function(player)
    DatastoreFunctions.giveLeaderstats(player)
end)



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