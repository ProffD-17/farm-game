-- all the functions that do something to or with the seed

local ServerStorage = game:GetService("ServerStorage")

local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Functions = require(Modules.Functions)
local DatastoreFunctions = require(Modules.datastoreFunctions)
local Info = require(Modules.Info)


local SeedFunctions = {}

-- as players progress through the game they should get more seeds for completing the obby. The more stages in the obby, the more seeds they get
local StageSeedRewards = {1, 3, 5, 10} -- UPDATE IF MORE STAGES ARE ADDED, CURRENT LIMIT 4





-- start touch listener for seed for a plot
function SeedFunctions.startSeed(Plot)
    -- GETTING SEEDS LOGIC - give Player + 1 seed when they touch seed at the end of obby
    -- get seed
    local Seed = Info.SeedFromPlot(Plot)
    if not Seed then
        warn("no Seed for plot: " .. Plot.Name)
        return
    end
    -- FunctionActive so they only trigger it one time when they touch it
    local FunctionActive = false
    Seed.Touched:Connect(function(hit) 
        -- dont do function if it is currently running
        if FunctionActive then return end
        -- set status of function to running
        FunctionActive = true
        -- check it is an alive Player that hit the Seed
        local HitParent = hit.Parent
        local Humanoid = HitParent:FindFirstChild("Humanoid")
        if (not Humanoid) or (not (Humanoid.Health > 0)) then
            FunctionActive = false
            return
        end
        -- make Seed and text dissapear and not touchable so it looks like it was collected
        Seed.CanCollide = false
        Seed.Transparency = 1
        Seed.getSeedBillboard.Enabled = false

        -- get Players Seed count
        local Player = game.Players:GetPlayerFromCharacter(HitParent)
        local Leaderstats = Player:FindFirstChild("leaderstats")
        local PlayerSeedCount = Leaderstats:FindFirstChild("Seeds")
        if not PlayerSeedCount then
            print("no Seed count")
            DatastoreFunctions.giveSeedCount(Player)
            FunctionActive = false
            return
        end
        -- check what stage this seed is from
        local Stats = Player:FindFirstChild("Stats")
        local SeedStage = Stats.UnlockedStage.Value
        -- increment it
        PlayerSeedCount.Value += StageSeedRewards[SeedStage] * Info.MultiplierBoostMultiplier(Player)

        Functions.resetProgress(Player)
        -- make Seed visible again
        Seed.CanCollide = true
        Seed.Transparency = 0
        Seed.getSeedBillboard.Enabled = true

        FunctionActive = false
    end)
end


-- remove all of the seeds from a plot recursivly even though there should only be one seed per plot
function SeedFunctions.removeAllSeeds(plot)
    local seed = plot:FindFirstChild("plusSeed")
    if not seed then return end
    seed:Destroy()
    SeedFunctions.removeAllSeeds(plot)
end

-- place a seed on the last checkpoint of the stage
function SeedFunctions.spawnSeed(plot)
    -- calculate position of seed
    local lastCheckpoint = Info.findLastCheckpoint(plot)
    if not lastCheckpoint then
        warn("No checkpoints")
        return
    end
    local lastCheckpointCFrame = lastCheckpoint.CFrame
    local heightOffset = Vector3.new(0, 3, 0)
    local seedCFrame = lastCheckpointCFrame + heightOffset
    -- make seed
    local seed = ServerStorage.PlotStorage.plusSeed
    local newSeed = seed:Clone()
    newSeed.Parent = plot
    newSeed.CFrame = seedCFrame
    newSeed.Name = "plusSeed"
end

return SeedFunctions