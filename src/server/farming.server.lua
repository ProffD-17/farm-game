-- get services
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")


-- PLAYER GETTING SEEDS LOGIC
-- get seed count datastore
local seedCountStore = DataStoreService:GetDataStore("SeedCountStore")
-- get functions from module script
local Functions = require(game.ServerScriptService.Server.Modules.Functions)

-- give a player a int value with thier seed count
local function giveSeedCount(player)
    local leaderstats = player:WaitForChild("leaderstats")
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

-- give player thier seed count when they join or a new one if they dont have one
Players.PlayerAdded:Connect(giveSeedCount)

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

local plantpot = workspace:WaitForChild("plantPot")
local plantpotDirt = plantpot:WaitForChild("plantPotDirt")
local plantPrompt = plantpotDirt:WaitForChild("plantSeedPrompt")
plantPrompt.Triggered:Connect(function(player)
    print(player.Name .. " touched me")
end)




