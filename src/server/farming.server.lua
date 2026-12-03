workspace = game:WaitForChild("Workspace")
local plusSeed = workspace:WaitForChild("plusSeed")
local DataStoreService = game:GetService("DataStoreService")
local seedCountStore = DataStoreService:GetDataStore("SeedCountStore")
local Players = game:GetService("Players")


-- give a player a int value with thier seed count
local function giveSeedCount(player)
    local leaderstats = player:WaitForChild("leaderstats")
    local seedCount = Instance.new("IntValue")
    seedCount.Name = "seedCount"
    seedCount.Parent = leaderstats
    seedCount.Value = pcall(function()
        return seedCountStore:GetAsync(player.UserId)
    end) or 0
end

-- give player thier seed cont when they join
Players.PlayerAdded:Connect(giveSeedCount)

-- save players seed count to datastore
local function saveSeedCount(player)
    local seedCount = player:FindFirstChild("seedCount")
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
local debounce = false
plusSeed.AncestryChanged:Connect(function(hit)
    if not debounce then
        debounce = true
        local hitParent = hit.Parent
        local humanoid = hitParent.Character:FindFirstChild("Humanoid")
        if humanoid then
            if not humanoid:FindFirstChild("HumanoidRootPart").Health > 0 then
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
            debounce = false
        end
    end
end)








