-- update the multiplier boost timer gui
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

-- get multiplier boost timer
local PlayerGui = Player:WaitForChild("PlayerGui")
local MainGui = PlayerGui:WaitForChild("MainGui")
print("found main gui")
local MultiplierBoostTimer = MainGui:WaitForChild("MultiplierBoostTimer")
-- make invisible to start
MultiplierBoostTimer.Visible = false

-- get players time left on multiplier
local Stats = Player:WaitForChild("Stats")
local MultiplierBoostTimeLeft = Stats:WaitForChild("MultiplierBoostTimeLeft")

-- update gui on time left being changed
MultiplierBoostTimeLeft.Changed:Connect(function()
    print("Timer value changed")
    local TimeLeft = MultiplierBoostTimeLeft.Value
    if TimeLeft <= 0 then
        -- hide gui because timer ended
        MultiplierBoostTimer.Visible = false
        return
    end
    MultiplierBoostTimer.Visible = true
    MultiplierBoostTimer.Text = MultiplierBoostTimeLeft.Value .. "s left of boost"
end)
