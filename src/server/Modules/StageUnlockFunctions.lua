local Players = game:GetService("Players")

local PlotManagementFunctions = require(script.Parent.plotManagementFunctions)
-- THIS FEATURE IS IN PROGRESS AND WILL BE ADDED IF I CONTINUE TO WORK ON THIS PROJECT NEXT WEEK

-- some functions to detect when a player tries to unlock a stage, check if they can and do it if they can
local StageUnlockFunctions = {}


-- get players most recent unlocked stage from stats or default of 1
local function GetPlayersUnlockedStage(Plot)
    -- get player
    local UserId = Plot:GetAttribute("PlayerId")
    local Player = Players:GetPlayerByUserId(UserId)
    local Stats = Player.Stats
    local UnlockedStageCounter = Stats:FindFirstChild("UnlockedStage")
    return UnlockedStageCounter and UnlockedStageCounter.Value or 1
end


-- dict of the price to unlock each stage
local StagePrices = {
    Stage2 = {Seeds = 1},
    Stage3 = {Plants = 1},
    Stage4 = {Plants = 3},
    Stage5 = {Juice = 1}
}


local function SetStageUnlockPrice(Plot)
    -- get players last unlocked stage
    local PlayersStageUnlocked = GetPlayersUnlockedStage(Plot)
    -- get prompt
    local UpgradeBoard = Plot.farm.UpgradeBoard
    local UnlockStagePrompt = UpgradeBoard.UnlockStagePart.UnlockStagePrompt
    -- set price of unlock
    local UnlockPrice = StagePrices["Stage" .. (PlayersStageUnlocked + 1)]
    if not UnlockPrice then
        -- maxed out stages
        -- add logic to disable upgrade button
        return
    end
    local UnlockPriceString = ""
    for Item, Amount in pairs(UnlockPrice) do
        if Amount > 0 then
            UnlockPriceString ..= Amount .. " " .. Item
            if Amount > 1 then
                UnlockPriceString ..= "s"
            end
        end
    end
    UnlockStagePrompt.ObjectText = UnlockPriceString
    return UnlockPrice
end

function StageUnlockFunctions.StartStageUnlockListener(Plot)
    local PlayersStageUnlocked = GetPlayersUnlockedStage(Plot)
    local UnlockPrice = SetStageUnlockPrice(Plot)
    local UpgradeBoard = Plot.farm.UpgradeBoard
    local UnlockStagePrompt = UpgradeBoard.UnlockStagePart.UnlockStagePrompt
    UnlockStagePrompt.Triggered:Connect(function(player)
        -- get players leaderstats
        local leaderstats = player.leaderstats
        -- check if player has stuff to buy upgrade
        for Item, Amount in UnlockPrice do
            local PlayersAmount = leaderstats:FindFirstChild(Item)
            if not PlayersAmount then return end
            if PlayersAmount.Value < Amount then
                print("You need " .. Amount .. " more " .. Item .. " s to buy this upgrade")
                return
            end
        end
        -- unlock stage
        local Stage = PlayersStageUnlocked + 1
        PlotManagementFunctions.loadStage(Plot, Stage)
        PlotManagementFunctions.removeAllSeeds(Plot)
        PlotManagementFunctions.spawnSeed(Plot)
        -- take stuff from player
        for Item, Amount in UnlockPrice do
            local PlayersAmount = leaderstats:FindFirstChild(Item)
            if not PlayersAmount then return end
            PlayersAmount.Value -= Amount
        end
        -- update players unlocked stage tracker
        PlayersStageUnlocked += 1
        -- update price
    end)
end


return StageUnlockFunctions
