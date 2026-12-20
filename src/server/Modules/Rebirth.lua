-- handle logic of rebirths

-- get modules
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)
local FarmingFunctions = require(Modules.farmingFunctions)


RebirthFunctions = {}


-- increment a players rebirth counter
function RebirthFunctions.GiveRebirth(Player)
    local RebirthCounter = Info.GetRebirthCounter(Player)
    RebirthCounter.Value += 1 * Info.MultiplierBoostMultiplier(Player)
    FarmingFunctions.UpdatePlantMultiplier(Player)
end


-- update rebirth screen with amount of rebirths
function RebirthFunctions.UpdateRebirthScreenRebirths(Plot)
    -- get players rebirths
    local Player = Info.PlayerFromPlot(Plot)
    local Rebirths = Info.GetRebirths(Player)
    -- get and update screen
    local RebirthScreenLabel = Info .GetRebirthScreenLabel(Plot)
    RebirthScreenLabel.Text = "Rebirths: " .. Rebirths
end


-- update rebirth screen with the players current plant
function RebirthFunctions.UpdateRebirthScreenPlant(Plot)
    -- get players plant
    local Player = Info.PlayerFromPlot(Plot)
    local PlantName = Info.GetPlayersPlant(Player)
    -- get and update screen
    local RebirthScreenLabel = Info.GetRebirthScreenLabel(Plot)
    if RebirthScreenLabel.Text then
        RebirthScreenLabel.Text ..= "\nPlant: " .. PlantName
        return
    end
    RebirthFunctions.UpdateRebirthScreen(Plot)
end


-- update the rebirth screens info
function RebirthFunctions.UpdateRebirthScreen(Plot)
    RebirthFunctions.UpdateRebirthScreenRebirths(Plot)
    RebirthFunctions.UpdateRebirthScreenPlant(Plot)
end




return RebirthFunctions