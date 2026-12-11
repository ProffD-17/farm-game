-- functions to make the juicer work

local DatastoreFunctions = require(game.ServerScriptService.Server.Modules.datastoreFunctions)

local JuicerFunctions = {}

local JUICER_FULL_PLANTS = 10


-- get juicer from a plot
local function juicerFromPlot(plot)
    return plot:FindFirstChild("juicer")
end


-- calculate how full the juicer is and return a float of how full (0.5 would be half full)
local function calculateJuiceHeightMultiplier(plot)
    local juicer = juicerFromPlot(plot)
    local plantsInJuicer = juicer:GetAttribute("plantsInJuicer")
    if not plantsInJuicer then return 0 end
    local juicerHeightMultiplier = plantsInJuicer / JUICER_FULL_PLANTS
    if juicerHeightMultiplier > 1 then
        juicerHeightMultiplier = 1
    elseif juicerHeightMultiplier < 0 then
        juicerHeightMultiplier = 0
    end
    return juicerHeightMultiplier
end


-- set the juice level of a juicer depending on plants in juicer
local function setJuiceLevel(plot)
    -- get juice part
    local juicer = juicerFromPlot(plot)
    local juicePart = juicer:FindFirstChild("juice")
    -- calculate height
    -- all of the glass panes height is the max juice height
    local backGlassPane = juicer:FindFirstChild("backGlassPane")
    local juiceMaxHeight = backGlassPane.Size.Y
    local juiceHeightMultiplier = calculateJuiceHeightMultiplier(plot)
    local juiceHeight = juiceMaxHeight * juiceHeightMultiplier
    -- set hieght
    juicePart.Size.Y = juiceHeight
end


-- return the number of plants a player has
local function getPlayersPlantCounter(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local plantCounter = leaderstats:FindFirstChild("plantCount")
    return plantCounter
end


-- start the listerner for the juicer plant input
function JuicerFunctions.startPlantInput(plot)
    local juicer = juicerFromPlot(plot)
    local plantHole = juicer.fruitHole
    local juicePrompt = plantHole.juicePrompt
    -- to stop function from running more than once at the same time
    local functionRunning = false
    juicePrompt.Triggered:Connect(function(player)
        if functionRunning then return end
        functionRunning = true
        print("clicked")
        -- check player has a plant
        local playersPlantCounter = getPlayersPlantCounter(player)
        if playersPlantCounter.Value < 1 then
            functionRunning = false
            return
        end
        -- take away plant from player
        playersPlantCounter.Value -= 1
        DatastoreFunctions.savePlantCount(player)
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
        end
        functionRunning = false
    end)
end


return JuicerFunctions