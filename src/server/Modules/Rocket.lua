
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)
local RebirthFunctions = require(Modules.Rebirth)
local Functions = require(Modules.Functions)

local RocketFunctions = {}




-- FUELING ROCKET

-- update the fuel screen with the rockets full percentage
function RocketFunctions.UpdateFuelScreen(Plot)
    local FuelScreen = Info.GetRocketFuelScreen(Plot)
    local FuelScreenTextLable = FuelScreen.SurfaceGui.TextLabel
    local FullPercentage = Info.CalculateRocketJuiceFullPercentage(Plot)
    FuelScreenTextLable.Text = "Rocket is " .. FullPercentage .. "% full"
end


-- give player a juice in their rocket
function RocketFunctions.GiveRocketJuice(Plot, Player)
    -- check player has a juice
    local JuiceCounter = Info.GetJuiceCounter(Player)
    if not JuiceCounter then return end
    -- take juice from player until player runs out of juice or rocket is full
    while ((JuiceCounter.Value > 0) and (not Info.RocketFull(Plot))) do
        -- take juice
        JuiceCounter.Value -= 1
        -- update players counter
        local JuiceInRocketCounter = Info.GetJuiceInRocketCounter(Player)
        JuiceInRocketCounter.Value += 1
        -- update fuel screen
        RocketFunctions.UpdateFuelScreen(Plot)
    end
    -- activate rocket rocket launch listener if full
    if Info.RocketFull(Plot) then
        RocketFunctions.ActivateLaunchPrompt(Plot)
    end
end


-- reset the juice in the rocket
function RocketFunctions.ResetJuiceInRocket(Plot)
    local Player = Info.PlayerFromPlot(Plot)
    local JuiceInRocketFunction = Info.GetJuiceInRocketCounter(Player)
    JuiceInRocketFunction.Value = 0
    RocketFunctions.UpdateFuelScreen(Plot)
    RocketFunctions.ActivateFuelPrompt(Plot)
end


-- start prompt listener
function RocketFunctions.StartFuelRocketListener(Plot)
    print("starting fuel listener")
    -- activate prompt
    RocketFunctions.ActivateFuelPrompt(Plot)
    -- add event listener
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Triggered:Connect(function(Player)
        print("fuel prompt triggered")
        RocketFunctions.GiveRocketJuice(Plot, Player)
    end)
end


-- activate the fuel prompt and dissable others
function RocketFunctions.ActivateFuelPrompt(Plot)
    -- enable fuel prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = true
    -- dissable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = false
end


-- LAUNCH ROCKET 
-- activate the launch prompt and dissable others
function RocketFunctions.ActivateLaunchPrompt(Plot)
    -- enable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = true
    -- dissable launch prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = false
end


-- activate the rocket launch listener
function RocketFunctions.StartLaunchRocketListener(Plot)
    print("Starting launch listener")
    -- activate the prompt
    RocketFunctions.ActivateLaunchPrompt(Plot)
    -- start the event listener
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Triggered:Connect(function(Player)
        print("launch listener triggered")
        RocketFunctions.LaunchRocket(Plot)
    end)
end


-- how high the rocket goes
local ROCKET_LAUNCH_HEIGHT = 100

-- execute the launch rocket animation
function RocketFunctions.RocketLaunchAnimation(Plot)
    print("launch animation")
    -- spawn smoke on takeoff
    RocketFunctions.SpawnSmoke(Plot)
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
        local Transparency = 0
        if Rocket:GetPivot().Position.Y > EndPosition.Position.Y - FADE_DISTANCE then
            Transparency += 1/FADE_DISTANCE
            Functions.SetModelTransparency(Rocket, Transparency)
        end
    end
end


-- destroy the rocket
function RocketFunctions.DeleteRocket(Plot)
    print("destroying rocket")
    local Rocket = Info.GetRocket(Plot)
    if not Rocket then
        warn("No rocket to destroy")
        return
    end
    Rocket:Destroy()
end


-- clone and hide rocket so respawning is easier
function RocketFunctions.SpawnHiddenRocket(Plot)
    print("spawning a hidden rocket")
    local Rocket = Info.GetRocket(Plot)
    local RocketClone = Rocket:Clone()
    RocketClone.Parent = Rocket.Parent
    Functions.SetModelTransparency(RocketClone, 1)
    Functions.SetCanCollideForModel(RocketClone, false)
    RocketClone.Name = "HiddenRocket"
    -- dissable hidden rocket prompts
    local HiddenRocketLaunchPrompt = Info.GetHiddenRocketLaunchPrompt(Plot)
    HiddenRocketLaunchPrompt.Enabled = false
    local HiddenRocketFuelPrompt = Info.GetHiddenRocketLaunchPrompt(Plot)
    HiddenRocketFuelPrompt.Enabled = false
