-- handle logic of rebirths

-- get modules
local ServerScriptService = game:GetService("ServerScriptService")
local Modules = ServerScriptService.Server.Modules
local Info = require(Modules.Info)


RebirthFunctions = {}


-- increment a players rebirth counter
function RebirthFunctions.GiveRebirth(Player)
    local RebirthCounter = Info.GetRebirthCounter(Player)
    RebirthCounter.Value += 1
    print(RebirthCounter.Value)
end


return RebirthFunctions