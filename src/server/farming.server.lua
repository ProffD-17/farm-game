local workspace = game:WaitForChild("Workspace")
local DataStoreService = game:GetService("DataStoreService")
local seedCountStore = DataStoreService:GetDataStore("SeedCountStore")
local Players = game:GetService("Players")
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

-- give player thier seed cont when they join
Players.PlayerAdded:Connect(giveSeedCount)

-- save players seed count to datastore
local function saveSeedCount(player)
    local leaderstats = player:WaitForChild("leaderstats")
    local seedCount = leaderstats:FindFirstChild("seedCount")
    if not seedCount then
        giveSeedCount(player)
        return
    end
    seedCount = seedCount.Value
    local success, error = pcall(function()
        seedCountStore:SetAsync(player.UserId, seedCount)
    end)
    if not success then
        warn("Seed count not saved for " .. player.Name)
    end
end

-- give player + 1 seed when they touch seed at the end of obby
local plusSeed = workspace:WaitForChild("plusSeed")
local debounce = false
plusSeed.Touched:Connect(function(hit)
    print("hit pre debounce")
    if not debounce then
        print("hit seed and function running")
        debounce = true
        local hitParent = hit.Parent
        local humanoid = hitParent:FindFirstChild("Humanoid")
        if not humanoid then return end
        if not (humanoid.Health > 0) then
            debounce = false
            return
        end
        local player = game.Players:GetPlayerFromCharacter(hitParent)
        local playerSeedCount = player:FindFirstChild("seedCount")
        if not playerSeedCount then
            giveSeedCount(player)
            debounce = false
            return
        end
        playerSeedCount += 1
        saveSeedCount(player)
        Functions.teleportToLastCheckpoint(player)
        debounce = false
    end
end)








