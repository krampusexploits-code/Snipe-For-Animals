return function(State, Remotes, Shared, LP, Manager)
    local AfkUpgrade = Remotes:WaitForChild("AfkUpgrade")
    local AfkStation = require(Shared:WaitForChild("AfkStation"))

    local function nearStation()
        local stations = workspace:FindFirstChild("AfkStations")
        local char = LP.Character
        if not stations or not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local st = stations:GetChildren()[1]
        if st then
            char.HumanoidRootPart.CFrame = st:GetPivot() + Vector3.new(0, 5, 0)
            task.wait(0.3)
        end
    end

    task.spawn(function()
        while State._alive and task.wait(State.UpgradeDelay or 1.5) do
            if not State.AutoAfkUpgrade then continue end
            if State.BuyPriority == "Gun" and State.AutoGunBuy then continue end
            Manager.try("AfkUp", function()
                local money = LP:GetAttribute("Money") or 0
                local lvl = (LP:GetAttribute("AfkTargetLevel") or 0) + 1
                local nextLvl = AfkStation.Levels and AfkStation.Levels[lvl]
                if nextLvl and (nextLvl.Price or 0) <= money then
                    nearStation()
                    AfkUpgrade:FireServer()
                end
            end)
        end
    end)
end
