-- get services
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")


-- PLAYER GETTING SEEDS LOGIC
-- get seed count datastore
local seedCountStore = DataStoreService:GetDataStore("SeedCountStore")
-- plant count datastore
local plantCountStore = DataStoreService:GetDataStore("PlantCountStore")
-- get functions from module script
local Functions = require(game.ServerScriptService.Server.Modules.Functions)
local CheckpointDatastoreFunctions = require(game.ServerScriptService.Server.Modules.checkpointDatastoreFunctions)

-- give a player a seedCount int value in leaderstats
local function giveSeedCount(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local seedCount = Instance.new("IntValue")
    seedCount.Name = "seedCount"
    seedCount.Parent = leaderstats
    local success, seedCountFromDatastore = pcall(function()
        return seedCountStore:GetAsync(player.UserId)
    end)
    if (not success) or (not seedCountFromDatastore) then
        seedCount.Value = 0
    else
        seedCount.Value = seedCountFromDatastore
    end
end

-- give a player a plantCount int value in leaderstats
local function givePlantCount(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local plantCount = Instance.new("IntValue")
    plantCount.Name = "plantCount"
    plantCount.Parent = leaderstats
    local success, plantCountFromDatastore = pcall(function()
        return plantCountStore:GetAsync(player.UserId)
    end)
    if (not success) or (not plantCountFromDatastore) then
        plantCount.Value = 0
    else
        plantCount.Value = plantCountFromDatastore
    end
end

-- give a player a int value with thier seed count and plant count and thier checkpoint
local function giveLeaderstats(player)
    -- make leaderstats
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    -- give player leaderstats
    leaderstats.Parent = player
    giveSeedCount(player)
    CheckpointDatastoreFunctions.givePlayerCheckpoint(player)
    givePlantCount(player)
end


-- give player thier seed count when they join or a new one if they dont have one and plantCount
Players.PlayerAdded:Connect(giveLeaderstats)

-- save players seed count to datastore
local function saveSeedCount(player)
    local leaderstats = player:WaitForChild("leaderstats")
    local seedCount = leaderstats:FindFirstChild("seedCount")
    if not seedCount then
        giveSeedCount(player)
        seedCount = leaderstats:FindFirstChild("seedCount")
    end
    seedCount = seedCount.Value
    local success, error = pcall(function()
        seedCountStore:SetAsync(player.UserId, seedCount)
    end)
    if not success then
        warn(error)
    end
end

-- give player + 1 seed when they touch seed at the end of obby
-- store players that have touched the seed in the last 10 secs and therefore are on cooldown

-- get seed object
local workspace = game:WaitForChild("Workspace")
local plusSeed = workspace:WaitForChild("plusSeed")
-- functionActive so they only trigger it one time when they touch it
local functionActive = false
plusSeed.Touched:Connect(function(hit)
    
    -- dont do function if it is currently running
    if functionActive then return end
    -- set status of function to running
    functionActive = true
    -- check it is and alive player that hit the seed
    local hitParent = hit.Parent
    local humanoid = hitParent:FindFirstChild("Humanoid")
    if (not humanoid) or (not (humanoid.Health > 0)) then
        functionActive = false
        return
    end
    -- make seed and text dissapear and not touchable so it looks like it was collected
    plusSeed.CanCollide = false
    plusSeed.Transparency = 1
    plusSeed.getSeedBillboard.Enabled = false

    -- get players seed count
    local player = game.Players:GetPlayerFromCharacter(hitParent)
    local leaderstats = player:FindFirstChild("leaderstats")
    local playerSeedCount = leaderstats:FindFirstChild("seedCount")
    if not playerSeedCount then
        print("no seed count")
        giveSeedCount(player)
        functionActive = false
        return
    end
    -- increment it
    playerSeedCount.Value += 1
    saveSeedCount(player)

    Functions.resetProgress(player)
    -- make seed visible again
    plusSeed.CanCollide = true
    plusSeed.Transparency = 0
    plusSeed.getSeedBillboard.Enabled = true

    functionActive = false
end)


-- PLANTING SEED LOGIC
-- set a plant to be visible
local function setPlantVisible(plant)
    -- if plant is a model set the individual parts to visible
    if plant.ClassName == "Model" then
        local parts = plant:GetChildren()
        for _, part in parts do
            part.Transparency = 0
            part.CanCollide = true
        end
        return
    end
    plant.Transparency = 0
    plant.CanCollide = true
end

-- set a plant to be invisible
local function setPlantInvisible(plant)
    -- if plant is a model set the individual parts to invisible
    if plant.ClassName == "Model" then
        local parts = plant:GetChildren()
        for _, part in parts do
            part.Transparency = 1
            part.CanCollide = false
        end
        return
    end
    plant.Transparency = 1
    plant.CanCollide = false
end

-- set a plant to be visible and the rest to be invisible based on a number input
local function setPlant(plantNumber)
    -- get plants
    local plantsFolder = workspace:FindFirstChild("Plants")
    local plants = plantsFolder:GetChildren()
    -- validate inputs
    if plantNumber > #plants or plantNumber <= 0 then return end
    -- find selected plant and set it to invisible but set the others to invisible
    for _, plant in plants do
        if plant.Name == "plant" .. plantNumber then
            setPlantVisible(plant)
        else
            setPlantInvisible(plant)
        end
    end
end


local plantpot = workspace:WaitForChild("plantPot")
local plantpotFront = plantpot:WaitForChild("plantPotFront")
local plantPrompt = plantpotFront:WaitForChild("plantSeedPrompt")
local harvestPrompt = plantpotFront:WaitForChild("harvestPrompt")
harvestPrompt.Enabled = false

-- make the plant appear to grow by changing its stage
local function growPlant()
    plantPrompt.Enabled = false
    local plantStages = #workspace:FindFirstChild("Plants"):GetChildren()
    for i = 1, plantStages do
        setPlant(i)
        task.wait(1)
    end
    -- when plant is grown take away option to plant and give option to harvest
    harvestPrompt.Enabled = true
end

-- grow plant when seed is planted if player has a seed

plantPrompt.Triggered:Connect(function(player)
    -- check players seeds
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
    seedCounter.Value -= 1
    saveSeedCount(player)
    growPlant()
end)

-- reset plant to plantable and no stage visible
local function resetPlant()
    local plantStages = workspace:FindFirstChild("Plants"):GetChildren()
    for _, plant in plantStages do
        setPlantInvisible(plant)
    end
    harvestPrompt.Enabled = false
    plantPrompt.Enabled = true
end

resetPlant()

-- handle player harvesting fully grown plant
harvestPrompt.Triggered:Connect(function(player)
    resetPlant()
    local leaderstats = player:FindFirstChild("leaderstats")
    local plantCount = leaderstats:FindFirstChild("plantCount")
    plantCount.Value += 1
end)


-- REMOVE BEFORE FINAL GAME
-- let me reset my seeds for testing
local resetSeedsPart = workspace:WaitForChild("resetSeeds")
resetSeedsPart.Touched:Connect(function(hit)
    local hitParent = hit.Parent
    local humanoid = hitParent:FindFirstChild("Humanoid")
    if humanoid and humanoid.Health > 0 then
        local player = Players:GetPlayerFromCharacter(hitParent)
        local leaderstats = player:FindFirstChild("leaderstats")
        local seedCounter = leaderstats:FindFirstChild("seedCount")
        seedCounter.Value = 0
    end
end)