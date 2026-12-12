-- THIS FEATURE IS IN PROGRESS AND WILL BE ADDED IF I CONTINUE TO WORK ON THIS PROJECT NEXT WEEK

-- some functions to detect when a player tries to unlock a stage, check if they can and do it if they can
local StageUnlockFunctions = {}


-- update this to be stored in datastore later
local PlayersStageUnlocked = 1


-- dict of the price to unlock each stage
local StagePrices = {
    Stage1 = {Seeds = 1},
    Stage2 = {Plants = 1},
    Stage3 = {Plants = 3},
    Stage4 = {Juice = 1}
}


function StageUnlockFunctions.StartStageUnlockListener(plot)
    -- get prompt
    local UpgradeBoard = plot.farm.UpgradeBoard
    local UnlockStagePrompt = UpgradeBoard.UnlockStagePart.UnlockStagePrompt
    -- set price of unlock
    local UnlockPrice = StagePrices["Stage" .. PlayersStageUnlocked]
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
    UnlockStagePrompt.Triggered:Connect(function(player)
        -- get price of unlock
        -- get players leaderstats
        -- check if player has stuff to buy upgrade
        -- unlock stage
        -- take stuff from player
        -- update price
    end)
end


return StageUnlockFunctions
