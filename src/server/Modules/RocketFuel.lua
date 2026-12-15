
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)

local FuelRocketFunctions = {}

-- give player a juice in their rocket
function FuelRocketFunctions.GiveRocketJuice(Plot, Player)
    -- update players counter
    local JuiceInRocketCounter = Info.GetJuiceInRocketCounter(Player)
    JuiceInRocketCounter.Value += 1
end


-- start prompt listener
function FuelRocketFunctions.StartFuelRocketListener(Plot)
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Triggered:Connect(function(Player)
        FuelRocketFunctions.GiveRocketJuice(Plot, Player)
    end)
end

    
return FuelRocketFunctions