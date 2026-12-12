-- Auto AFK Station upgrade
return function(State, Remotes, Shared, LP)
    local AfkUpgrade = Remotes:WaitForChild("AfkUpgrade")
    local AfkStation = require(Shared:WaitForChild("AfkStation"))
    local function money()
        return LP:GetAttribute("Money") or 0
    end
    local function currentLevel()
        return LP:GetAttribute("AfkTargetLevel") or 1
    end
    task.spawn(function()
        while State._alive and task.wait(State.UpgradeDelay) do
            if State.AutoAfkUpgrade and currentLevel() < State.TargetAfk then
                local nextLvl = AfkStation.Levels[currentLevel() + 1]
                if nextLvl and money() >= (nextLvl.Price or math.huge) then
                    pcall(function()
                        AfkUpgrade:FireServer()
                    end)
                end
            end
        end
    end)
end
