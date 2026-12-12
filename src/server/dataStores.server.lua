-- get services
local Players = game:GetService("Players")

-- get functions to do things to datastores
local DatastoreFunctions = require(game.ServerScriptService.Server.Modules.datastoreFunctions)


-- give players leaderstats on join
Players.PlayerAdded:Connect(function(player)
    DatastoreFunctions.giveLeaderstats(player)
end)


-- save the players progress when they leave the game
Players.PlayerRemoving:Connect(function(player)
    DatastoreFunctions.savePlayerDataToDataStore(player)
end)


-- save all players progress when the game is closed
game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        DatastoreFunctions.savePlayerDataToDataStore(player)
    end
end)