local Functions = require(game.ServerScriptService.Server.Modules.Functions)
local DatastoreFunctions = require(game.ServerScriptService.Server.Modules.datastoreFunctions)


local FarmingFunctions = {}

-- get seed from plot
local function seedFromPlot(plot)
    local seed = plot:FindFirstChild("plusSeed")
    return seed
end


-- start touch listener for seed for a plot
function FarmingFunctions.startSeed(plot)
    -- GETTING SEEDS LOGIC - give player + 1 seed when they touch seed at the end of obby
    -- get seed
    local seed = seedFromPlot(plot)
    if not seed then
        warn("no seed for plot: " .. plot.Name)
        return
    end
    -- functionActive so they only trigger it one time when they touch it
    local functionActive = false
    seed.Touched:Connect(function(hit) 
        -- dont do function if it is currently running
        if functionActive then return end
        -- set status of function to running
        functionActive = true
        -- check it is an alive player that hit the seed
        local hitParent = hit.Parent
        local humanoid = hitParent:FindFirstChild("Humanoid")
        if (not humanoid) or (not (humanoid.Health > 0)) then
            functionActive = false
            return
        end
        -- make seed and text dissapear and not touchable so it looks like it was collected
        seed.CanCollide = false
        seed.Transparency = 1
        seed.getSeedBillboard.Enabled = false

        -- get players seed count
        local player = game.Players:GetPlayerFromCharacter(hitParent)
        local leaderstats = player:FindFirstChild("leaderstats")
        local playerSeedCount = leaderstats:FindFirstChild("seedCount")
        if not playerSeedCount then
            print("no seed count")
            DatastoreFunctions.giveSeedCount(player)
            functionActive = false
            return
        end
        -- increment it
        playerSeedCount.Value += 1
        DatastoreFunctions.saveSeedCount(player)

        Functions.resetProgress(player)
        -- make seed visible again
        seed.CanCollide = true
        seed.Transparency = 0
        seed.getSeedBillboard.Enabled = true

        functionActive = false
    end)
end


-- get a table of all the plant names in server storage
local plantNames = {}
local function populatePlantNames()
    local plants = game.ServerStorage.PlantStorage.Plants:GetChildren()
    for _, plant in plants do
        table.insert(plantNames, plant.Name)
    end
end
populatePlantNames()


-- remove all  spawned plant stage models in the plot
local function clearPlant(plotPlantFolder)
    local plants = plotPlantFolder:GetChildren()
    for _, plant in plants do
        plant:Destroy()
    end
end


-- set a plots plant to a stage of a plant
local function setPlantStage(plant, plantpot, stage, plotPlantFolder)
    -- remove previous stages
    clearPlant(plotPlantFolder)
    -- get plant stage model
    local plantStageModelName = "Stage" .. stage
    local plantStageModel = plant:FindFirstChild(plantStageModelName)
    -- clone plant stage model
    local plantStage = plantStageModel:Clone()
    plantStage.Parent = plotPlantFolder
    -- find top of plantpot
    local _plantpotCFrame, plantpotSize = plantpot:GetBoundingBox()
    -- find bottom of plant stage model
    local _plantStageCFrame, plantStageSize = plantStage:GetBoundingBox()
    -- offset to make plant stage sit flush with plantpot
    local offset = plantpotSize.Y / 2 + plantStageSize.Y / 2
    -- move plant to on top of plantpot
    -- save rotation
    local plantRotation = plantStage:GetPivot().Rotation
    local newPlantPosition = plantpot:GetPivot().Position + Vector3.new(0, offset, 0)
    plantStage:PivotTo(CFrame.new(newPlantPosition) * plantRotation)
end


-- get a plots plantSeedPrompt
local function getPlantSeedPrompt(plot)
    local plantpot = plot.plantpot
    local plantPrompt = plantpot.plantPotFront.plantSeedPrompt
    return plantPrompt
end


-- get a plots harvestPrompt
local function getHarvestPrompt(plot)
    local plantpot = plot.plantpot
    local harvestPrompt = plantpot.plantPotFront.harvestPrompt
    return harvestPrompt
end


-- start the plant prompt listener on a plot
function FarmingFunctions.startPlantPrompt(plot)
    -- get plant prompt
    local plantPrompt = getPlantSeedPrompt(plot)
    plantPrompt.Enabled = true
    -- disable harvest prompt
    local harvestPrompt = getHarvestPrompt(plot)
    harvestPrompt.Enabled = false
    -- connnect a listener to the prompt
    plantPrompt.Triggered:Connect(function(player)
        -- check players has at least one seed
        local leaderstats = player:FindFirstChild("leaderstats")
        local seedCounter = leaderstats:FindFirstChild("seedCount")
        if not seedCounter then
            print("you need a seed to plant a seed")
            return
        end
        local seedCount = seedCounter.Value
        if not (seedCount > 0) then
            print("you need a seed to plant a seed")
            return
        end
        -- take away seed
        seedCounter.Value -= 1
        DatastoreFunctions.saveSeedCount(player)
        -- disable plant prompt while growing
        plantPrompt.Enabled = false
        -- grow plant
        local plant = "Sunflower" -- MAKE THIS CHOOSABLE BY THE PLAYER LATER
        FarmingFunctions.growPlant(plot, plant)
        -- let player harves once grow has finished
        harvestPrompt.Enabled = true
    end)
