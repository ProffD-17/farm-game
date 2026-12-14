local ServerScriptService = game:GetService("ServerScriptService")
local SeedFunctions = require(script.Parent.SeedFunctions)
local Modules = ServerScriptService.Server.Modules
local Functions = require(Modules.Functions)
local Info = require(Modules.Info)
local StageFunctions = require(Modules.StageFunctions)


-- some functions to detect when a player tries to unlock a stage, check if they can and do it if they can
local StageUnlockFunctions = {}







-- dict of the price to unlock each stage
local StagePrices = {
    Stage2 = {Seeds = 1},
    Stage3 = {Plants = 1},
    Stage4 = {Plants = 3},
    Stage5 = {Juice = 1}
}





-- set the object text of the upgrade stage prompt to the price of the next stage unlock
local function SetStageUnlockPrice(Plot)
    -- get players last unlocked stage
    local PlayersStageUnlocked = Info.GetPlayersUnlockedStage(Plot)
    -- get prompt
    local UpgradeBoard = Plot.farm.UpgradeBoard
    local UnlockStagePrompt = UpgradeBoard.UnlockStagePart.UnlockStagePrompt
    -- set to maxed if no more stages
    if Info.StageUnlockMaxed(Plot) then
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


local function UnlockStage(Player, Plot)
    -- make sure player isnt upgrading past the max
    if Info.StageUnlockMaxed(Plot) then return end
    local UnlockPrice = SetStageUnlockPrice(Plot)
    -- get players leaderstats
    local leaderstats = Player.leaderstats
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
    local PlayersStageUnlocked = Info.GetPlayersUnlockedStage(Plot)
    local Stage = PlayersStageUnlocked + 1
    print("Unlocking stage " .. Stage)
    StageFunctions.loadStage(Plot, Stage)
    SeedFunctions.removeAllSeeds(Plot)
    SeedFunctions.spawnSeed(Plot)
    SeedFunctions.startSeed(Plot)
    -- take stuff from player
    for Item, Amount in UnlockPrice do
        local PlayersAmount = leaderstats:FindFirstChild(Item)
        if not PlayersAmount then return end
        PlayersAmount.Value -= Amount
    end
    -- update players unlocked stage tracker
    local PlayersStageUnlockedCounter = Info.GetPlayersUnlockedStageCounter(Plot)
    PlayersStageUnlockedCounter.Value += 1
    -- update price
    SetStageUnlockPrice(Plot)
end

function StageUnlockFunctions.StartStageUnlockListener(Plot)
    if Info.StageUnlockMaxed(Plot) then
        -- disable prompt
        SetStageUnlockPrice(Plot)
        return
    end
    SetStageUnlockPrice(Plot)
    local UpgradeBoard = Plot.farm.UpgradeBoard
    local UnlockStagePrompt = UpgradeBoard.UnlockStagePart.UnlockStagePrompt
    UnlockStagePrompt.Triggered:Connect(function(Player)
        UnlockStage(Player, Plot)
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
    local UnlockedStageCounter = Info.GetPlayersUnlockedStageCounter(Plot)
    UnlockedStageCounter.Value = 1
    -- delet all stages
    RemoveAllStages(Plot)
    -- load in all of the players stages
    for StageNumber = 1, UnlockedStageCounter.Value do
        StageFunctions.loadStage(Plot, StageNumber)
    end
    -- reset checkpoint
    local Player = Info.PlayerFromPlot(Plot)
    Player.leaderstats.Checkpoint.Value = 0
    Functions.teleportToLastCheckpoint(Player)
    -- respawn the seed
    SeedFunctions.removeAllSeeds(Plot)
    SeedFunctions.spawnSeed(Plot)
    SeedFunctions.startSeed(Plot)
end


-- load all the stages the owner of the plot has unlocked
function StageUnlockFunctions.LoadUnlockedStages(Plot)
    local LastUnlockedStage = Info.GetPlayersUnlockedStage(Plot)
    for StageNumber = 1, LastUnlockedStage do
        StageFunctions.loadStage(Plot, StageNumber)
    end
end

return StageUnlockFunctions
