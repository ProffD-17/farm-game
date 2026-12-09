local PlotManagementFunctions = require(game.ServerScriptService.Server.Modules.plotManagementFunctions)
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


local plantNames = {}
local function populatePlantNames()
    local plants = game.ServerStorage.PlantStorage.Plants:GetChildren()
    for _, plant in plants do
        table.insert(plantNames, plant.Name)
    end
end
populatePlantNames()
print(plantNames)



function FarmingFunctions.growPlant(plot, plantName)
    
end


return FarmingFunctions