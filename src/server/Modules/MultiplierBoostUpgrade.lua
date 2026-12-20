-- get info module
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)


-- add upgrade to let user spend rebirths to buy 5 min 2x multiplier for everything

MultiplierBoostFunctions = {}

-- start event listener on buy prompt
function MultiplierBoostFunctions.StartBuyPromptListener(Plot)
    MultiplierBoostFunctions.ActivateBuyBoostPrompt(Plot)
    local BuyPrompt = Info.GetBuyMultiplierBoostPrompt(Plot)
    -- set object text to cost
    local BoostCost = ""
    -- add everything in multiplier boost cost to a str formated as a list
    for Item, Amount in Info.MultiplierBoostCost do
        -- format as list
        if string.len(BoostCost) > 0 then
            BoostCost ..= ", "
        end
        BoostCost ..= Amount .. " " .. Item
    end
    -- set object text as cost
    BuyPrompt.ObjectText = BoostCost
    BuyPrompt.Triggered:Connect(function(Player)
        -- check if player has multiplier boost active in stats
        if Info.MultiplierBoostActive(Player) then return end
        -- check player can afford and take items from them
        -- check
        for Item, Amount in Info.MultiplierBoostCost do
            local PlayersAmountOfItem
            if Item == "Plants" or Item == "Juice" or Item == "Seeds" then
                -- in leaderstats
                PlayersAmountOfItem = Player.leaderstats:FindFirstChild(Item).Value
            else
                -- in stats
                PlayersAmountOfItem = Player.Stats:FindFirstChild(Item).Value
            end
            if PlayersAmountOfItem < Amount then return end
        end
        -- take
        for Item, Amount in Info.MultiplierBoostCost do
            if Item == "Plants" or Item == "Juice" or Item == "Seeds" then
                -- in leaderstats
                Player.leaderstats:FindFirstChild(Item).Value -= Amount
            else
                -- in stats
                Player.Stats:FindFirstChild(Item).Value -= Amount
            end
        end

        -- dont let player buy twice at once
        MultiplierBoostFunctions.DeactivateBuyBoostPrompt(Plot)
        -- update players multiplier active value in stats
        Info.GetMultiplierBoostActiveBool(Player).Value = true
        -- use task.delay to make it false after 1 min
        task.delay(Info.MULTIPLIER_BOOST_DURATION, function()
            Info.GetMultiplierBoostActiveBool(Player).Value = false
            MultiplierBoostFunctions.ActivateBuyBoostPrompt(Plot)
        end)
        -- update the cost
        -- not going to do this yet but might make it more expensive the more you use it or make it upgradable like better multiplier or longer duration
    end)
end


-- enable/disable the multiplier boost prompt
function MultiplierBoostFunctions.ActivateBuyBoostPrompt(Plot)
    local Prompt = Info.GetBuyMultiplierBoostPrompt(Plot)
    Prompt.Enabled = true
end

function MultiplierBoostFunctions.DeactivateBuyBoostPrompt(Plot)
    local Prompt = Info.GetBuyMultiplierBoostPrompt(Plot)
    Prompt.Enabled = false
end


return MultiplierBoostFunctions