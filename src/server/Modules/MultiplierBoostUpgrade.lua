-- get info module
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)


-- add upgrade to let user spend rebirths to buy 5 min 2x multiplier for everything

MultiplierBoostFunctions = {}

-- start event listener on buy prompt
function MultiplierBoostFunctions.StartBuyPromptListener(Plot)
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
        -- handle plurals
        if Amount > 1 then
            BoostCost ..= "s"
        end
    end
    -- set object text as cost
    BuyPrompt.ObjectText = BoostCost
    BuyPrompt.Triggered:Connect(function(Player)
        print("Clicked")
        -- check if player has multiplier boost active in stats
        -- update players multiplier active value in stats
        -- use task.delay to make it false after 1 min
        -- update the cost
    end)
end


return MultiplierBoostFunctions