local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Functions = require(Modules.Functions)
local DatastoreFunctions = require(Modules.datastoreFunctions)
local Info = require(Modules.Info)


local FarmingFunctions = {}

-- get seed from plot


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


-- switch between plant and harvest prompt without adding a new event listener
function FarmingFunctions.ActivatePlantPrompt(Plot)
    -- enable plant prompt
    local plantPrompt = Info.getPlantSeedPrompt(Plot)
    plantPrompt.Enabled = true
    -- disable harvest prompt
    local harvestPrompt = Info.getHarvestPrompt(Plot)
    harvestPrompt.Enabled = false
end


function FarmingFunctions.ActivateHarvestPrompt(Plot)
    -- disable plant prompt
    local plantPrompt = Info.getPlantSeedPrompt(Plot)
    plantPrompt.Enabled = false
    -- enable harvest prompt
    local harvestPrompt = Info.getHarvestPrompt(Plot)
    harvestPrompt.Enabled = true
end


-- start the plant prompt listener on a plot
function FarmingFunctions.startPlantPrompt(Plot)
    FarmingFunctions.ActivatePlantPrompt(Plot)
    -- connnect a listener to the prompt
    local plantPrompt = Info.getPlantSeedPrompt(Plot)
    plantPrompt.Triggered:Connect(function(player)
        -- check players has at least one seed
        local leaderstats = player:FindFirstChild("leaderstats")
        local seedCounter = leaderstats:FindFirstChild("Seeds")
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
        -- disable plant prompt while growing
        plantPrompt.Enabled = false
        -- grow plant
        local plant = Info.GetPlayersPlant(player)
        FarmingFunctions.growPlant(Plot, plant)
        -- let player harves once grow has finished
        FarmingFunctions.ActivateHarvestPrompt(Plot)
    end)
end


-- start the harvest prompt listener on a plot
function FarmingFunctions.startHarvestPrompt(Plot)
    FarmingFunctions.ActivateHarvestPrompt(Plot)
    -- connect event listener
    local harvestPrompt = Info.getHarvestPrompt(Plot)
    harvestPrompt.Triggered:Connect(function (Player)
        -- give player a plant
        local leaderstats = Player:FindFirstChild("leaderstats")
        local plantCount = leaderstats:FindFirstChild("Plants")
        if not plantCount then
            -- give plant counter
            DatastoreFunctions.givePlantCount(Player)
            plantCount = leaderstats:FindFirstChild("Plants")
        end
        plantCount.Value += math.round(1 * Info.GetPlantMultiplier(Player))
        -- reset the plant
        local PlotPlantFolder = Plot:FindFirstChild("Plant")
        print("hopefully this says the plant name: ", PlotPlantFolder:GetAttribute("plant"))
        if not PlotPlantFolder then return end
        clearPlant(PlotPlantFolder)
        FarmingFunctions.ActivatePlantPrompt(Plot)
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
    local plantpot = plot.farm:FindFirstChild("plantpot")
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
    FarmingFunctions.ActivateHarvestPrompt(plot)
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
        local playerSeedCount = leaderstats:FindFirstChild("Seeds")
        if not playerSeedCount then
            print("no seed count")
            DatastoreFunctions.giveSeedCount(player)
            functionActive = false
            return
        end
        -- increment it
        playerSeedCount.Value += 1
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
        local playerPlantCount = leaderstats:FindFirstChild("Plants")
        if not playerPlantCount then
            DatastoreFunctions.givePlantCount(player)
            functionActive = false
            return
        end
        -- increment it
        playerPlantCount.Value += 10
        functionActive = false
    end)
end


-- update the plant multiplier
function FarmingFunctions.UpdatePlantMultiplier(Player)
    local PlantMultiplierCounter = Info.GetPlantMultiplierCounter(Player)
    local Rebirths = Info.GetRebirths(Player)
    PlantMultiplierCounter.Value = Info.CalcPlantMultiplier(Rebirths)
end


return FarmingFunctions