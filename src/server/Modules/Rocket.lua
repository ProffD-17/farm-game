
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)
local RebirthFunctions = require(Modules.Rebirth)

local FuelRocketFunctions = {}




-- FUELING ROCKET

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
    if Info.RocketFull(Plot) then
        FuelRocketFunctions.ActivateLaunchPrompt(Plot)
    end
    -- update fuel screen
    FuelRocketFunctions.UpdateFuelScreen(Plot)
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


-- LAUNCH ROCKET 
-- activate the launch prompt and dissable others
function FuelRocketFunctions.ActivateLaunchPrompt(Plot)
    -- enable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = true
    -- dissable launch prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = false
end


-- activate the rocket launch listener
function FuelRocketFunctions.StartLaunchRocketListener(Plot)
    -- activate the prompt
    FuelRocketFunctions.ActivateLaunchPrompt(Plot)
    -- start the event listener
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Triggered:Connect(function(Player)
        FuelRocketFunctions.LaunchRocket(Plot)
    end)
end


-- how high the rocket goes
local ROCKET_LAUNCH_HEIGHT = 100

-- execute the launch rocket animation
function FuelRocketFunctions.RocketLaunchAnimation(Plot)
    -- spawn smoke on takeoff
    FuelRocketFunctions.SpawnSmoke(Plot)
    -- calculate movment
    local Rocket = Info.GetRocket(Plot)
    local RocketPosition = Rocket:GetPivot()
    local HeightOffset = Vector3.new(0, ROCKET_LAUNCH_HEIGHT, 0)
    local EndPosition = RocketPosition + HeightOffset
    while Rocket:GetPivot().Position.Y < EndPosition.Position.Y do
        -- move rocket
        local Position = Rocket:GetPivot() + Vector3.new(0, 1, 0)
        Rocket:PivotTo(Position)
        task.wait(0.1)
        -- make it fade out at the end
        local FADE_DISTANCE = 20
        if Rocket:GetPivot().Position.Y > EndPosition.Position.Y - FADE_DISTANCE then
            local RocketParts = Rocket:GetDescendants()
            for _, RocketPart in RocketParts do
                if RocketPart:IsA("BasePart") then
                    RocketPart.Transparency += 1/FADE_DISTANCE
                end
            end
        end
    end
end


-- destroy the rocket
function FuelRocketFunctions.DeleteRocket(Plot)
    local Rocket = Info.GetRocket(Plot)
    if not Rocket then
        warn("No rocket to destroy")
        return
    end
    Rocket:Destroy()
end


-- execute all the functions to launch the rocket
function FuelRocketFunctions.LaunchRocket(Plot)
    -- reset rocket
    FuelRocketFunctions.DisableAllRocketPrompts(Plot)
    FuelRocketFunctions.ResetJuiceInRocket(Plot)
    -- launch anaimation
    FuelRocketFunctions.RocketLaunchAnimation(Plot)
    -- delete the rocket
    FuelRocketFunctions.DeleteRocket(Plot)
    -- give rebirth
    local Player = Info.PlayerFromPlot(Plot)
    RebirthFunctions.GiveRebirth(Player)
    RebirthFunctions.UpdateRebirthScreen(Plot)
end


-- make smoke appear when the rocket takes off
function FuelRocketFunctions.SpawnSmoke(Plot)
    local Rocket = Info.GetRocket(Plot)
    -- make smoke part
    local SmokePart = Instance.new("Part")
    SmokePart.BrickColor = BrickColor.new("Cloudy grey")
    SmokePart.CastShadow = false
    SmokePart.Transparency = 0.5
    SmokePart.Parent = Plot
    local SmokeSize = 20
    SmokePart.Size = Vector3.new(SmokeSize, SmokeSize, SmokeSize)
    SmokePart.CanCollide = false
    SmokePart.Anchored = true
    SmokePart.Shape = "Ball"
    SmokePart.Material = "SmoothPlastic"
    -- calculate position
    local RocketCFrame = Rocket:GetPivot()
    SmokePart:PivotTo(RocketCFrame - Vector3.new(0, RocketCFrame.Position.Y / 2, 0))
    -- make smoke fade away after 2 seconds
    task.delay(2, function()
        -- use tween service to make smoke fade
        local TweenService = game:GetService("TweenService")
        local FadeSmoke = TweenService:Create(SmokePart, TweenInfo.new(2), {Transparency = 1})
        FadeSmoke:Play()
        FadeSmoke.Completed:Wait()
        -- delete smoke part
        SmokePart:Destroy()
    end)
end


-- dissable all prompts on the rocket
function FuelRocketFunctions.DisableAllRocketPrompts(Plot)
    -- dissable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = false
    -- dissable launch prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = false
end


-- start all the logic and setup for the rocket
function FuelRocketFunctions.StartRocketLogic(Plot)
    -- update the screen to show
    FuelRocketFunctions.UpdateFuelScreen(Plot)
    -- start the prompts
    FuelRocketFunctions.StartFuelRocketListener(Plot)
    FuelRocketFunctions.StartLaunchRocketListener(Plot)
    -- select the right prompt
    if Info.RocketFull(Plot) then
        FuelRocketFunctions.ActivateLaunchPrompt(Plot)
    else
        FuelRocketFunctions.ActivateFuelPrompt(Plot)
    end
end

    
return FuelRocketFunctions