end


-- execute all the functions to launch the rocket
function RocketFunctions.LaunchRocket(Plot)
    print("rocket launching")
    -- clone and hide rocket so respawning is easier
    RocketFunctions.SpawnHiddenRocket(Plot)
    -- reset rocket
    RocketFunctions.ResetJuiceInRocket(Plot)
    RocketFunctions.DisableAllRocketPrompts(Plot)
    -- launch anaimation
    RocketFunctions.RocketLaunchAnimation(Plot)
    -- delete the rocket
    RocketFunctions.DeleteRocket(Plot)
    -- give rebirth
    local Player = Info.PlayerFromPlot(Plot)
    RebirthFunctions.GiveRebirth(Player)
    RebirthFunctions.UpdateRebirthScreen(Plot)
    -- let user respawn rocket
    RocketFunctions.ActivateRespawnRocketPrompt(Plot)
end


-- make smoke appear when the rocket takes off
function RocketFunctions.SpawnSmoke(Plot)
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
function RocketFunctions.DisableAllRocketPrompts(Plot)
    -- dissable launch prompt
    local LaunchRocketPrompt = Info.GetLaunchRocketPrompt(Plot)
    LaunchRocketPrompt.Enabled = false
    -- dissable launch prompt
    local FuelRocketPrompt = Info.GetFuelRocketPrompt(Plot)
    FuelRocketPrompt.Enabled = false
end


-- ROCKET RESPAWN LOGIC
-- start an event listener on the respawn prompt
function RocketFunctions.StartRespawnRocketListener(Plot)
    local RespawnRocketPrompt = Info.GetRespawnRocketPromtp(Plot)
    RespawnRocketPrompt.Triggered:Connect(function()
        RocketFunctions.SpawnRocket(Plot)
        RocketFunctions.DeactivateRespawnRocketPrompt(Plot)
    end)
end


-- activate/deactivate the respawn rocket prompt
function RocketFunctions.ActivateRespawnRocketPrompt(Plot)
    local RespawnRocketPrompt = Info.GetRespawnRocketPromtp(Plot)
    RespawnRocketPrompt.Enabled = true
end

function RocketFunctions.DeactivateRespawnRocketPrompt(Plot)
    local RespawnRocketPrompt = Info.GetRespawnRocketPromtp(Plot)
    RespawnRocketPrompt.Enabled = false
end


-- reveal hidden rocket so it looks like a new one spawned
function RocketFunctions.SpawnRocket(Plot)
    print("revaling rocket")
    local HiddenRocket = Info.GetHiddenRocket(Plot)
    if not HiddenRocket then warn("No hidden rocket") end
    -- make rocket visible and touchable
    Functions.SetCanCollideForModel(HiddenRocket, true)
    Functions.SetModelTransparency(HiddenRocket, 0)
    -- rename
    HiddenRocket.Name = "RocketModel"
    -- start logic attached to rocket
    RocketFunctions.StartRocket(Plot)
end




-- start a rocket
function RocketFunctions.StartRocket(Plot)
    print("starting current rocket")
    -- update the screen to show
    RocketFunctions.UpdateFuelScreen(Plot)
    -- start the prompts
    RocketFunctions.StartFuelRocketListener(Plot)
    RocketFunctions.StartLaunchRocketListener(Plot)
    -- enable the right prompt
    if Info.RocketFull(Plot) then
        RocketFunctions.ActivateLaunchPrompt(Plot)
    else
        RocketFunctions.ActivateFuelPrompt(Plot)
    end
end


-- respawn rocket logic
function RocketFunctions.StartRocketRespawnLogic(Plot)
    RocketFunctions.StartRespawnRocketListener(Plot)
    RocketFunctions.DeactivateRespawnRocketPrompt(Plot)
end


-- start all the logic and setup for the rocket
function RocketFunctions.StartRocketLogic(Plot)
    RocketFunctions.StartRocket(Plot)
    RocketFunctions.StartRocketRespawnLogic(Plot)
end
    
return RocketFunctions