end


-- start the harvest prompt listener on a plot
function FarmingFunctions.startHarvestPrompt(plot)
    -- get harvest prompt
    local harvestPrompt = getHarvestPrompt(plot)
    -- dissable plant prompt
    local plantPrompt = getPlantSeedPrompt(plot)
    plantPrompt.Enabled = false
    -- connect event listener
    harvestPrompt.Triggered:Connect(function (player)
        -- give player a plant
        local leaderstats = player:FindFirstChild("leaderstats")
        local plantCount = leaderstats:FindFirstChild("plantCount")
        if not plantCount then
            -- give plant counter
            DatastoreFunctions.givePlantCount(player)
            plantCount = leaderstats:FindFirstChild("plantCount")
        end
        plantCount.Value += 1
        -- reset the plant
        local plotPlantFolder = plot:FindFirstChild("Plant")
        print("hopefully this says the plant name: ", plotPlantFolder:GetAttribute("plant"))
        if not plotPlantFolder then return end
        clearPlant(plotPlantFolder)
        FarmingFunctions.startPlantPrompt(plot)
    end)
end


-- grow a plant in a plot
function FarmingFunctions.growPlant(plot, plantName)
    -- check plant name is a valid plant
    if not Functions.isInTable(plantNames, plantName) then return end

    -- store plant in a folder called Plant in plot
    local plotPlantFolder = plot:FindFirstChild("Plant")
    if not plotPlantFolder then
        plotPlantFolder = Instance.new("Folder")
        plotPlantFolder.Name = "Plant"
        plotPlantFolder.Parent = plot
    end
    -- set plant folder to have an attirube of the planted plant
    plotPlantFolder:SetAttribute("plant", plantName)
    -- get plant pot
    local plantpot = plot:FindFirstChild("plantpot")
    if not plantpot then return end
    -- get plant folder containing the plant stages
    local plantsFolder = game.ServerStorage.PlantStorage.Plants
    local plant = plantsFolder:FindFirstChild(plantName)
    -- change plant stage every second
    local STAGE_CHANGE_DELAY = 1
    local plantStages = plant:GetChildren()
    local plantStagesCount = #plantStages
    for i = 1, plantStagesCount do
        setPlantStage(plant, plantpot, i, plotPlantFolder)
        task.wait(STAGE_CHANGE_DELAY)
    end
    FarmingFunctions.startHarvestPrompt(plot)
end


function FarmingFunctions.startGiveSeedPart(plot)
    -- let me give myself seeds for testing
    local giveSeedPart = plot.farm.giveSeedPart
    local functionActive = false
    giveSeedPart.Touched:Connect(function(hit)
        if functionActive then return end
        functionActive = true
        local hitParent = hit.Parent
        local humanoid = hitParent:FindFirstChild("Humanoid")
        if (not humanoid) or (not (humanoid.Health > 0)) then
            functionActive = false
            return
        end
        -- get players seed count
        local Players = game:GetService("Players")
        local player = Players:GetPlayerFromCharacter(hitParent)
        local leaderstats = player:FindFirstChild("leaderstats")
        local playerSeedCount = leaderstats:FindFirstChild("seedCount")
        if not playerSeedCount then
            print("no seed count")
            DatastoreFunctions.giveSeedCount(player)
            functionActive = false
            return
        end
        -- increment it
        playerSeedCount.Value += 1
        DatastoreFunctions.saveSeedCount(player)
        functionActive = false
    end)
end



function FarmingFunctions.startGivePlantsPart(plot)
    -- let me give myself 10 plants for testing
    local givePlantsPart = plot.farm.givePlantsPart
    local functionActive = false
    givePlantsPart.Touched:Connect(function(hit)
        if functionActive then return end
        functionActive = true
        local hitParent = hit.Parent
        local humanoid = hitParent:FindFirstChild("Humanoid")
        if (not humanoid) or (not (humanoid.Health > 0)) then
            functionActive = false
            return
        end
        -- get players plant count
        local Players = game:GetService("Players")
        local player = Players:GetPlayerFromCharacter(hitParent)
        local leaderstats = player:FindFirstChild("leaderstats")
        local playerPlantCount = leaderstats:FindFirstChild("plantCount")
        if not playerPlantCount then
            DatastoreFunctions.givePlantCount(player)
            functionActive = false
            return
        end
        -- increment it
        playerPlantCount.Value += 10
        DatastoreFunctions.savePlantCount(player)
        functionActive = false
    end)
end


return FarmingFunctions