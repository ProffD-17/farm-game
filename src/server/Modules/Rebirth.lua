-- handle logic of rebirths

-- get modules
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)


RebirthFunctions = {}


-- increment a players rebirth counter
function RebirthFunctions.GiveRebirth(Player)
    local RebirthCounter = Info.GetRebirthCounter(Player)
    RebirthCounter.Value += 1
    print(RebirthCounter.Value)
end


-- update rebirth screen with amount of rebirths
function RebirthFunctions.UpdateRebirthScreen(Plot)
    -- get players rebirths
    local Player = Info.PlayerFromPlot(Plot)
    local Rebirths = Info.GetRebirths(Player)
    -- get and update screen
    local RebirthScreenLabel = Info .GetRebirthScreenLabel(Plot)
    RebirthScreenLabel.Text = "Rebirths: " .. Rebirths
end

return RebirthFunctions