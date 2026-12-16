
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)

local FuelRocketFunctions = {}






function FuelRocketFunctions.UpdateFuelScreen(Plot)
    local FuelScreen = Info.GetRocketFuelScreen(Plot)
    local FuelScreenTextLable = FuelScreen.SurfaceGui.TextLabel
    local FullPercentage = Info.CalculateRocketJuiceFullPercentage(Plot)
    FuelScreenTextLable.Text = "Rocket is " .. FullPercentage .. "% full"
end


-- give player a juice in their rocket
function FuelRocketFunctions.GiveRocketJuice(Plot, Player)
    -- check player has a juice
    local JuiceCounter = Info.GetJuiceCounter(Player)
    if not JuiceCounter then return end
    local Juice = JuiceCounter.Value
    if not (Juice > 0) then return end
    -- take juice from player
    JuiceCounter.Value -= 1
    -- update players counter
    local JuiceInRocketCounter = Info.GetJuiceInRocketCounter(Player)
    JuiceInRocketCounter.Value += 1
    -- activate rocket rocket launch listener when full
    if JuiceInRocketCounter.Value >= Info.ROCKET_FULL_JUICE then
        FuelRocketFunctions.StartLaunchRocketListener(Plot)
    end
    -- update fuel screen
    FuelRocketFunctions.UpdateFuelScreen(Plot)
end


-- activate the rocket launch listener
function FuelRocketFunctions.StartLaunchRocketListener(Plot)
    -- activate the prompt
    FuelRocketFunctions.ActivateLaunchPrompt(Plot)
    -- start the event listener
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Triggered:Connect(function(Player)
        print("rocket launched")
        FuelRocketFunctions.ResetJuiceInRocket(Plot)
    end)
end


-- reset the juice in the rocket
function FuelRocketFunctions.ResetJuiceInRocket(Plot)
    local Player = Info.PlayerFromPlot(Plot)
    local JuiceInRocketFunction = Info.GetJuiceInRocketCounter(Player)
    JuiceInRocketFunction.Value = 0
    FuelRocketFunctions.UpdateFuelScreen(Plot)
    FuelRocketFunctions.ActivateFuelPrompt(Plot)
end


-- start prompt listener
function FuelRocketFunctions.StartFuelRocketListener(Plot)
    -- activate prompt
    FuelRocketFunctions.ActivateFuelPrompt(Plot)
    -- add event listener
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Triggered:Connect(function(Player)
        FuelRocketFunctions.GiveRocketJuice(Plot, Player)
    end)
end


-- activate the fuel prompt and dissable others
function FuelRocketFunctions.ActivateFuelPrompt(Plot)
    -- enable fuel prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = true
    -- dissable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = false
end


-- activate the launch prompt and dissable others
function FuelRocketFunctions.ActivateLaunchPrompt(Plot)
    -- enable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = true
    -- dissable launch prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = false
end


-- start all the logic and setup for the rocket
function FuelRocketFunctions.StartRocketLogic(Plot)
    -- update the screen to show
    FuelRocketFunctions.UpdateFuelScreen(Plot)
    -- start the prompt for players filling thier rocket
    FuelRocketFunctions.StartFuelRocketListener(Plot)
end

    
return FuelRocketFunctions