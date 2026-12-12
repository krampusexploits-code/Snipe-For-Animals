-- Auto Farm/Pen upgrade
return function(State, Remotes, Shared, LP)
    local FarmUpgrade = Remotes:WaitForChild("FarmUpgrade")
    local Farm = require(Shared:WaitForChild("Farm"))
    local function money()
        return LP:GetAttribute("Money") or 0
    end
    task.spawn(function()
        while State._alive and task.wait(State.UpgradeDelay) do
            if State.AutoFarmUpgrade then
                local plot = Farm.plotOf(LP.UserId)
                if plot then
                    local lvl = plot:GetAttribute("Level") or 1
                    local price = Farm.Prices[lvl + 1]
                    if price and money() >= price then
                        pcall(function()
                            FarmUpgrade:FireServer()
                        end)
                    end
                end
            end
        end
    end)
end
