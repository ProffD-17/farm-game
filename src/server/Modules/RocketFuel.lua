
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)

local FuelRocketFunctions = {}






function FuelRocketFunctions.UpdateFuelScreen(Plot)
    local FuelScreen = Info.GetRocketFuelScreen(Plot)
    local FuelScreenTextLable = FuelScreen.SurfaceGui.TextLabel
    FuelScreenTextLable.Text = "Test"
end


-- give player a juice in their rocket
function FuelRocketFunctions.GiveRocketJuice(Plot, Player)
    -- update players counter
    local JuiceInRocketCounter = Info.GetJuiceInRocketCounter(Player)
    JuiceInRocketCounter.Value += 1
    -- update fuel screen
    FuelRocketFunctions.UpdateFuelScreen(Plot)
end


-- start prompt listener
function FuelRocketFunctions.StartFuelRocketListener(Plot)
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Triggered:Connect(function(Player)
        FuelRocketFunctions.GiveRocketJuice(Plot, Player)
    end)
end

    
return FuelRocketFunctions