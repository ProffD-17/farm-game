local Players = game:GetService("Players")

local ServerScriptService = game:GetService("ServerScriptService")
local SeedFunctions = require(script.Parent.SeedFunctions)
local Modules = ServerScriptService.Server.Modules
local PlotManagementFunctions = require(Modules.plotManagementFunctions)
local Functions = require(Modules.Functions)
local DatastoreFunctions = require(Modules.datastoreFunctions)
local StageFunctions = require(Modules.StageFunctions)


-- some functions to detect when a player tries to unlock a stage, check if they can and do it if they can
local StageUnlockFunctions = {}


-- get players most recent unlocked stage from stats or default of 1
function StageUnlockFunctions.GetPlayersUnlockedStage(Plot)
    -- TODO change this to use new function
    -- get player
    local UserId = Plot:GetAttribute("PlayerId")
    local Player = Players:GetPlayerByUserId(UserId)
    local Stats = Player:FindFirstChild("Stats")
    if not Stats then
        DatastoreFunctions.GiveStagesUnlockedCounter(Player)
        Stats = Player:FindFirstChild("Stats")
    end
    local UnlockedStageCounter = Stats:FindFirstChild("UnlockedStage")
    return UnlockedStageCounter and UnlockedStageCounter.Value or 1
end

-- get the counter value that keeps track of the players unlocked stage
local function GetPlayersUnlockedStageCounter(Plot)
    -- TODO change this to use new function
    -- get player
    local UserId = Plot:GetAttribute("PlayerId")
    local Player = Players:GetPlayerByUserId(UserId)
    local Stats = Player:FindFirstChild("Stats")
    if not Stats then
        DatastoreFunctions.GiveStagesUnlockedCounter(Player)
        Stats = Player:FindFirstChild("Stats")
    end
    local UnlockedStageCounter = Stats:FindFirstChild("UnlockedStage")
    return UnlockedStageCounter
end


-- dict of the price to unlock each stage
local StagePrices = {
    Stage2 = {Seeds = 1},
    Stage3 = {Plants = 1},
    Stage4 = {Plants = 3},
    Stage5 = {Juice = 1}
}


-- check if the plots got all the stages unlocked
function StageUnlockFunctions.StageUnlockMaxed(Plot)
    local StagesFolder = game.ServerStorage.PlotStorage.Stages
    local Stages = StagesFolder:GetChildren()
    local StageCount = #Stages
    local PlayersUnlockedStage = StageUnlockFunctions.GetPlayersUnlockedStage(Plot)
    if PlayersUnlockedStage >= StageCount then
        return true
    end
    return false
end


-- set the object text of the upgrade stage prompt to the price of the next stage unlock
local function SetStageUnlockPrice(Plot)
    -- get players last unlocked stage
    local PlayersStageUnlocked = StageUnlockFunctions.GetPlayersUnlockedStage(Plot)
    -- get prompt
    local UpgradeBoard = Plot.farm.UpgradeBoard
    local UnlockStagePrompt = UpgradeBoard.UnlockStagePart.UnlockStagePrompt
    -- set to maxed if no more stages
    if StageUnlockFunctions.StageUnlockMaxed(Plot) then
        UnlockStagePrompt.ObjectText = "Maxed"
        return
    end
    -- set price of unlock
    local UnlockPrice = StagePrices["Stage" .. (PlayersStageUnlocked + 1)]
    if not UnlockPrice then return end
    local UnlockPriceString = ""
    for Item, Amount in pairs(UnlockPrice) do
        if Amount > 0 then
            UnlockPriceString ..= Amount .. " " .. Item
        end
    end
    UnlockStagePrompt.ObjectText = UnlockPriceString
    return UnlockPrice
end


function StageUnlockFunctions.StartStageUnlockListener(Plot)
    if StageUnlockFunctions.StageUnlockMaxed(Plot) then
        -- disable prompt
        SetStageUnlockPrice(Plot)
        return
    end
    local PlayersStageUnlocked = StageUnlockFunctions.GetPlayersUnlockedStage(Plot)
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
        print("Unlocking stage " .. Stage)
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
        local PlayersStageUnlockedCounter = GetPlayersUnlockedStageCounter(Plot)
        PlayersStageUnlockedCounter.Value += 1
        -- update price
        SetStageUnlockPrice(Plot)
    end)
end


local function RemoveAllStages(Plot)
    local StagesFolder = Plot:FindFirstChild("Stages")
    local Stages = StagesFolder:GetChildren()
    for _, Stage in ipairs(Stages) do
        Stage:Destroy()
    end
end


-- reset a players stages to just the first one
function StageUnlockFunctions.ResetStageProgress(Plot)
    -- reset stage counter
    local UnlockedStageCounter = GetPlayersUnlockedStageCounter(Plot)
    UnlockedStageCounter.Value = 1
    -- delet all stages
    RemoveAllStages(Plot)
    -- load in all of the players stages
    for StageNumber = 1, UnlockedStageCounter.Value do
        PlotManagementFunctions.loadStage(Plot, StageNumber)
    end
    -- reset checkpoint
    local Player = PlotManagementFunctions.PlayerFromPlot(Plot)
    Player.leaderstats.Checkpoint.Value = 0
    Functions.teleportToLastCheckpoint(Player)
    -- respawn the seed
    PlotManagementFunctions.removeAllSeeds(Plot)
    PlotManagementFunctions.spawnSeed(Plot)
    SeedFunctions.startSeed(Plot)
end


-- load all the stages the owner of the plot has unlocked
function StageUnlockFunctions.LoadUnlockedStages(Plot)
    local LastUnlockedStage = StageUnlockFunctions.GetPlayersUnlockedStage(Plot)
    for StageNumber = 1, LastUnlockedStage do
        StageFunctions.loadStage(Plot, StageNumber)
    end
end

return StageUnlockFunctions
