return function(State, Remotes, Shared, LP, Manager)
    local AfkBoost = Remotes:WaitForChild("AfkBoost")

    local function standAtStation()
        local stations = workspace:FindFirstChild("AfkStations")
        if not stations then return end
        local char = LP.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local hrp = char.HumanoidRootPart
        local best, bestDist = nil, math.huge
        for _, st in ipairs(stations:GetChildren()) do
            local pos = st:GetPivot().Position
            local d = (pos - hrp.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = st
            end
        end
        if best then
            hrp.CFrame = best:GetPivot() + Vector3.new(0, 5, 0)
            task.wait(0.4)
        end
    end

    task.spawn(function()
        while State._alive and task.wait(State.TrainDelay or 2) do
            if not State.AutoTrain then continue end
            local should = true
            if State.Priority == "Auto" then
                local ScopeReach = require(Shared:WaitForChild("ScopeReach"))
                local edge = 0
                pcall(function()
                    edge = ScopeReach.edge(ScopeReach.zoomOf(LP)) or 0
                end)
                local farm = LP:GetAttribute("FarmLevel") or 1
                local afk = LP:GetAttribute("AfkTargetLevel") or 0
                local thresh = 300 + farm * 150 + afk * 40
                should = edge < thresh
            elseif State.Priority == "Hunt" then
                should = false
            end
            if not should then continue end
            Manager.try("Train", function()
                standAtStation()
                AfkBoost:FireServer()
            end)
        end
    end)
end
