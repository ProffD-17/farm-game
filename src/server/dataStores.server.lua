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



-- save the players progress when they leave the game
Players.PlayerRemoving:Connect(function(player)
    DatastoreFunctions.saveCheckpoint(player)
    DatastoreFunctions.savePlantCount(player)
    DatastoreFunctions.saveSeedCount(player)
end)


-- save all players progress when the game is closed
game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        DatastoreFunctions.saveCheckpoint(player)
    DatastoreFunctions.savePlants(player)
    DatastoreFunctions.saveSeeds(player)
    end
end)