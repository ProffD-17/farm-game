local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)
local DatastoreFunctions = require(Modules.datastoreFunctions)
local Functions = require(Modules.Functions)

-- functions to make the juicer work

local JuicerFunctions = {}










-- set the juice level of a juicer depending on plants in juicer or an optional juice level perameter
local function setJuiceLevel(plot, juiceLevel)
    -- get juice part
    local juicer = Info.juicerFromPlot(plot)
    local juicePart = juicer:FindFirstChild("juice")
    -- calculate height
    -- all of the glass panes height is the max juice height
    local backGlassPane = juicer:FindFirstChild("backGlassPane")
    local juiceMaxHeight = backGlassPane.Size.Y
    local juiceHeightMultiplier = (juiceLevel and juiceLevel.juiceLevel) or Info.calculateJuiceHeightMultiplier(plot)
    local juiceHeight
    if juiceHeightMultiplier == 0 then
        -- make juice part disappear if juice height is 0
        juiceHeight = 0
        juicePart.Transparency = 1
    else
        juiceHeight = juiceMaxHeight * juiceHeightMultiplier
        juicePart.Transparency = 0
    end
    -- set hieght
    juicePart.Size = Vector3.new(juicePart.Size.X, juiceHeight, juicePart.Size.Z)
    -- set position
    -- get top of juice plate(what the juice sits on)
    local juicePlate = juicer.juicePlate
    local juicePlatePosition = juicePlate.CFrame
    local juicePlateSizeY = juicePlate.Size.Y
    -- calculate how much juice has to be offset upwards to sit flush with juice plate
    local juiceOffsetY = (juiceHeight / 2) + (juicePlateSizeY / 2)
    juicePart:PivotTo(juicePlatePosition + Vector3.new(0, juiceOffsetY, 0))
end





-- switch between available actions
local function juicerFull(plot)
    local juicer = Info.juicerFromPlot(plot)
    -- enable collect prompt
    local collectJuicePart = juicer.juiceTap.collectJuicePrompt
    collectJuicePart.Enabled = true
    -- disable juice prompt
    local juicePrompt = juicer.fruitHole.juicePrompt
    juicePrompt.Enabled = false
end


-- start the listerner for the juicer plant input
function JuicerFunctions.startPlantInput(plot)
    local juicer = Info.juicerFromPlot(plot)
    local plantHole = juicer.fruitHole
    local juicePrompt = plantHole.juicePrompt
    -- to stop function from running more than once at the same time
    local functionRunning = false
    juicePrompt.Triggered:Connect(function(player)
        if functionRunning then return end
        functionRunning = true
        print("clicked")
        -- check player has a plant
        local playersPlantCounter = Info.getPlayersPlantCounter(player)
        if playersPlantCounter.Value < 1 then
            functionRunning = false
            return
        end
        -- update attribute in jucer to keep track of plants entered
        local juicerPlantCounter = juicer:GetAttribute("plantsInJuicer")
        if not juicerPlantCounter then
            -- give juicer attribute to keep count of plants in it
            juicer:SetAttribute("plantsInJuicer", 1)
        else
            -- update attribute
            local plantsInJuicer = juicer:GetAttribute("plantsInJuicer")
            local newPlants = plantsInJuicer + 1
            juicer:SetAttribute("plantsInJuicer", newPlants)
            -- detect when juicer is full
            if newPlants >= Info.JUICER_FULL_PLANTS then
                setJuiceLevel(plot)
                juicerFull(plot)
                functionRunning = false
                return
            end
        end
        -- take away plant from player
        playersPlantCounter.Value -= 1
        
        -- update juicers juice level
        setJuiceLevel(plot)
        functionRunning = false
    end)
end


-- reset the juicer to no juice
function JuicerFunctions.resetJuicer(plot)
    -- reset to no juice in tank
    setJuiceLevel(plot, {juiceLevel = 0})
    -- reset plant counter attribute
    local juicer = Info.juicerFromPlot(plot)
    juicer:SetAttribute("plantsInJuicer", nil)
    -- enable juice prompt and dissable collect prompt
    local plantHole = juicer.fruitHole
    local juicePrompt = plantHole.juicePrompt
    juicePrompt.Enabled = true
    local juiceTap = juicer.juiceTap
    local collectJuicePrompt = juiceTap.collectJuicePrompt
    collectJuicePrompt.Enabled = false
end


-- start listener to give player a juice when they empty the juicer
local function startCollectJuiceListener(plot)
    -- get juice collecter prompt
    local juicer = Info.juicerFromPlot(plot)
    local tapPart = juicer.juiceTap
    local collectJuicePrompt = tapPart.collectJuicePrompt
    local juiceInJuicer = juicer:GetAttribute("juiceInJuicer")
    if juiceInJuicer ~= Info.JUICER_FULL_PLANTS then
        collectJuicePrompt.Enabled = false
    else
        collectJuicePrompt.Enabled = true
    end
    -- start event listener
    collectJuicePrompt.Triggered:Connect(function(player)
        -- give the player a juice and reset the juice tank
        JuicerFunctions.resetJuicer(plot)
        -- give player a juice
        local leaderstats = player:FindFirstChild("leaderstats")
        local juiceCounter = leaderstats:FindFirstChild("Juice")
        if not juiceCounter then
            DatastoreFunctions.giveJuiceCounter(player)
        end
        juiceCounter.Value += 1
    end)
end


-- Start a give juice part for testing
function JuicerFunctions.StartGiveJuicePart(Plot)
    local GiveJuicePart = Info.GetGiveJuicePart(Plot)
    if not GiveJuicePart then return end
    print("starting touch listener")
    local FunctionRunning = false
    GiveJuicePart.Touched:Connect(function(Hit)
        if FunctionRunning then return end
        FunctionRunning = true
        -- check for a player hit the part
        local Player = Functions.CheckForAlivePlayer(Hit)
        if not Player then
            FunctionRunning = false
            return
        end
        -- give player a juice
        local JuiceCounter = Info.GetJuiceCounter(Player)
        if not JuiceCounter then
            FunctionRunning = false
            return
        end
        JuiceCounter.Value += 1
        FunctionRunning = false
    end)
end


function JuicerFunctions.startJuicer(Plot)
    JuicerFunctions.startPlantInput(Plot)
	JuicerFunctions.resetJuicer(Plot)
    startCollectJuiceListener(Plot)
    JuicerFunctions.StartGiveJuicePart(Plot)
end


return JuicerFunctions