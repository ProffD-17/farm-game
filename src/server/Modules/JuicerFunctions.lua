-- functions to make the juicer work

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


-- start the listerner for the juicer plant input
function JuicerFunctions.startPlantInput()

end


return JuicerFunctions